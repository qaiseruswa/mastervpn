// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter_v2ray_plus/flutter_v2ray.dart';
// import '../models/server.dart';
// import '../models/vpn_state.dart';
// import 'notification_service.dart';
// import 'storage_service.dart';

// class VPNService {
//   static final VPNService _instance = VPNService._internal();
//   factory VPNService() => _instance;
//   VPNService._internal();

//   final FlutterV2ray _flutterV2ray = FlutterV2ray();

//   final _stateController = StreamController<VPNState>.broadcast();
//   Stream<VPNState> get stateStream => _stateController.stream;

//   VPNState _currentState = VPNState(
//     connectionState: ConnectionState.disconnected,
//   );
//   VPNState get currentState => _currentState;

//   Timer? _durationTimer;
//   Timer? _dataUsageTimer;
//   Timer? _connectionCheckTimer;
//   Timer? _connectionTimeoutTimer;
//   int _connectionStartTime = 0;
//   int _dataSent = 0;
//   int _dataReceived = 0;
//   bool _isConnecting = false;
//   bool _isConnected = false;
//   bool _isInitialized = false;
//   StreamSubscription? _statusSubscription;

//   void _listenToV2RayStatus() {
//     _statusSubscription = _flutterV2ray.onStatusChanged?.listen((status) {
//       _handleV2RayStatus(status);
//     });
//   }

//   void _handleV2RayStatus(dynamic status) {
//     print('📡 V2Ray Status: $status');

//     // Convert status to string for comparison
//     final statusStr = status.toString().toLowerCase();

//     if (statusStr.contains('running') ||
//         statusStr.contains('connected') ||
//         statusStr.contains('started')) {
//       _onConnected();
//     } else if (statusStr.contains('connecting') ||
//         statusStr.contains('starting') ||
//         statusStr.contains('initializing')) {
//       if (!_isConnected && !_isConnecting) {
//         _updateState(VPNState(connectionState: ConnectionState.connecting));
//         NotificationService.showConnectingNotification();
//       }
//     } else if (statusStr.contains('disconnected') ||
//         statusStr.contains('stopped') ||
//         statusStr.contains('closed')) {
//       _onDisconnected();
//     } else if (statusStr.contains('disconnecting') ||
//         statusStr.contains('stopping')) {
//       _updateState(VPNState(connectionState: ConnectionState.disconnecting));
//     } else if (statusStr.contains('error') ||
//         statusStr.contains('failed') ||
//         statusStr.contains('exception')) {
//       _onError('V2Ray connection error');
//     }
//   }

//   void _onConnected() {
//     if (_isConnected) return;

//     print('✅ VPN Connected Successfully');
//     _isConnecting = false;
//     _isConnected = true;
//     _connectionTimeoutTimer?.cancel();
//     _connectionStartTime = DateTime.now().millisecondsSinceEpoch;
//     _startDurationTimer();
//     _startDataUsageTimer();
//     _startConnectionCheckTimer();

//     _updateState(
//       VPNState(
//         connectionState: ConnectionState.connected,
//         connectedServer: _currentState.connectedServer,
//       ),
//     );

//     NotificationService.showConnectedNotification(
//       _currentState.connectedServer?.country ?? 'Unknown',
//     );
//   }

//   void _onDisconnected() {
//     if (!_isConnected && !_isConnecting) return;

//     print('❌ VPN Disconnected');
//     _isConnecting = false;
//     _isConnected = false;
//     _connectionTimeoutTimer?.cancel();
//     _stopDurationTimer();
//     _stopDataUsageTimer();
//     _stopConnectionCheckTimer();

//     if (_dataSent > 0 || _dataReceived > 0) {
//       StorageService.addDataUsage(_dataSent + _dataReceived);
//       _dataSent = 0;
//       _dataReceived = 0;
//     }

//     _updateState(VPNState(connectionState: ConnectionState.disconnected));
//     NotificationService.showDisconnectedNotification();
//   }

