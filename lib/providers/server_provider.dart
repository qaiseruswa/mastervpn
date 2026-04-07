import 'package:flutter/material.dart';
import '../models/server.dart';
import '../services/vpn_gate_api.dart'; // ✅ Changed to VPNGateAPI

class ServerProvider extends ChangeNotifier {
  List<VPNServer> _servers = [];
  List<VPNServer> _filteredServers = [];
  bool _isLoading = false;
  bool _showOnlyPremium = false;
  String _searchQuery = '';
  String _selectedCountry = 'All';
  String _selectedProtocol = 'All';

  List<VPNServer> get servers => _filteredServers;
  List<VPNServer> get allServers => _servers;
  bool get isLoading => _isLoading;
  bool get showOnlyPremium => _showOnlyPremium;

  List<String> get countries {
    final Set<String> countrySet = {'All'};
    for (final server in _servers) {
      countrySet.add(server.country);
    }
    return countrySet.toList();
  }

  List<String> get protocols {
    final Set<String> protocolSet = {'All'};
    for (final server in _servers) {
      protocolSet.add(server.protocol);
    }
    return protocolSet.toList();
  }

  VPNServer? get fastestServer {
    if (_servers.isEmpty) return null;
    return _servers.reduce((a, b) => a.ping < b.ping ? a : b);
  }

  VPNServer? get lowestLoadServer {
    if (_servers.isEmpty) return null;
    return _servers.reduce((a, b) => a.load < b.load ? a : b);
  }

  VPNServer? get recommendedServer {
    if (_servers.isEmpty) return null;

    final sortedByScore = List<VPNServer>.from(_servers);
    sortedByScore.sort((a, b) {
      final scoreA = (a.ping * 0.6) + (a.load * 0.4);
      final scoreB = (b.ping * 0.6) + (b.load * 0.4);
      return scoreA.compareTo(scoreB);
    });

    return sortedByScore.first;
  }

  VPNServer? get nearestServer {
    if (_servers.isEmpty) return null;
    return _servers.reduce((a, b) => a.ping < b.ping ? a : b);
  }

  VPNServer? get bestPremiumServer {
    final premiumServers = _servers.where((s) => s.isPremium).toList();
    if (premiumServers.isEmpty) return null;
    return premiumServers.reduce((a, b) => a.ping < b.ping ? a : b);
  }

  VPNServer? get bestFreeServer {
    final freeServers = _servers.where((s) => !s.isPremium).toList();
    if (freeServers.isEmpty) return null;
    return freeServers.reduce((a, b) => a.ping < b.ping ? a : b);
  }

  List<VPNServer> getServersByCountry(String country) {
    return _servers.where((server) => server.country == country).toList();
  }

  List<VPNServer> getServersByProtocol(String protocol) {
    return _servers.where((server) => server.protocol == protocol).toList();
  }

  void filterPremium(bool showOnlyPremium) {
    _showOnlyPremium = showOnlyPremium;
    _applyFilters();
  }

  void filterByLoad(int maxLoad) {
    _filteredServers = _servers.where((server) {
      final matchesLoad = server.load <= maxLoad;
      return matchesLoad;
    }).toList();
    notifyListeners();
  }

  List<VPNServer> getPremiumServers() {
    return _servers.where((server) => server.isPremium).toList();
  }

  List<VPNServer> getFreeServers() {
    return _servers.where((server) => !server.isPremium).toList();
  }

  // ✅ UPDATED: Using VPNGateAPI instead of ApiService
  Future<void> loadServers() async {
    _isLoading = true;
    notifyListeners();

    _servers = await VPNGateAPI.fetchServers();
    _applyFilters();

    _isLoading = false;
    notifyListeners();

    print('✅ Loaded ${_servers.length} servers');
  }

  void search(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
  }

  void filterByCountry(String country) {
    _selectedCountry = country;
    _applyFilters();
  }

  void filterByProtocol(String protocol) {
    _selectedProtocol = protocol;
    _applyFilters();
  }

  void _applyFilters() {
    _filteredServers = _servers.where((server) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          server.country.toLowerCase().contains(_searchQuery) ||
          server.name.toLowerCase().contains(_searchQuery) ||
          server.city.toLowerCase().contains(_searchQuery) ||
          server.ip.toLowerCase().contains(_searchQuery);

      final matchesCountry =
          _selectedCountry == 'All' || server.country == _selectedCountry;

      final matchesProtocol =
          _selectedProtocol == 'All' || server.protocol == _selectedProtocol;

      final matchesPremium = !_showOnlyPremium || server.isPremium;

      return matchesSearch &&
          matchesCountry &&
          matchesProtocol &&
          matchesPremium;
    }).toList();

    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCountry = 'All';
    _selectedProtocol = 'All';
    _showOnlyPremium = false;
    _applyFilters();
  }

  VPNServer? getServerById(String id) {
    try {
      return _servers.firstWhere((server) => server.id == id);
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic> getServerStatistics() {
    if (_servers.isEmpty) {
      return {
        'total': 0,
        'premium': 0,
        'free': 0,
        'countries': 0,
        'avgPing': 0,
      };
    }

    final premiumCount = _servers.where((s) => s.isPremium).length;
    final freeCount = _servers.where((s) => !s.isPremium).length;
    final uniqueCountries = _servers.map((s) => s.country).toSet().length;
    final avgPing =
        _servers.map((s) => s.ping).reduce((a, b) => a + b) ~/ _servers.length;

    return {
      'total': _servers.length,
      'premium': premiumCount,
      'free': freeCount,
      'countries': uniqueCountries,
      'avgPing': avgPing,
    };
  }

  @override
  void dispose() {
    super.dispose();
  }
}
