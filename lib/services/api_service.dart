import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import '../models/server.dart';
import '../config/app_config.dart';

class ApiService {
  final http.Client _client = http.Client();

  Future<List<VPNServer>> fetchServers() async {
    try {
      log('🔄 Fetching servers from VPN Gate...');

      final response = await _client
          .get(
            Uri.parse(AppConfig.apiBaseUrl),
            headers: {
              'User-Agent': 'Mozilla/5.0',
              'Accept': 'text/html,application/xhtml+xml,application/xml',
            },
          )
          .timeout(const Duration(seconds: AppConfig.connectionTimeout));

      if (response.statusCode == 200) {
        final servers = _parseVpnGateResponse(response.body);
        log('✅ Fetched ${servers.length} servers from VPN Gate');
        return servers;
      } else {
        log('❌ API Error: ${response.statusCode}');
        return VPNServer.getMockServers();
      }
    } catch (e) {
      log('❌ Network Error: $e');
      return VPNServer.getMockServers();
    }
  }

  List<VPNServer> _parseVpnGateResponse(String responseBody) {
    final servers = <VPNServer>[];
    final lines = responseBody.split('\n');

    // Skip header line (first line is headers)
    for (int i = 1; i < lines.length && i < 100; i++) {
      final line = lines[i].trim();
      if (line.isEmpty) continue;

      try {
        final parts = _parseCSVLine(line);

        if (parts.length >= 15) {
          final hostName = parts[0];
          final ip = parts[1];
          final ping = int.tryParse(parts[3]) ?? 999;
          final countryLong = parts[5];
          final countryShort = parts[6];
          final sessions = int.tryParse(parts[7]) ?? 0;
          final totalUsers = int.tryParse(parts[9]) ?? 0;
          final openVPNConfigBase64 = parts[14]; // ✅ GET OPENVPN CONFIG

          // Skip invalid servers
          if (ip.isEmpty || ip == '*' || ip == '0.0.0.0') continue;
          if (ping <= 0 || ping > 2000) continue;
          if (openVPNConfigBase64.isEmpty) continue; // Skip if no config

          final server = VPNServer(
            id: 'vg_$i',
            name: hostName.isNotEmpty ? hostName : 'VPN Gate Server',
            country: countryLong.isNotEmpty ? countryLong : countryShort,
            countryCode: countryShort.isNotEmpty ? countryShort : 'XX',
            city: _extractCity(hostName),
            ip: ip,
            port: 1194,
            protocol: 'OpenVPN',
            load: _calculateLoad(sessions, totalUsers),
            ping: ping,
            isPremium: false,
            isOnline: true,
            flagEmoji: _getFlagEmoji(countryShort),
            // ✅ ADD OPENVPN FIELDS
            openVPNConfig: openVPNConfigBase64,
            vpnUserName: 'vpn',
            vpnPassword: 'vpn',
          );

          servers.add(server);
        }
      } catch (e) {
        log('Error parsing line $i: $e');
        continue;
      }
    }

    // Sort by ping (lowest first)
    servers.sort((a, b) => a.ping.compareTo(b.ping));

    // Return top 50 servers
    return servers.length > 50 ? servers.sublist(0, 50) : servers;
  }

  // Parse CSV line handling quoted fields
  List<String> _parseCSVLine(String line) {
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

  // Extract city from hostname
  String _extractCity(String hostname) {
    if (hostname.contains('_')) {
      final parts = hostname.split('_');
      if (parts.length > 1) {
        return parts.last;
      }
    }
    return 'Main';
  }

  // Calculate server load percentage
  double _calculateLoad(int sessions, int totalUsers) {
    if (totalUsers <= 0) return 0.0;
    final load = (sessions / totalUsers) * 100;
    return load.clamp(0.0, 100.0);
  }

  // Get flag emoji from country code
  String _getFlagEmoji(String countryCode) {
    if (countryCode.isEmpty) return '🌍';
    final offset = 127397;
    final codeUnits = countryCode
        .toUpperCase()
        .codeUnits
        .map((c) => c + offset)
        .toList();
    return String.fromCharCodes(codeUnits);
  }

  Future<int> pingServer(String ip) async {
    try {
      final stopwatch = Stopwatch()..start();
      await _client
          .get(Uri.parse('http://$ip:80'))
          .timeout(const Duration(seconds: AppConfig.pingTimeout));
      stopwatch.stop();
      return stopwatch.elapsedMilliseconds;
    } catch (e) {
      return 999;
    }
  }

  // Get fastest server
  Future<VPNServer?> getFastestServer() async {
    final servers = await fetchServers();
    if (servers.isEmpty) return null;
    return servers.reduce((a, b) => a.ping < b.ping ? a : b);
  }

  // Get servers by country
  Future<List<VPNServer>> getServersByCountry(String country) async {
    final servers = await fetchServers();
    return servers.where((s) => s.country == country).toList();
  }

  // Get low load servers
  Future<List<VPNServer>> getLowLoadServers() async {
    final servers = await fetchServers();
    return servers.where((s) => s.load < 50).toList();
  }

  void dispose() {
    _client.close();
  }
}
