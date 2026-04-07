import 'dart:convert';
import 'dart:typed_data';

class VPNServer {
  final String id;
  final String name;
  final String country;
  final String countryCode;
  final String city;
  final String ip;
  final int port;
  final String protocol;
  final double load;
  final int ping;

  // VMESS/VLESS/Trojan/Shadowsocks fields
  final String? userId;
  final String? security;
  final String? network;
  final String? path;
  final String? host;
  final String? encryption;
  final String? flow;
  final String? password;
  final String? method;
  final String? remark;
  final bool isPremium;
  final String flagEmoji;
  final bool isOnline;
  final int? alterId;
  final bool? allowInsecure;

  // ✅ OPENVPN FIELDS (VPN Gate ke liye)
  final String? openVPNConfig; // Base64 encoded OpenVPN config
  final String? vpnUserName; // Usually "vpn"
  final String? vpnPassword; // Usually "vpn"

  VPNServer({
    required this.id,
    required this.name,
    required this.country,
    required this.countryCode,
    this.city = 'Main',
    required this.ip,
    required this.port,
    required this.protocol,
    required this.load,
    required this.ping,
    this.userId,
    this.security,
    this.network,
    this.path,
    this.host,
    this.encryption,
    this.flow,
    this.password,
    this.method,
    this.remark,
    this.isPremium = false,
    required this.flagEmoji,
    this.isOnline = true,
    this.alterId,
    this.allowInsecure,
    // ✅ OpenVPN fields
    this.openVPNConfig,
    this.vpnUserName,
    this.vpnPassword,
  });

  // Helper getters
  String get displayLocation =>
      city.isNotEmpty && city != 'Main' ? '$country - $city' : country;

  String get loadPercentage => '${load.toStringAsFixed(0)}%';
  String get pingMs => '${ping}ms';
  bool get isLowLoad => load < 50;
  bool get isFast => ping < 100;
  bool get isMediumLoad => load >= 50 && load < 80;
  bool get isHighLoad => load >= 80;

  // ✅ Decode OpenVPN config
  String? get decodedOpenVPNConfig {
    if (openVPNConfig == null || openVPNConfig!.isEmpty) return null;
    try {
      return utf8.decode(base64.decode(openVPNConfig!));
    } catch (e) {
      return openVPNConfig;
    }
  }

  // ✅ Factory for VPN Gate OpenVPN servers
  factory VPNServer.fromVpnGate(Map<String, dynamic> data, int index) {
    final country = data['Country'] ?? 'Unknown';
    final name = data['Name'] ?? 'Server $index';
    final openVPNConfigBase64 = data['OpenVPN_Config'] ?? ''; // Get config

    return VPNServer(
      id: 'vg_$index',
      name: name,
      country: country,
      countryCode: _getCountryCode(country),
      city: _extractCityFromName(name),
      ip: data['IP'] ?? '',
      port: int.tryParse(data['Port']?.toString() ?? '1194') ?? 1194,
      protocol: 'OpenVPN', // ✅ OpenVPN protocol
      load: _calculateLoad(data),
      ping: int.tryParse(data['Ping']?.toString() ?? '0') ?? 0,
      flagEmoji: _getFlagEmoji(country),
      isPremium: false,
      isOnline: true,
      // ✅ OpenVPN specific
      openVPNConfig: openVPNConfigBase64,
      vpnUserName: 'vpn',
      vpnPassword: 'vpn',
    );
  }

  static double _calculateLoad(Map<String, dynamic> data) {
    final sessions = int.tryParse(data['Sessions']?.toString() ?? '0') ?? 0;
    final totalUsers = int.tryParse(data['TotalUsers']?.toString() ?? '0') ?? 0;
    if (totalUsers <= 0) return 0.0;
    final load = (sessions / totalUsers) * 100;
    return load.clamp(0.0, 100.0);
  }

  static String _extractCityFromName(String name) {
    if (name.contains(' - ')) {
      return name.split(' - ').last;
    }
    if (name.contains(' (')) {
      return name.split(' (').first;
    }
    return 'Main';
  }

  static String _getCountryCode(String country) {
    const Map<String, String> countryCodes = {
      'United States': 'US',
      'Japan': 'JP',
      'United Kingdom': 'GB',
      'Germany': 'DE',
      'Canada': 'CA',
      'France': 'FR',
      'India': 'IN',
      'Australia': 'AU',
      'Singapore': 'SG',
      'Netherlands': 'NL',
      'South Korea': 'KR',
      'Brazil': 'BR',
      'Mexico': 'MX',
      'Spain': 'ES',
      'Italy': 'IT',
      'Sweden': 'SE',
      'Norway': 'NO',
      'Denmark': 'DK',
      'Finland': 'FI',
      'Poland': 'PL',
      'Turkey': 'TR',
      'UAE': 'AE',
      'South Africa': 'ZA',
      'Hong Kong': 'HK',
      'Taiwan': 'TW',
    };
    return countryCodes[country] ?? 'US';
  }