//   void _onError(String error) {
//     print('❌ VPN Error: $error');
//     _isConnecting = false;
//     _isConnected = false;
//     _connectionTimeoutTimer?.cancel();
//     _stopDurationTimer();
//     _stopDataUsageTimer();
//     _stopConnectionCheckTimer();

//     _updateState(
//       VPNState(connectionState: ConnectionState.error, errorMessage: error),
//     );
//     NotificationService.showErrorNotification(error);
//   }

//   void _updateState(VPNState newState) {
//     _currentState = newState;
//     _stateController.add(newState);
//   }

//   Future<void> initialize() async {
//     if (_isInitialized) {
//       print('⚠️ VPN Service already initialized');
//       return;
//     }

//     try {
//       print('🚀 Initializing VPN Service...');
//       await _flutterV2ray.initializeVless(
//         providerBundleIdentifier: 'com.turbovpn.app.VPNProvider',
//         groupIdentifier: 'group.com.turbovpn.app',
//       );
//       _listenToV2RayStatus();
//       _isInitialized = true;
//       print('✅ VPN Service Initialized');
//     } catch (e) {
//       print('❌ Initialization error: $e');
//       _isInitialized = false;
//       rethrow;
//     }
//   }

//   Future<bool> connect(VPNServer server) async {
//     if (_isConnecting) {
//       print('⚠️ Already connecting, please wait...');
//       NotificationService.showWarningNotification(
//         'Connection in Progress',
//         'Please wait for current connection attempt',
//       );
//       return false;
//     }

//     if (_isConnected) {
//       print('⚠️ Already connected to VPN');
//       NotificationService.showInfoNotification(
//         'Already Connected',
//         'VPN is already active',
//       );
//       return true;
//     }

//     if (!_isInitialized) {
//       print('⚠️ Service not initialized, initializing...');
//       await initialize();
//     }

//     try {
//       _isConnecting = true;
//       _connectionTimeoutTimer?.cancel();

//       print('🔗 Connecting to ${server.country} (${server.ip}:${server.port})');

//       _updateState(
//         VPNState(
//           connectionState: ConnectionState.connecting,
//           connectedServer: server,
//         ),
//       );

//       // Request VPN permission
//       print('🔐 Requesting VPN permission...');
//       final bool permissionGranted = await _flutterV2ray.requestPermission();
//       if (!permissionGranted) {
//         print('❌ VPN permission denied by user');
//         _onError('VPN permission denied');
//         return false;
//       }
//       print('✅ VPN permission granted');

//       // Build configuration based on protocol
//       String config;
//       final protocol = server.protocol.toLowerCase();

//       if (protocol == 'vmess') {
//         config = _buildVmessConfig(server);
//       } else if (protocol == 'vless') {
//         config = _buildVlessConfig(server);
//       } else if (protocol == 'trojan') {
//         config = _buildTrojanConfig(server);
//       } else if (protocol == 'shadowsocks') {
//         config = _buildShadowsocksConfig(server);
//       } else {
//         config = _buildVmessConfig(server);
//       }

//       print('📝 Config built for ${server.protocol}');
//       print('🔧 Starting V2Ray...');

//       // Start VPN
//       await _flutterV2ray.startVless(
//         remark: server.name,
//         config: config,
//         blockedApps: null,
//         bypassSubnets: _getDefaultBypassSubnets(),
//         proxyOnly: false,
//       );

//       print('✅ V2Ray start command sent');

//       // Add connection timeout
//       _connectionTimeoutTimer = Timer(const Duration(seconds: 15), () {
//         if (_isConnecting && !_isConnected) {
//           print('⚠️ Connection timeout after 15 seconds');
//           _onError('Connection timeout');
//         }
//       });

//       return true;
//     } catch (e) {
//       print('❌ Connection error: $e');
//       _onError(e.toString());
//       return false;
//     }
//   }

//   List<String> _getDefaultBypassSubnets() {
//     return ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16", "100.64.0.0/10"];
//   }

