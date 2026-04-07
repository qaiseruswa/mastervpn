import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart' as flutter;
import 'package:http/http.dart' as http;
import '../services/openvpn_service.dart';
import '../services/storage_service.dart';
import '../models/server.dart';
import '../models/vpn_state.dart';

class VPNProvider extends flutter.ChangeNotifier {
  final OpenVPNService _vpnService = OpenVPNService();

  VPNState _state = VPNState(connectionState: ConnectionState.disconnected);
  VPNState get state => _state;

  bool get isConnected => _state.isConnected;
  bool get isConnecting => _state.isConnecting;
  bool get hasError => _state.hasError;
  VPNServer? get connectedServer => _state.connectedServer;
  String get errorMessage => _state.errorMessage ?? '';

  static flutter.GlobalKey<flutter.NavigatorState>? _navigatorKey;

  static void setNavigatorKey(flutter.GlobalKey<flutter.NavigatorState> key) {
    _navigatorKey = key;
  }

  // IP Tracking
  String _realIp = '';
  String _vpnIp = '';
  String _location = '';
  String _isp = '';

  String get realIp => _realIp;
  String get vpnIp => _vpnIp;
  String get location => _location;
  String get isp => _isp;

  String get currentIp {
    if (isConnected) {
      return _vpnIp.isNotEmpty ? _vpnIp : 'Protected';
    } else {
      return _realIp.isNotEmpty ? _realIp : 'Not Connected';
    }
  }

  String get currentLocation {
    if (isConnected) {
      return connectedServer?.country ?? 'VPN Connected';
    } else {
      return _location.isNotEmpty ? _location : 'Unknown';
    }
  }

  // Connection Stats
  int _dataSent = 0;
  int _dataReceived = 0;
  int get dataSent => _dataSent;
  int get dataReceived => _dataReceived;
  String get formattedDataUsage => _formatBytes(_dataSent + _dataReceived);
  String get formattedTotalDataUsage =>
      StorageService.getFormattedTotalDataUsage();

  String get formattedDuration {
    final duration = _state.connectionDuration;
    if (duration == null || duration == 0) return '00:00:00';
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Connection speed
  int _lastDataAmount = 0;
  DateTime? _lastSpeedCheck;
  double _downloadSpeed = 0;
  double _uploadSpeed = 0;

  double get downloadSpeed => _downloadSpeed;
  double get uploadSpeed => _uploadSpeed;
  String get formattedDownloadSpeed => _formatSpeed(_downloadSpeed);
  String get formattedUploadSpeed => _formatSpeed(_uploadSpeed);

  flutter.VoidCallback? _onKillSwitchActivated;
  flutter.VoidCallback? _onAutoNavigate;

  void setKillSwitchCallback(flutter.VoidCallback callback) {
    _onKillSwitchActivated = callback;
  }

  void setAutoNavigateCallback(flutter.VoidCallback callback) {
    _onAutoNavigate = callback;
  }

  VPNProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    await _vpnService.initialize();
    _listenToVPNState();
    await _checkAutoConnect();
    await _fetchRealIp();
  }

  void _listenToVPNState() {
    _vpnService.stateStream.listen((newState) {
      final wasConnected = _state.isConnected;
      _state = newState;

      if (newState.isConnected && !wasConnected) {
        _onConnected();
      } else if (newState.connectionState == ConnectionState.disconnected &&
          wasConnected) {
        _onDisconnected();
      }

      notifyListeners();

      if (newState.connectionState == ConnectionState.disconnected &&
          StorageService.getKillSwitch()) {
        _handleKillSwitch();
      }
    });
  }

  // ✅ CONNECT WITH LOCAL .OVPN FILE (kingvpn.ovpn)
  Future<bool> connectWithLocalConfig() async {
    try {
      print('🔗 Connecting with local config file...');

      if (_state.hasError) {
        resetError();
      }

      final result = await _vpnService.connectWithLocalConfig();

      if (result) {
        print('✅ Connected with local config successfully');
        await _fetchVpnIp();
      }

      notifyListeners();
      return result;
    } catch (e) {
      print('❌ Local config connection error: $e');
      notifyListeners();
      return false;
    }
  }

