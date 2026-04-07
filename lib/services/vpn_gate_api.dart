import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../models/server.dart';

class VPNGateAPI {
  static const String baseUrl = 'https://www.vpngate.net/api/iphone/';

  static Future<List<VPNServer>> fetchServers() async {
    try {
      log('🔄 Fetching servers from VPN Gate...');

      final response = await http
          .get(
            Uri.parse(baseUrl),
            headers: {
              'User-Agent':
                  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
              'Accept': 'text/html,application/xhtml+xml,application/xml',
            },
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final servers = _parseVPNGateResponse(response.body);
        log('✅ Fetched ${servers.length} servers from VPN Gate');

        if (servers.isEmpty) {
          log('⚠️ No servers found, using mock servers');
          return _getMockServers();
        }

        // ✅ FIX 1: Don't filter too aggressively
        // Just sort by ping and return all working servers
        final workingServers = servers
            .where((s) => s.ping > 0 && s.ping < 500)
            .toList();

        if (workingServers.isEmpty) {
          return _getMockServers();
        }

        return workingServers;
      } else {
        log('❌ API Error: ${response.statusCode}');
        return _getMockServers();
      }
    } catch (e) {
      log('❌ Network Error: $e');
      return _getMockServers();
    }
  }

  static List<VPNServer> _parseVPNGateResponse(String responseBody) {
    final servers = <VPNServer>[];
    final lines = responseBody.split('\n');

    log('📊 Parsing ${lines.length} lines from VPN Gate...');

    for (int i = 2; i < lines.length && i < 150; i++) {
      // Increased to 150 servers
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      try {
        final parts = _parseCSVLine(line);

        // VPN Gate CSV format:
        // 0: HostName, 1: IP, 2: Score, 3: Ping, 4: Speed, 5: CountryLong,
        // 6: CountryShort, 7: NumVPNSessions, 8: NumUDPVPNSessions,
        // 9: NumVPNUsers, 10: NumUDPVPNUsers, 11: DirectLog, 12: OpenLog,
        // 13: Comment, 14: OpenVPNConfigBase64

        if (parts.length >= 15) {
          final hostName = parts[0];
          final ip = parts[1];
          final ping = int.tryParse(parts[3]) ?? 999;
          final countryLong = parts[5];
          final countryShort = parts[6];
          final sessions = int.tryParse(parts[7]) ?? 0;
          final totalUsers = int.tryParse(parts[9]) ?? 0;
          final openVPNConfigBase64 = parts[14];

          // ✅ FIX 2: Better filtering - only skip truly invalid servers
          if (ip.isEmpty || ip == '*' || ip == '0.0.0.0') continue;
          if (ping <= 0) continue; // Only skip if ping is 0 or negative
          if (openVPNConfigBase64.isEmpty) continue;

          // ✅ FIX 3: Decode base64 with error handling
          String ovpnConfig;
          try {
            ovpnConfig = utf8.decode(base64.decode(openVPNConfigBase64));

            // ✅ FIX 4: Clean and fix the config
            ovpnConfig = _cleanOpenVPNConfig(ovpnConfig, ip);

            if (!ovpnConfig.contains('client')) {
              log('Invalid config for $ip - missing client directive');
              continue;
            }
          } catch (e) {
            log('Base64 decode error for $ip: $e');
            continue;
          }

          // ✅ FIX 5: Use correct port for OpenVPN
          // OpenVPN typically uses port 1194 for UDP or 443 for TCP
          // But VPN Gate config contains the actual port
          final port = _extractPortFromConfig(ovpnConfig);

          final server = VPNServer(
            id: 'vg_$i',
            name: hostName.isNotEmpty ? hostName : 'VPN Gate ${countryLong}',
            country: countryLong.isNotEmpty ? countryLong : countryShort,
            countryCode: countryShort.isNotEmpty ? countryShort : 'XX',
            city: _extractCity(hostName),
            ip: ip,
            port: port, // ✅ Use extracted port
            protocol: _extractProtocolFromConfig(
              ovpnConfig,
            ), // ✅ Extract protocol
            load: _calculateLoad(sessions, totalUsers),
            ping: ping,
            isPremium: false,
            isOnline: true,
            flagEmoji: _getFlagEmoji(countryShort),
            openVPNConfig: ovpnConfig,
            vpnUserName: 'vpn',
            vpnPassword: 'vpn',
          );

          servers.add(server);
          log(
            '📡 Added server: ${countryLong} (${ip}:$port) - Ping: ${ping}ms',
          );
        }
      } catch (e) {
        log('Error parsing line $i: $e');
        continue;
      }
    }

    // Sort by ping (lowest first)
    servers.sort((a, b) => a.ping.compareTo(b.ping));
    log('📊 Sorted ${servers.length} servers by ping');

    return servers;
  }