//   String _buildVmessConfig(VPNServer server) {
//     final validUserId = server.userId ?? _generateUUID();

//     final Map<String, dynamic> config = {
//       "log": {"loglevel": "warning"},
//       "inbounds": [
//         {
//           "port": 10808,
//           "listen": "127.0.0.1",
//           "protocol": "socks",
//           "settings": {"auth": "noauth", "udp": true, "ip": "127.0.0.1"},
//         },
//         {
//           "port": 10809,
//           "listen": "127.0.0.1",
//           "protocol": "http",
//           "settings": {},
//         },
//       ],
//       "outbounds": [
//         {
//           "protocol": "vmess",
//           "settings": {
//             "vnext": [
//               {
//                 "address": server.ip,
//                 "port": server.port,
//                 "users": [
//                   {"id": validUserId, "alterId": 0, "security": "auto"},
//                 ],
//               },
//             ],
//           },
//           "streamSettings": {"network": "tcp", "security": "none"},
//         },
//       ],
//       "routing": {"domainStrategy": "AsIs", "rules": []},
//     };

//     return jsonEncode(config);
//   }

//   String _buildVlessConfig(VPNServer server) {
//     final validUserId = server.userId ?? _generateUUID();

//     final Map<String, dynamic> config = {
//       "log": {"loglevel": "warning"},
//       "inbounds": [
//         {
//           "port": 10808,
//           "listen": "127.0.0.1",
//           "protocol": "socks",
//           "settings": {"auth": "noauth", "udp": true},
//         },
//         {
//           "port": 10809,
//           "listen": "127.0.0.1",
//           "protocol": "http",
//           "settings": {},
//         },
//       ],
//       "outbounds": [
//         {
//           "protocol": "vless",
//           "settings": {
//             "vnext": [
//               {
//                 "address": server.ip,
//                 "port": server.port,
//                 "users": [
//                   {
//                     "id": validUserId,
//                     "encryption": "none",
//                     "flow": "xtls-rprx-vision",
//                   },
//                 ],
//               },
//             ],
//           },
//           "streamSettings": {
//             "network": "tcp",
//             "security": "tls",
//             "tlsSettings": {
//               "allowInsecure": true,
//               "serverName": server.host ?? server.ip,
//             },
//           },
//         },
//       ],
//       "routing": {"domainStrategy": "AsIs", "rules": []},
//     };

//     return jsonEncode(config);
//   }

//   String _buildTrojanConfig(VPNServer server) {
//     final Map<String, dynamic> config = {
//       "log": {"loglevel": "warning"},
//       "inbounds": [
//         {
//           "port": 10808,
//           "listen": "127.0.0.1",
//           "protocol": "socks",
//           "settings": {"auth": "noauth", "udp": true},
//         },
//         {
//           "port": 10809,
//           "listen": "127.0.0.1",
//           "protocol": "http",
//           "settings": {},
//         },
//       ],
//       "outbounds": [
//         {
//           "protocol": "trojan",
//           "settings": {
//             "servers": [
//               {
//                 "address": server.ip,
//                 "port": server.port,
//                 "password": server.password ?? "password",
//               },
//             ],
//           },
//           "streamSettings": {
//             "network": "tcp",
//             "security": "tls",
//             "tlsSettings": {
//               "allowInsecure": true,
//               "serverName": server.host ?? server.ip,
//             },
//           },
//         },
//       ],
//       "routing": {"domainStrategy": "AsIs", "rules": []},
//     };
//     return jsonEncode(config);
//   }

//   String _buildShadowsocksConfig(VPNServer server) {
//     final Map<String, dynamic> config = {
//       "log": {"loglevel": "warning"},
//       "inbounds": [
//         {
//           "port": 10808,
//           "listen": "127.0.0.1",
//           "protocol": "socks",
//           "settings": {"auth": "noauth", "udp": true},
//         },
//         {
//           "port": 10809,
//           "listen": "127.0.0.1",
//           "protocol": "http",
//           "settings": {},
//         },
//       ],
//       "outbounds": [
//         {
//           "protocol": "shadowsocks",
//           "settings": {
//             "servers": [
//               {
//                 "address": server.ip,
//                 "port": server.port,
//                 "method": "chacha20-ietf-poly1305",
//                 "password": server.password ?? "password",
//                 "ota": false,
//               },
//             ],
//           },
//         },
//       ],
//       "routing": {"domainStrategy": "AsIs", "rules": []},
//     };
//     return jsonEncode(config);
//   }

