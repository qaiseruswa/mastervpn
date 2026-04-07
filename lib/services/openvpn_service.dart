import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:openvpn_flutter/openvpn_flutter.dart';
import '../models/server.dart';
import '../models/vpn_state.dart' as vpn_state;
import 'notification_service.dart';
import 'storage_service.dart';

class OpenVPNService {
  static final OpenVPNService _instance = OpenVPNService._internal();
  factory OpenVPNService() => _instance;
  OpenVPNService._internal();

  final _stateController = StreamController<vpn_state.VPNState>.broadcast();
  Stream<vpn_state.VPNState> get stateStream => _stateController.stream;

  vpn_state.VPNState _currentState = vpn_state.VPNState(
    connectionState: vpn_state.ConnectionState.disconnected,
  );
  vpn_state.VPNState get currentState => _currentState;

  Timer? _durationTimer;
  Timer? _dataUsageTimer;
  Timer? _connectionTimeoutTimer;
  int _connectionStartTime = 0;
  int _dataSent = 0;
  int _dataReceived = 0;
  bool _isConnecting = false;
  bool _isConnected = false;
  bool _isInitialized = false;

  late OpenVPN _openVpn;

  Future<void> initialize() async {
    if (_isInitialized) {
      print('⚠️ OpenVPN Service already initialized');
      return;
    }

    try {
      print('🚀 Initializing OpenVPN Service...');

      _openVpn = OpenVPN();

      await _openVpn.initialize(
        providerBundleIdentifier: 'com.kingvpn.app.VPNProvider',
        groupIdentifier: 'group.com.kingvpn.app',
      );

      _isInitialized = true;
      print('✅ OpenVPN Service Initialized');
    } catch (e) {
      print('❌ Initialization error: $e');
      _isInitialized = false;
      rethrow;
    }
  }

  // Connect using local .ovpn file (kingvpn.ovpn)
  Future<bool> connectWithLocalConfig() async {
    if (_isConnecting) {
      print('⚠️ Already connecting...');
      return false;
    }

    if (_isConnected) {
      print('⚠️ Already connected to VPN');
      return true;
    }

    if (!_isInitialized) {
      print('⚠️ Service not initialized, initializing...');
      await initialize();
    }

    try {
      _isConnecting = true;
      _connectionTimeoutTimer?.cancel();

      print('🔗 Connecting with local config file...');

      _updateState(
        vpn_state.VPNState(
          connectionState: vpn_state.ConnectionState.connecting,
        ),
      );

      // Load .ovpn file from assets
      String ovpnConfig = await rootBundle.loadString(
        'assets/configs/kingvpn.ovpn',
      );
      print('📄 Loaded kingvpn.ovpn (${ovpnConfig.length} chars)');

      // Remove tls-crypt section (causes issues in openvpn_flutter)
      if (ovpnConfig.contains('<tls-crypt>')) {
        final tlsCryptRegex = RegExp(
          r'<tls-crypt>.*?</tls-crypt>',
          dotAll: true,
        );
        ovpnConfig = ovpnConfig.replaceAll(tlsCryptRegex, '');
        print('🔧 Removed tls-crypt section for compatibility');
      }

      // Remove any blank lines that might cause issues
      ovpnConfig = ovpnConfig.replaceAll(RegExp(r'\n\s*\n'), '\n');

      // Check if file is valid
      if (!ovpnConfig.contains('client') || !ovpnConfig.contains('<ca>')) {
        print('❌ Invalid .ovpn file format');
        _onError('Invalid VPN configuration file');
        return false;
      }

      // Extract username/password
      String username = 'vpn';
      String password = 'vpn';

      if (ovpnConfig.contains('auth-user-pass')) {
        RegExp regExp = RegExp(
          r'auth-user-pass\s*(\S*)\s*(\S*)',
          caseSensitive: false,
        );
        Match? match = regExp.firstMatch(ovpnConfig);
        if (match != null && match.group(1) != null) {
          username = match.group(1)!.trim();
          password = match.group(2)?.trim() ?? 'vpn';
        }
      }

      print('🔐 Using credentials: $username/***');

      // Connect using OpenVPN
      await _openVpn.connect(
        ovpnConfig,
        'KingVPN Server',
        username: username,
        password: password,
        bypassPackages: [],
        certIsRequired: false,
      );

      print('✅ OpenVPN connect command sent');

      // Connection timeout
      _connectionTimeoutTimer = Timer(const Duration(seconds: 30), () {
        if (_isConnecting && !_isConnected) {
          print('⚠️ Connection timeout');
          _onError('Connection timeout');
        }
      });

      return true;
    } catch (e) {
      print('❌ Connection error: $e');
      _onError(e.toString());
      return false;
    }
  }

  // Connect using server from API (VPN Gate)
  Future<bool> connect(VPNServer server) async {
    if (_isConnecting) {
      print('⚠️ Already connecting...');
      return false;
    }

    if (_isConnected) {
      print('⚠️ Already connected to VPN');
      return true;
    }

    if (!_isInitialized) {
      print('⚠️ Service not initialized, initializing...');
      await initialize();
    }

    try {
      _isConnecting = true;
      _connectionTimeoutTimer?.cancel();

      print('🔗 Connecting to ${server.country} (${server.ip}:${server.port})');

      _updateState(
        vpn_state.VPNState(
          connectionState: vpn_state.ConnectionState.connecting,
          connectedServer: server,
        ),
      );

      // Build config from server details
      String config = _buildConfigFromServer(server);

      await _openVpn.connect(
        config,
        server.name,
        username: server.vpnUserName ?? 'vpn',
        password: server.vpnPassword ?? 'vpn',
        bypassPackages: [],
        certIsRequired: false,
      );

      print('✅ OpenVPN connect command sent');

      _connectionTimeoutTimer = Timer(const Duration(seconds: 30), () {
        if (_isConnecting && !_isConnected) {
          print('⚠️ Connection timeout');
          _onError('Connection timeout');
        }
      });

      return true;
    } catch (e) {
      print('❌ Connection error: $e');
      _onError(e.toString());
      return false;
    }
  }