  // ✅ NEW: Extract port from OpenVPN config
  static int _extractPortFromConfig(String config) {
    // Look for 'remote' line
    final remoteRegex = RegExp(
      r'remote\s+[\d\.]+\s+(\d+)',
      caseSensitive: false,
    );
    final match = remoteRegex.firstMatch(config);
    if (match != null) {
      return int.tryParse(match.group(1)!) ?? 1194;
    }

    // Check for 'port' directive
    final portRegex = RegExp(r'port\s+(\d+)', caseSensitive: false);
    final portMatch = portRegex.firstMatch(config);
    if (portMatch != null) {
      return int.tryParse(portMatch.group(1)!) ?? 1194;
    }

    return 1194; // Default OpenVPN port
  }

  // ✅ NEW: Extract protocol from OpenVPN config
  static String _extractProtocolFromConfig(String config) {
    if (config.contains('proto udp')) return 'udp';
    if (config.contains('proto tcp')) return 'tcp';

    // Check remote line
    final remoteRegex = RegExp(
      r'remote\s+[\d\.]+\s+\d+\s+(udp|tcp)',
      caseSensitive: false,
    );
    final match = remoteRegex.firstMatch(config);
    if (match != null) {
      return match.group(1)!.toLowerCase();
    }

    return 'udp'; // UDP is faster, try first
  }

  // ✅ NEW: Clean and fix OpenVPN config
  static String _cleanOpenVPNConfig(String config, String ip) {
    // Remove BOM if present
    if (config.startsWith('\uFEFF')) {
      config = config.substring(1);
    }

    // Ensure 'client' directive exists
    if (!config.contains('client')) {
      config = 'client\n$config';
    }

    // Ensure auth-user-pass exists
    if (!config.contains('auth-user-pass')) {
      config = config.replaceFirst('client', 'client\nauth-user-pass');
    }

    // Remove problematic sections
    final problematicSections = [
      r'<tls-crypt>.*?</tls-crypt>',
      r'<tls-auth>.*?</tls-auth>',
      r'<key>.*?</key>',
      r'<cert>.*?</cert>',
    ];

    for (var section in problematicSections) {
      final regex = RegExp(section, dotAll: true, caseSensitive: false);
      config = config.replaceAll(regex, '');
    }

    // Remove problematic directives
    final problematicDirectives = [
      'block-outside-dns',
      'script-security',
      'up',
      'down',
    ];

    for (var directive in problematicDirectives) {
      final regex = RegExp(
        '^$directive.*\$',
        multiLine: true,
        caseSensitive: false,
      );
      config = config.replaceAll(regex, '');
    }

    // Ensure proper line endings
    config = config.replaceAll('\r\n', '\n');

    // Remove duplicate blank lines
    config = config.replaceAll(RegExp(r'\n\s*\n'), '\n');

    return config.trim();
  }

  static List<String> _parseCSVLine(String line) {
    final result = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (char == ',' && !inQuotes) {
        result.add(buffer.toString());
        buffer.clear();
      } else {
        buffer.write(char);
      }
    }
    result.add(buffer.toString());
    return result;
  }

  static String _extractCity(String hostname) {
    if (hostname.contains('_')) {
      final parts = hostname.split('_');
      if (parts.length > 1) {
        return parts.last;
      }
    }
    return 'Main';
  }

  static double _calculateLoad(int sessions, int totalUsers) {
    if (totalUsers <= 0) return 0.0;
    final load = (sessions / totalUsers) * 100;
    return load.clamp(0.0, 100.0);
  }

  static String _getFlagEmoji(String countryCode) {
    if (countryCode.isEmpty) return '🌍';
    final offset = 127397;
    final codeUnits = countryCode
        .toUpperCase()
        .codeUnits
        .map((c) => c + offset)
        .toList();
    return String.fromCharCodes(codeUnits);
  }

  // ✅ Updated mock servers with correct ports
  static List<VPNServer> _getMockServers() {
    return [
      VPNServer(
        id: 'mock_1',
        name: 'VPN Gate Japan',
        country: 'Japan',
        countryCode: 'JP',
        city: 'Tokyo',
        ip: '219.100.37.115',
        port: 1194, // ✅ Correct port
        protocol: 'udp',
        load: 30.0,
        ping: 14,
        isPremium: false,
        flagEmoji: '🇯🇵',
        openVPNConfig: _getMockConfig('219.100.37.115', 'japan'),
        vpnUserName: 'vpn',
        vpnPassword: 'vpn',
      ),
      VPNServer(
        id: 'mock_2',
        name: 'VPN Gate USA',
        country: 'United States',
        countryCode: 'US',
        city: 'New York',
        ip: '219.100.37.121',
        port: 1194,
        protocol: 'udp',
        load: 35.0,
        ping: 11,
        isPremium: false,
        flagEmoji: '🇺🇸',
        openVPNConfig: _getMockConfig('219.100.37.121', 'usa'),
        vpnUserName: 'vpn',
        vpnPassword: 'vpn',
      ),
    ];
  }

  // ✅ Helper for mock configs
  static String _getMockConfig(String ip, String country) {
    return '''
client
dev tun
proto udp
remote $ip 1194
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
}