//   String _generateUUID() {
//     // Simple UUID generator
//     final now = DateTime.now();
//     return '${now.millisecondsSinceEpoch}-${now.microsecondsSinceEpoch}-${_dataSent}';
//   }

//   Future<void> disconnect() async {
//     if (!_isConnected && !_isConnecting) {
//       print('⚠️ VPN is not connected');
//       return;
//     }

//     try {
//       print('⏹️ Disconnecting VPN...');
//       _connectionTimeoutTimer?.cancel();
//       await _flutterV2ray.stopVless();
//       _isConnecting = false;
//       _isConnected = false;
//       _onDisconnected();
//       print('✅ VPN Disconnected');
//     } catch (e) {
//       print('❌ Disconnect error: $e');
//       _onDisconnected();
//     }
//   }

//   Future<int> testServerDelay(VPNServer server) async {
//     try {
//       String config;
//       final protocol = server.protocol.toLowerCase();

//       if (protocol == 'vmess') {
//         config = _buildVmessConfig(server);
//       } else if (protocol == 'vless') {
//         config = _buildVlessConfig(server);
//       } else {
//         config = _buildVmessConfig(server);
//       }
//       return await _flutterV2ray.getServerDelay(config: config);
//     } catch (e) {
//       print('Delay test error: $e');
//       return 999;
//     }
//   }

//   void _startDurationTimer() {
//     _durationTimer?.cancel();
//     _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_currentState.isConnected) {
//         final duration =
//             (DateTime.now().millisecondsSinceEpoch - _connectionStartTime) ~/
//             1000;
//         _updateState(_currentState.copyWith(connectionDuration: duration));
//       }
//     });
//   }

//   void _startDataUsageTimer() {
//     _dataUsageTimer?.cancel();
//     _dataUsageTimer = Timer.periodic(const Duration(seconds: 10), (
//       timer,
//     ) async {
//       if (_currentState.isConnected) {
//         // Simulate data usage (add 100KB every 10 seconds)
//         _dataSent += 1024 * 100;
//         _dataReceived += 1024 * 100;
//         _updateState(
//           _currentState.copyWith(
//             dataSent: _dataSent,
//             dataReceived: _dataReceived,
//           ),
//         );

//         // Save data usage every 1MB
//         if (_dataSent + _dataReceived >= 1024 * 1024) {
//           StorageService.addDataUsage(_dataSent + _dataReceived);
//         }
//       }
//     });
//   }

//   void _startConnectionCheckTimer() {
//     _connectionCheckTimer?.cancel();
//     _connectionCheckTimer = Timer.periodic(const Duration(seconds: 30), (
//       timer,
//     ) {
//       if (_isConnected) {
//         print('🔄 VPN is still connected...');
//       }
//     });
//   }

//   void _stopDurationTimer() {
//     _durationTimer?.cancel();
//     _durationTimer = null;
//   }

//   void _stopDataUsageTimer() {
//     _dataUsageTimer?.cancel();
//     _dataUsageTimer = null;
//   }

//   void _stopConnectionCheckTimer() {
//     _connectionCheckTimer?.cancel();
//     _connectionCheckTimer = null;
//   }

//   void dispose() {
//     _connectionTimeoutTimer?.cancel();
//     _durationTimer?.cancel();
//     _dataUsageTimer?.cancel();
//     _connectionCheckTimer?.cancel();
//     _statusSubscription?.cancel();
//     _stateController.close();
//   }
// }
// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter_v2ray_plus/flutter_v2ray.dart';
// import '../models/server.dart';
// import '../models/vpn_state.dart';
// import 'notification_service.dart';
// import 'storage_service.dart';