  // Connect with server (for API based servers)
  Future<bool> connect(VPNServer server) async {
    try {
      print('Connecting to ${server.country}...');

      if (_state.hasError) {
        resetError();
      }

      final result = await _vpnService.connect(server);

      if (result) {
        await StorageService.setLastServerId(server.id);
        print('Connected to ${server.country} successfully');
        await _fetchVpnIp();
      }

      notifyListeners();
      return result;
    } catch (e) {
      print('Connection error: $e');
      notifyListeners();
      return false;
    }
  }

  void _onConnected() {
    print('✅ VPN Connected - Updating provider');
    _fetchVpnIp();
    _startDataTracking();
    _startSpeedTracking();
    _autoNavigateToHome();
  }

  void _autoNavigateToHome() {
    Future.delayed(const Duration(milliseconds: 500), () {
      try {
        if (_onAutoNavigate != null) {
          print('🎯 Auto-navigating to home screen via callback');
          _onAutoNavigate!();
        } else if (_navigatorKey != null &&
            _navigatorKey!.currentContext != null) {
          print('🎯 Auto-navigating to home screen via navigator key');
          _navigatorKey!.currentState?.pushNamedAndRemoveUntil(
            '/home',
            (route) => false,
          );
        } else {
          print('⚠️ No navigation method available');
        }
      } catch (e) {
        print('❌ Auto-navigation error: $e');
      }
    });
  }

  void _onDisconnected() {
    print('❌ VPN Disconnected - Updating provider');
    _vpnIp = '';
    _stopDataTracking();
    _stopSpeedTracking();
    _downloadSpeed = 0;
    _uploadSpeed = 0;
  }

  Future<void> _checkAutoConnect() async {
    try {
      final autoConnect = await StorageService.getAutoConnect();
      if (autoConnect) {
        final lastServerId = StorageService.getLastServerId();
        if (lastServerId != null && lastServerId.isNotEmpty) {
          print('Auto-connect to server: $lastServerId');
        }
      }
    } catch (e) {
      print('Error checking auto-connect: $e');
    }
  }

  Future<void> fetchRealIp() async {
    await _fetchRealIp();
  }