  // ✅ Build config from server object (UPDATED for VPN Gate)
  String _buildConfigFromServer(VPNServer server) {
    // ✅ Agar server ke paas complete config hai (VPN Gate se), to use karein
    if (server.openVPNConfig != null && server.openVPNConfig!.isNotEmpty) {
      print(
        '📄 Using complete config from server (${server.openVPNConfig!.length} chars)',
      );

      // Remove tls-crypt section if present (causes issues in openvpn_flutter)
      String config = server.openVPNConfig!;
      if (config.contains('<tls-crypt>')) {
        final tlsCryptRegex = RegExp(
          r'<tls-crypt>.*?</tls-crypt>',
          dotAll: true,
        );
        config = config.replaceAll(tlsCryptRegex, '');
        print('🔧 Removed tls-crypt section from server config');
      }

      // Remove any blank lines that might cause issues
      config = config.replaceAll(RegExp(r'\n\s*\n'), '\n');

      return config;
    }

    // ✅ Warna default config banayein (fallback for manual servers)
    print('🔨 Building default config for ${server.country}');
    return '''
client
dev tun
proto ${server.protocol ?? 'tcp'}
remote ${server.ip} ${server.port}
resolv-retry infinite
nobind
persist-key
persist-tun
remote-cert-tls server
auth SHA512
cipher AES-256-CBC
verb 3
auth-user-pass
redirect-gateway def1
''';
  }

  Future<void> disconnect() async {
    if (!_isConnected && !_isConnecting) {
      print('⚠️ VPN is not connected');
      return;
    }

    try {
      print('⏹️ Disconnecting VPN...');
      _connectionTimeoutTimer?.cancel();
      _openVpn.disconnect();
      _isConnecting = false;
      _isConnected = false;
      _onDisconnected();
      print('✅ VPN Disconnected');
    } catch (e) {
      print('❌ Disconnect error: $e');
      _onDisconnected();
    }
  }

  void _onConnected() {
    if (_isConnected) return;

    print('✅ VPN Connected Successfully');
    _isConnecting = false;
    _isConnected = true;
    _connectionTimeoutTimer?.cancel();
    _connectionStartTime = DateTime.now().millisecondsSinceEpoch;
    _startDurationTimer();
    _startDataUsageTimer();

    _updateState(
      vpn_state.VPNState(
        connectionState: vpn_state.ConnectionState.connected,
        connectedServer: _currentState.connectedServer,
      ),
    );

    NotificationService.showConnectedNotification(
      _currentState.connectedServer?.country ?? 'KingVPN',
    );
  }

  void _onDisconnected() {
    if (!_isConnected && !_isConnecting) return;

    print('❌ VPN Disconnected');
    _isConnecting = false;
    _isConnected = false;
    _connectionTimeoutTimer?.cancel();
    _stopDurationTimer();
    _stopDataUsageTimer();

    if (_dataSent > 0 || _dataReceived > 0) {
      StorageService.addDataUsage(_dataSent + _dataReceived);
      _dataSent = 0;
      _dataReceived = 0;
    }

    _updateState(
      vpn_state.VPNState(
        connectionState: vpn_state.ConnectionState.disconnected,
      ),
    );
    NotificationService.showDisconnectedNotification();
  }

  void _onError(String error) {
    print('❌ VPN Error: $error');
    _isConnecting = false;
    _isConnected = false;
    _connectionTimeoutTimer?.cancel();
    _stopDurationTimer();
    _stopDataUsageTimer();

    _updateState(
      vpn_state.VPNState(
        connectionState: vpn_state.ConnectionState.error,
        errorMessage: error,
      ),
    );
    NotificationService.showErrorNotification(error);
  }

  void _updateState(vpn_state.VPNState newState) {
    _currentState = newState;
    _stateController.add(newState);
  }

  void _startDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_currentState.isConnected) {
        final duration =
            (DateTime.now().millisecondsSinceEpoch - _connectionStartTime) ~/
            1000;
        _updateState(_currentState.copyWith(connectionDuration: duration));
      }
    });
  }

  void _startDataUsageTimer() {
    _dataUsageTimer?.cancel();
    _dataUsageTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (_currentState.isConnected) {
        // Simulate data usage (replace with actual if available)
        _dataSent += 1024 * 100;
        _dataReceived += 1024 * 100;
        _updateState(
          _currentState.copyWith(
            dataSent: _dataSent,
            dataReceived: _dataReceived,
          ),
        );

        if (_dataSent + _dataReceived >= 1024 * 1024) {
          StorageService.addDataUsage(_dataSent + _dataReceived);
        }
      }
    });
  }

  void _stopDurationTimer() {
    _durationTimer?.cancel();
    _durationTimer = null;
  }

  void _stopDataUsageTimer() {
    _dataUsageTimer?.cancel();
    _dataUsageTimer = null;
  }

  void dispose() {
    _connectionTimeoutTimer?.cancel();
    _durationTimer?.cancel();
    _dataUsageTimer?.cancel();
    _stateController.close();
    disconnect();
  }
}