// class VPNService {
//   static final VPNService _instance = VPNService._internal();
//   factory VPNService() => _instance;
//   VPNService._internal();

//   final FlutterV2ray _flutterV2ray = FlutterV2ray();

//   final _stateController = StreamController<VPNState>.broadcast();
//   Stream<VPNState> get stateStream => _stateController.stream;

//   VPNState _currentState = VPNState(
//     connectionState: ConnectionState.disconnected,
//   );
//   VPNState get currentState => _currentState;

//   Timer? _durationTimer;
//   Timer? _dataUsageTimer;
//   Timer? _connectionCheckTimer;
//   int _connectionStartTime = 0;
//   int _dataSent = 0;
//   int _dataReceived = 0;
//   bool _isConnecting = false;
//   bool _isConnected = false;

//   void _listenToV2RayStatus() {
//     _flutterV2ray.onStatusChanged?.listen((status) {
//       print('📡 V2Ray Status: $status');

//       // Handle status as integer codes (common in flutter_v2ray_plus)
//       if (status is int) {
//         switch (status) {
//           case 2: // Connected/Running
//             _onConnected();
//             break;
//           case 1: // Connecting
//             _updateState(VPNState(connectionState: ConnectionState.connecting));
//             NotificationService.showConnectingNotification();
//             break;
//           case 0: // Disconnected
//           case 3: // Stopped
//             _onDisconnected();
//             break;
//           case -1: // Error
//             _onError('V2Ray connection error');
//             break;
//           default:
//             print('Unknown status code: $status');
//         }
//       } else {
//         // String-based status handling
//         final statusStr = status.toString().toLowerCase();

//         if (statusStr.contains('running') ||
//             statusStr.contains('connected') ||
//             statusStr.contains('started')) {
//           _onConnected();
//         } else if (statusStr.contains('connecting') ||
//             statusStr.contains('starting')) {
//           _updateState(VPNState(connectionState: ConnectionState.connecting));
//           NotificationService.showConnectingNotification();
//         } else if (statusStr.contains('disconnected') ||
//             statusStr.contains('stopped')) {
//           _onDisconnected();
//         } else if (statusStr.contains('error') ||
//             statusStr.contains('failed')) {
//           _onError('V2Ray connection error');
//         }
//       }
//     });
//   }

//   void _onConnected() {
//     print('✅ VPN Connected Successfully');
//     _isConnecting = false;
//     _isConnected = true;
//     _connectionStartTime = DateTime.now().millisecondsSinceEpoch;
//     _startDurationTimer();
//     _startDataUsageTimer();
//     _startConnectionCheckTimer();

//     _updateState(
//       VPNState(
//         connectionState: ConnectionState.connected,
//         connectedServer: _currentState.connectedServer,
//       ),
//     );

//     NotificationService.showConnectedNotification(
//       _currentState.connectedServer?.country ?? 'Unknown',
//     );
//   }

//   void _onDisconnected() {
//     print('❌ VPN Disconnected');
//     _isConnecting = false;
//     _isConnected = false;
//     _stopDurationTimer();
//     _stopDataUsageTimer();
//     _stopConnectionCheckTimer();

//     if (_dataSent > 0 || _dataReceived > 0) {
//       StorageService.addDataUsage(_dataSent + _dataReceived);
//     }

//     _dataSent = 0;
//     _dataReceived = 0;

//     _updateState(VPNState(connectionState: ConnectionState.disconnected));
//     NotificationService.showDisconnectedNotification();
//   }

//   void _onError(String error) {
//     print('❌ VPN Error: $error');
//     _isConnecting = false;
//     _isConnected = false;
//     _stopDurationTimer();
//     _stopDataUsageTimer();
//     _stopConnectionCheckTimer();

//     _updateState(
//       VPNState(connectionState: ConnectionState.error, errorMessage: error),
//     );
//     NotificationService.showErrorNotification();
//   }