  Future<void> _fetchRealIp() async {
    try {
      print('Fetching real IP...');
      final response = await http
          .get(Uri.parse('https://api.ipify.org?format=json'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _realIp = data['ip'];
        print('Real IP: $_realIp');
        await _fetchIpInfo(_realIp);
        notifyListeners();
      }
    } catch (e) {
      print('Failed to fetch real IP: $e');
      _realIp = 'Unable to detect';
    }
  }

  Future<void> _fetchIpInfo(String ip) async {
    try {
      final response = await http
          .get(Uri.parse('https://ipapi.co/$ip/json/'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _location =
            '${data['city'] ?? 'Unknown'}, ${data['country_name'] ?? 'Unknown'}';
        _isp = data['org'] ?? 'Unknown';
        notifyListeners();
      }
    } catch (e) {
      print('Failed to fetch IP info: $e');
    }
  }

  Future<void> _fetchVpnIp() async {
    try {
      await Future.delayed(const Duration(seconds: 2));

      final response = await http
          .get(Uri.parse('https://api.ipify.org?format=json'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _vpnIp = data['ip'];
        print('VPN IP: $_vpnIp');
        notifyListeners();
      }
    } catch (e) {
      print('Failed to fetch VPN IP: $e');
      _vpnIp = 'Protected';
    }
  }

  Future<void> refreshIp() async {
    if (isConnected) {
      await _fetchVpnIp();
    } else {
      await _fetchRealIp();
    }
  }

  Timer? _dataTimer;
  Timer? _speedTimer;

  void _startDataTracking() {
    _dataTimer?.cancel();
    _dataTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (isConnected) {
        _dataSent = _state.dataSent;
        _dataReceived = _state.dataReceived;

        final totalThisSession = _dataSent + _dataReceived;
        if (totalThisSession > 0 &&
            totalThisSession % (1024 * 1024) < (1024 * 100)) {
          StorageService.addDataUsage(1024 * 1024);
        }

        notifyListeners();
      }
    });
  }

  void _startSpeedTracking() {
    _speedTimer?.cancel();
    _lastDataAmount = _dataSent + _dataReceived;
    _lastSpeedCheck = DateTime.now();

    _speedTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (isConnected && _lastSpeedCheck != null) {
        final now = DateTime.now();
        final elapsed = now.difference(_lastSpeedCheck!).inSeconds;

        if (elapsed > 0) {
          final currentTotal = _dataSent + _dataReceived;
          final dataDiff = currentTotal - _lastDataAmount;

          final speedBps = dataDiff / elapsed;

          _downloadSpeed = speedBps * 0.7;
          _uploadSpeed = speedBps * 0.3;

          _lastDataAmount = currentTotal;
          _lastSpeedCheck = now;
          notifyListeners();
        }
      }
    });
  }

  void _stopDataTracking() {
    _dataTimer?.cancel();
    _dataTimer = null;

    if (_dataSent + _dataReceived > 0) {
      StorageService.addDataUsage(_dataSent + _dataReceived);
      _dataSent = 0;
      _dataReceived = 0;
    }
  }

  void _stopSpeedTracking() {
    _speedTimer?.cancel();
    _speedTimer = null;
    _lastDataAmount = 0;
    _lastSpeedCheck = null;
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  String _formatSpeed(double bytesPerSec) {
    if (bytesPerSec < 1024) {
      return '${bytesPerSec.toStringAsFixed(0)} B/s';
    } else if (bytesPerSec < 1024 * 1024) {
      return '${(bytesPerSec / 1024).toStringAsFixed(1)} KB/s';
    } else {
      return '${(bytesPerSec / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    }
  }

  Future<void> disconnect() async {
    try {
      print('Disconnecting VPN...');
      await _vpnService.disconnect();
      _vpnIp = '';
      _stopDataTracking();
      _stopSpeedTracking();
      notifyListeners();
      print('VPN Disconnected');
    } catch (e) {
      print('Disconnect error: $e');
    }
  }

  Future<int> testServerDelay(VPNServer server) async {
    return server.ping;
  }

  Future<bool> isVpnWorking() async {
    if (!isConnected) return false;

    try {
      final response = await http
          .get(Uri.parse('https://api.ipify.org?format=json'))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final currentIp = data['ip'];

        if (_realIp.isNotEmpty && currentIp != _realIp) {
          return true;
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<int> getConnectionQuality() async {
    if (!isConnected) return 0;

    try {
      final stopwatch = Stopwatch()..start();
      final response = await http
          .get(Uri.parse('https://api.ipify.org?format=json'))
          .timeout(const Duration(seconds: 3));
      stopwatch.stop();

      if (response.statusCode == 200) {
        final latency = stopwatch.elapsedMilliseconds;
        if (latency < 100) return 100;
        if (latency < 200) return 80;
        if (latency < 300) return 60;
        if (latency < 500) return 40;
        return 20;
      }
      return 50;
    } catch (e) {
      return 0;
    }
  }

  void _handleKillSwitch() {
    print('⚠️ Kill switch activated - blocking internet');

    if (_onKillSwitchActivated != null) {
      _onKillSwitchActivated!();
    } else {
      print('Kill Switch: Internet access would be blocked');
    }
  }

  void resetError() {
    if (_state.hasError) {
      _state = VPNState(connectionState: ConnectionState.disconnected);
      notifyListeners();
    }
  }

  Future<void> clearDataUsage() async {
    await StorageService.setTotalDataUsage(0);
    _dataSent = 0;
    _dataReceived = 0;
    notifyListeners();
  }

  String getTotalDataUsage() {
    return StorageService.getFormattedTotalDataUsage();
  }

  flutter.Color getLoadColor(double load) {
    if (load < 50) return flutter.Colors.green;
    if (load < 80) return flutter.Colors.orange;
    return flutter.Colors.red;
  }

  flutter.Color getPingColor(int ping) {
    if (ping < 100) return flutter.Colors.green;
    if (ping < 200) return flutter.Colors.orange;
    return flutter.Colors.red;
  }

  @override
  void dispose() {
    _stopDataTracking();
    _stopSpeedTracking();
    _vpnService.dispose();
    super.dispose();
  }
}