  static String _getFlagEmoji(String country) {
    const Map<String, String> flags = {
      'United States': '🇺🇸',
      'Japan': '🇯🇵',
      'United Kingdom': '🇬🇧',
      'Germany': '🇩🇪',
      'Canada': '🇨🇦',
      'France': '🇫🇷',
      'India': '🇮🇳',
      'Australia': '🇦🇺',
      'Singapore': '🇸🇬',
      'Netherlands': '🇳🇱',
      'South Korea': '🇰🇷',
      'Brazil': '🇧🇷',
      'Mexico': '🇲🇽',
      'Spain': '🇪🇸',
      'Italy': '🇮🇹',
      'Sweden': '🇸🇪',
      'Norway': '🇳🇴',
      'Denmark': '🇩🇰',
      'Finland': '🇫🇮',
      'Poland': '🇵🇱',
      'Turkey': '🇹🇷',
      'UAE': '🇦🇪',
      'South Africa': '🇿🇦',
      'Hong Kong': '🇭🇰',
      'Taiwan': '🇹🇼',
    };
    return flags[country] ?? '🌍';
  }

  static List<VPNServer> getMockServers() {
    return [
      VPNServer(
        id: 'mock_1',
        name: 'US Server',
        country: 'United States',
        countryCode: 'US',
        city: 'New York',
        ip: 'us.example.com',
        port: 1194,
        protocol: 'OpenVPN',
        load: 45,
        ping: 120,
        flagEmoji: '🇺🇸',
        openVPNConfig: null,
        vpnUserName: 'vpn',
        vpnPassword: 'vpn',
      ),
      VPNServer(
        id: 'mock_2',
        name: 'JP Server',
        country: 'Japan',
        countryCode: 'JP',
        city: 'Tokyo',
        ip: 'jp.example.com',
        port: 1194,
        protocol: 'OpenVPN',
        load: 60,
        ping: 200,
        flagEmoji: '🇯🇵',
        openVPNConfig: null,
        vpnUserName: 'vpn',
        vpnPassword: 'vpn',
      ),
    ];
  }

  VPNServer copyWith({
    String? id,
    String? name,
    String? country,
    String? countryCode,
    String? city,
    String? ip,
    int? port,
    String? protocol,
    double? load,
    int? ping,
    String? userId,
    String? security,
    String? network,
    String? path,
    String? host,
    String? encryption,
    String? flow,
    String? password,
    String? method,
    String? remark,
    bool? isPremium,
    String? flagEmoji,
    bool? isOnline,
    int? alterId,
    bool? allowInsecure,
    String? openVPNConfig,
    String? vpnUserName,
    String? vpnPassword,
  }) {
    return VPNServer(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      countryCode: countryCode ?? this.countryCode,
      city: city ?? this.city,
      ip: ip ?? this.ip,
      port: port ?? this.port,
      protocol: protocol ?? this.protocol,
      load: load ?? this.load,
      ping: ping ?? this.ping,
      userId: userId ?? this.userId,
      security: security ?? this.security,
      network: network ?? this.network,
      path: path ?? this.path,
      host: host ?? this.host,
      encryption: encryption ?? this.encryption,
      flow: flow ?? this.flow,
      password: password ?? this.password,
      method: method ?? this.method,
      remark: remark ?? this.remark,
      isPremium: isPremium ?? this.isPremium,
      flagEmoji: flagEmoji ?? this.flagEmoji,
      isOnline: isOnline ?? this.isOnline,
      alterId: alterId ?? this.alterId,
      allowInsecure: allowInsecure ?? this.allowInsecure,
      openVPNConfig: openVPNConfig ?? this.openVPNConfig,
      vpnUserName: vpnUserName ?? this.vpnUserName,
      vpnPassword: vpnPassword ?? this.vpnPassword,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'country': country,
      'countryCode': countryCode,
      'city': city,
      'ip': ip,
      'port': port,
      'protocol': protocol,
      'load': load,
      'ping': ping,
      'userId': userId,
      'security': security,
      'network': network,
      'path': path,
      'host': host,
      'encryption': encryption,
      'flow': flow,
      'password': password,
      'method': method,
      'remark': remark,
      'isPremium': isPremium,
      'flagEmoji': flagEmoji,
      'isOnline': isOnline,
      'alterId': alterId,
      'allowInsecure': allowInsecure,
      'openVPNConfig': openVPNConfig,
      'vpnUserName': vpnUserName,
      'vpnPassword': vpnPassword,
    };
  }

  factory VPNServer.fromJson(Map<String, dynamic> json) {
    return VPNServer(
      id: json['id'],
      name: json['name'],
      country: json['country'],
      countryCode: json['countryCode'],
      city: json['city'] ?? 'Main',
      ip: json['ip'],
      port: json['port'],
      protocol: json['protocol'],
      load: json['load'].toDouble(),
      ping: json['ping'],
      userId: json['userId'],
      security: json['security'],
      network: json['network'],
      path: json['path'],
      host: json['host'],
      encryption: json['encryption'],
      flow: json['flow'],
      password: json['password'],
      method: json['method'],
      remark: json['remark'],
      isPremium: json['isPremium'] ?? false,
      flagEmoji: json['flagEmoji'] ?? '🌍',
      isOnline: json['isOnline'] ?? true,
      alterId: json['alterId'],
      allowInsecure: json['allowInsecure'],
      openVPNConfig: json['openVPNConfig'],
      vpnUserName: json['vpnUserName'],
      vpnPassword: json['vpnPassword'],
    );
  }

  @override
  String toString() {
    return 'VPNServer{id: $id, name: $name, country: $country, city: $city, ip: $ip, ping: $ping}';
  }
}