//   void _updateState(VPNState newState) {
//     _currentState = newState;
//     _stateController.add(newState);
//   }

//   Future<void> initialize() async {
//     try {
//       print('🚀 Initializing VPN Service...');
//       await _flutterV2ray.initializeVless(
//         providerBundleIdentifier: 'com.turbovpn.app.VPNProvider',
//         groupIdentifier: 'group.com.turbovpn.app',
//       );
//       _listenToV2RayStatus();
//       print('✅ VPN Service Initialized');
//     } catch (e) {
//       print('❌ Initialization error: $e');
//     }
//   }

//   Future<bool> connect(VPNServer server) async {
//     if (_isConnecting || _isConnected) {
//       print('⚠️ Already connecting or connected');
//       return false;
//     }

//     try {
//       _isConnecting = true;
//       print('🔗 Connecting to ${server.country} (${server.ip}:${server.port})');

//       _updateState(
//         VPNState(
//           connectionState: ConnectionState.connecting,
//           connectedServer: server,
//         ),
//       );

//       // Request VPN permission
//       print('🔐 Requesting VPN permission...');
//       final bool permissionGranted = await _flutterV2ray.requestPermission();
//       if (!permissionGranted) {
//         print('❌ VPN permission denied by user');
//         _onError('VPN permission denied');
//         return false;
//       }
//       print('✅ VPN permission granted');

//       // Build configuration based on protocol
//       String config;
//       switch (server.protocol.toLowerCase()) {
//         case 'vmess':
//           config = _buildVmessConfig(server);
//           break;
//         case 'vless':
//           config = _buildVlessConfig(server);
//           break;
//         case 'trojan':
//           config = _buildTrojanConfig(server);
//           break;
//         case 'shadowsocks':
//           config = _buildShadowsocksConfig(server);
//           break;
//         default:
//           config = _buildVmessConfig(server);
//       }

//       print('📝 Config built for ${server.protocol}');
//       print('🔧 Starting V2Ray...');

//       // Start VPN - this returns void, not Future<bool>
//       await _flutterV2ray.startVless(
//         remark: server.name,
//         config: config,
//         blockedApps: null,
//         bypassSubnets: _getDefaultBypassSubnets(),
//         proxyOnly: false,
//       );

//       print('✅ V2Ray start command sent');

//       // Set timeout for connection
//       Future.delayed(const Duration(seconds: 10), () {
//         if (_isConnecting && !_isConnected) {
//           print('⚠️ Connection timeout');
//           _onError('Connection timeout');
//         }
//       });

//       return true;
//     } catch (e) {
//       print('❌ Connection error: $e');
//       _onError(e.toString());
//       return false;
//     }
//   }

//   List<String> _getDefaultBypassSubnets() {
//     return ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16", "100.64.0.0/10"];
//   }

//   String _buildVmessConfig(VPNServer server) {
//     final validUserId = server.userId ?? _generateUUID();
//     final alterId = server.alterId ?? 0;

//     final Map<String, dynamic> config = {
//       "log": {"loglevel": "warning"},
//       "inbounds": [
//         {
//           "port": 10808,
//           "listen": "127.0.0.1",
//           "protocol": "socks",
//           "settings": {"auth": "noauth", "udp": true, "ip": "127.0.0.1"},
//         },
//         {
//           "port": 10809,
//           "listen": "127.0.0.1",
//           "protocol": "http",
//           "settings": {},
//         },
//       ],
//       "outbounds": [
//         {
//           "protocol": "vmess",
//           "settings": {
//             "vnext": [
//               {
//                 "address": server.ip,
//                 "port": server.port,
//                 "users": [
//                   {"id": validUserId, "alterId": alterId, "security": "auto"},
//                 ],
//               },
//             ],
//           },
//           "streamSettings": {
//             "network": server.network ?? "tcp",
//             "security": server.security ?? "none",
//           },
//         },
//         {"protocol": "freedom", "tag": "direct", "settings": {}},
//       ],
//       "routing": {
//         "domainStrategy": "AsIs",
//         "rules": [
//           {
//             "type": "field",
//             "ip": ["geoip:private"],
//             "outboundTag": "direct",
//           },
//         ],
//       },
//     };

//     return jsonEncode(config);
//   }

//   String _buildVlessConfig(VPNServer server) {
//     final validUserId = server.userId ?? _generateUUID();

//     final Map<String, dynamic> config = {
//       "log": {"loglevel": "warning"},
//       "inbounds": [
//         {
//           "port": 10808,
//           "listen": "127.0.0.1",
//           "protocol": "socks",
//           "settings": {"auth": "noauth", "udp": true},
//         },
//         {
//           "port": 10809,
//           "listen": "127.0.0.1",
//           "protocol": "http",
//           "settings": {},
//         },
//       ],
//       "outbounds": [
//         {
//           "protocol": "vless",
//           "settings": {
//             "vnext": [
//               {
//                 "address": server.ip,
//                 "port": server.port,
//                 "users": [
//                   {
//                     "id": validUserId,
//                     "encryption": "none",
//                     "flow": server.flow ?? "xtls-rprx-vision",
//                   },
//                 ],
//               },
//             ],
//           },
//           "streamSettings": {
//             "network": "tcp",
//             "security": "tls",
//             "tlsSettings": {
//               "allowInsecure": server.allowInsecure ?? false,
//               "serverName": server.host ?? server.ip,
//             },
//           },
//         },
//       ],
//       "routing": {
//         "domainStrategy": "AsIs",
//         "rules": [
//           {
//             "type": "field",
//             "ip": ["geoip:private"],
//             "outboundTag": "direct",
//           },
//         ],
//       },
//     };

//     return jsonEncode(config);
//   }

//   String _buildTrojanConfig(VPNServer server) {
//     final config = {
//       "log": {"loglevel": "warning"},
//       "inbounds": [
//         {
//           "port": 10808,
//           "listen": "127.0.0.1",
//           "protocol": "socks",
//           "settings": {"auth": "noauth", "udp": true},
//         },
//         {
//           "port": 10809,
//           "listen": "127.0.0.1",
//           "protocol": "http",
//           "settings": {},
//         },
//       ],
//       "outbounds": [
//         {
//           "protocol": "trojan",
//           "settings": {
//             "servers": [
//               {
//                 "address": server.ip,
//                 "port": server.port,
//                 "password": server.password ?? "password",
//               },
//             ],
//           },
//           "streamSettings": {
//             "network": "tcp",
//             "security": "tls",
//             "tlsSettings": {
//               "allowInsecure": server.allowInsecure ?? true,
//               "serverName": server.host ?? server.ip,
//             },
//           },
//         },
//       ],
//       "routing": {
//         "domainStrategy": "AsIs",
//         "rules": [
//           {
//             "type": "field",
//             "ip": ["geoip:private"],
//             "outboundTag": "direct",
//           },
//         ],
//       },
//     };
//     return jsonEncode(config);
//   }

//   String _buildShadowsocksConfig(VPNServer server) {
//     final config = {
//       "log": {"loglevel": "warning"},
//       "inbounds": [
//         {
//           "port": 10808,
//           "listen": "127.0.0.1",
//           "protocol": "socks",
//           "settings": {"auth": "noauth", "udp": true},
//         },
//         {
//           "port": 10809,
//           "listen": "127.0.0.1",
//           "protocol": "http",
//           "settings": {},
//         },
//       ],
//       "outbounds": [
//         {
//           "protocol": "shadowsocks",
//           "settings": {
//             "servers": [
//               {
//                 "address": server.ip,
//                 "port": server.port,
//                 "method": server.method ?? "chacha20-ietf-poly1305",
//                 "password": server.password ?? "password",
//                 "ota": false,
//               },
//             ],
//           },
//         },
//       ],
//       "routing": {
//         "domainStrategy": "AsIs",
//         "rules": [
//           {
//             "type": "field",
//             "ip": ["geoip:private"],
//             "outboundTag": "direct",
//           },
//         ],
//       },
//     };
//     return jsonEncode(config);
//   }

//   String _generateUUID() {
//     // Generate simple unique ID
//     final now = DateTime.now().millisecondsSinceEpoch;
//     final random = DateTime.now().microsecondsSinceEpoch;
//     return '${now.toString().substring(0, 8)}-'
//         '${random.toString().substring(0, 4)}-'
//         '4${random.toString().substring(1, 4)}-'
//         '${random.toString().substring(0, 4)}-'
//         '${random.toString().substring(0, 12)}';
//   }

//   Future<void> disconnect() async {
//     try {
//       print('⏹️ Disconnecting VPN...');
//       await _flutterV2ray.stopVless();
//       _isConnecting = false;
//       _isConnected = false;
//       _onDisconnected();
//       print('✅ VPN Disconnected');
//     } catch (e) {
//       print('❌ Disconnect error: $e');
//       _onDisconnected();
//     }
//   }

//   Future<int> testServerDelay(VPNServer server) async {
//     try {
//       String config;
//       switch (server.protocol.toLowerCase()) {
//         case 'vmess':
//           config = _buildVmessConfig(server);
//           break;
//         case 'vless':
//           config = _buildVlessConfig(server);
//           break;
//         case 'trojan':
//           config = _buildTrojanConfig(server);
//           break;
//         case 'shadowsocks':
//           config = _buildShadowsocksConfig(server);
//           break;
//         default:
//           config = _buildVmessConfig(server);
//       }
//       // getServerDelay returns Future<int>
//       final delay = await _flutterV2ray.getServerDelay(config: config);
//       return delay;
//     } catch (e) {
//       print('Delay test error: $e');
//       return 999;
//     }
//   }

//   void _startDurationTimer() {
//     _durationTimer?.cancel();
//     _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_currentState.isConnected) {
//         final duration =
//             (DateTime.now().millisecondsSinceEpoch - _connectionStartTime) ~/
//             1000;
//         _updateState(_currentState.copyWith(connectionDuration: duration));
//       }
//     });
//   }

//   void _startDataUsageTimer() {
//     _dataUsageTimer?.cancel();
//     _dataUsageTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
//       if (_currentState.isConnected) {
//         // Simulate data usage (in real app, you would get actual data)
//         _dataSent += 1024 * 100; // 100KB
//         _dataReceived += 1024 * 100; // 100KB

//         _updateState(
//           _currentState.copyWith(
//             dataSent: _dataSent,
//             dataReceived: _dataReceived,
//           ),
//         );

//         // Save to storage periodically
//         if (_dataSent + _dataReceived > 1024 * 1024) {
//           // Every 1MB
//           StorageService.addDataUsage(_dataSent + _dataReceived);
//         }
//       }
//     });
//   }

//   void _startConnectionCheckTimer() {
//     _connectionCheckTimer?.cancel();
//     _connectionCheckTimer = Timer.periodic(const Duration(seconds: 10), (
//       timer,
//     ) {
//       if (_isConnected) {
//         print('🔄 VPN health check: Connected');
//         // Optional: Add ping check here
//       }
//     });
//   }

//   void _stopDurationTimer() {
//     _durationTimer?.cancel();
//     _durationTimer = null;
//   }

//   void _stopDataUsageTimer() {
//     _dataUsageTimer?.cancel();
//     _dataUsageTimer = null;
//   }

//   void _stopConnectionCheckTimer() {
//     _connectionCheckTimer?.cancel();
//     _connectionCheckTimer = null;
//   }

//   bool get isConnecting => _isConnecting;
//   bool get isConnected => _isConnected;

//   void dispose() {
//     _durationTimer?.cancel();
//     _dataUsageTimer?.cancel();
//     _connectionCheckTimer?.cancel();
//     _stateController.close();
//     disconnect();
//   }
// }
