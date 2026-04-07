import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/server_provider.dart';
import '../providers/vpn_provider.dart';
import '../widgets/loading_widget.dart';

class ServerScreen extends StatefulWidget {
  const ServerScreen({super.key});

  @override
  State<ServerScreen> createState() => _ServerScreenState();
}

class _ServerScreenState extends State<ServerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCountry = 'All';
  Timer? _debounceTimer;

  final List<Map<String, String>> _countries = [
    {'name': 'Netherlands', 'code': 'nl'},
    {'name': 'Singapore', 'code': 'sg'},
    {'name': 'United Kingdom', 'code': 'gb'},
    {'name': 'United States', 'code': 'us'},
    {'name': 'Australia', 'code': 'au'},
    {'name': 'Austria', 'code': 'at'},
    {'name': 'Belgium', 'code': 'be'},
    {'name': 'Brazil', 'code': 'br'},
    {'name': 'Bulgaria', 'code': 'bg'},
    {'name': 'Canada', 'code': 'ca'},
    {'name': 'Chile', 'code': 'cl'},
    {'name': 'Croatia', 'code': 'hr'},
    {'name': 'Cyprus', 'code': 'cy'},
    {'name': 'Czech Republic', 'code': 'cz'},
    {'name': 'Denmark', 'code': 'dk'},
    {'name': 'Egypt', 'code': 'eg'},
    {'name': 'Finland', 'code': 'fi'},
    {'name': 'France', 'code': 'fr'},
    {'name': 'Germany', 'code': 'de'},
    {'name': 'Greece', 'code': 'gr'},
    {'name': 'Hong Kong', 'code': 'hk'},
    {'name': 'Hungary', 'code': 'hu'},
    {'name': 'India', 'code': 'in'},
    {'name': 'Indonesia', 'code': 'id'},
    {'name': 'Ireland', 'code': 'ie'},
    {'name': 'Israel', 'code': 'il'},
    {'name': 'Italy', 'code': 'it'},
    {'name': 'Japan', 'code': 'jp'},
    {'name': 'Kazakhstan', 'code': 'kz'},
    {'name': 'Latvia', 'code': 'lv'},
    {'name': 'Luxembourg', 'code': 'lu'},
    {'name': 'Malaysia', 'code': 'my'},
    {'name': 'Mexico', 'code': 'mx'},
    {'name': 'New Zealand', 'code': 'nz'},
    {'name': 'Nigeria', 'code': 'ng'},
    {'name': 'Norway', 'code': 'no'},
    {'name': 'Pakistan', 'code': 'pk'},
    {'name': 'Poland', 'code': 'pl'},
    {'name': 'Portugal', 'code': 'pt'},
    {'name': 'Romania', 'code': 'ro'},
    {'name': 'Russia', 'code': 'ru'},
    {'name': 'Saudi Arabia', 'code': 'sa'},
    {'name': 'Serbia', 'code': 'rs'},
    {'name': 'Slovakia', 'code': 'sk'},
    {'name': 'Slovenia', 'code': 'si'},
    {'name': 'South Africa', 'code': 'za'},
    {'name': 'South Korea', 'code': 'kr'},
    {'name': 'Spain', 'code': 'es'},
    {'name': 'Sweden', 'code': 'se'},
    {'name': 'Switzerland', 'code': 'ch'},
    {'name': 'Taiwan', 'code': 'tw'},
    {'name': 'Thailand', 'code': 'th'},
    {'name': 'Turkey', 'code': 'tr'},
    {'name': 'Ukraine', 'code': 'ua'},
    {'name': 'United Arab Emirates', 'code': 'ae'},
    {'name': 'Venezuela', 'code': 've'},
    {'name': 'Vietnam', 'code': 'vn'},
  ];

  String _getFlagUrl(String countryCode) {
    return 'https://flagcdn.com/w320/$countryCode.png';
  }

  @override
  void initState() {
    super.initState();

    _searchController.addListener(() {
      _onSearchChanged();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ServerProvider>().loadServers();
      }
    });
  }

  void _onSearchChanged() {
    if (_debounceTimer?.isActive == true) {
      _debounceTimer?.cancel();
    }
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        context.read<ServerProvider>().search(_searchController.text);
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildCountryGrid(),
          const SizedBox(height: 8),
          _buildServerStats(),
          Expanded(
            child: Consumer2<ServerProvider, VPNProvider>(
              builder: (context, serverProvider, vpnProvider, _) {
                var servers = serverProvider.allServers;

                if (_selectedCountry != 'All') {
                  servers = servers
                      .where((s) => s.country == _selectedCountry)
                      .toList();
                }

                final searchQuery = _searchController.text.trim().toLowerCase();
                if (searchQuery.isNotEmpty) {
                  servers = servers
                      .where(
                        (s) =>
                            s.country.toLowerCase().contains(searchQuery) ||
                            s.city.toLowerCase().contains(searchQuery),
                      )
                      .toList();
                }

                if (serverProvider.isLoading) {
                  return const LoadingWidget();
                }

                if (servers.isEmpty) {
                  return _buildEmptyState();
                }

                return _buildServerList(servers, vpnProvider);
              },
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Locations',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
      ),
      centerTitle: false,
      elevation: 0,
      backgroundColor: Colors.transparent,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: () => context.read<ServerProvider>().loadServers(),
          tooltip: 'Refresh servers',
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Search for a country or city...',
            hintStyle: TextStyle(color: Colors.grey[400]),
            prefixIcon: Icon(Icons.search, color: Colors.grey[500]),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: Icon(Icons.clear, color: Colors.grey[500]),
                    onPressed: () {
                      _searchController.clear();
                      context.read<ServerProvider>().search('');
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildCountryGrid() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _countries.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildCloseButton();
          }
          final country = _countries[index - 1];
          return _buildCountryItem(country);
        },
      ),
    );
  }

  Widget _buildCloseButton() {
    final isSelected = _selectedCountry == 'All';
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: FilterChip(
        label: const Text('All', style: TextStyle(fontWeight: FontWeight.w600)),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCountry = 'All';
          });
          context.read<ServerProvider>().resetFilters();
        },
        backgroundColor: Colors.grey[200],
        selectedColor: Theme.of(context).primaryColor.withOpacity(0.15),
        labelStyle: TextStyle(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey[700],
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }

  Widget _buildCountryItem(Map<String, String> country) {
    final isSelected = _selectedCountry == country['name'];

    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: FilterChip(
        avatar: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: CachedNetworkImage(
            imageUrl: _getFlagUrl(country['code']!),
            width: 28,
            height: 20,
            fit: BoxFit.cover,
            placeholder: (context, url) =>
                Container(width: 28, height: 20, color: Colors.grey[300]),
            errorWidget: (context, url, error) =>
                const Icon(Icons.flag, size: 20, color: Colors.grey),
          ),
        ),
        label: Text(
          country['name']!,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCountry = selected ? country['name']! : 'All';
          });
          if (selected && country['name'] != 'All') {
            context.read<ServerProvider>().filterByCountry(country['name']!);
          } else {
            context.read<ServerProvider>().resetFilters();
          }
        },
        backgroundColor: Colors.grey[200],
        selectedColor: Theme.of(context).primaryColor.withOpacity(0.15),
        labelStyle: TextStyle(
          color: isSelected ? Theme.of(context).primaryColor : Colors.grey[800],
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }

  Widget _buildServerStats() {
    return Consumer<ServerProvider>(
      builder: (context, provider, _) {
        final stats = provider.getServerStatistics();
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(Icons.public, '${stats['total']}', 'Servers'),
              _buildStatItem(Icons.star, '${stats['premium']}', 'Premium'),
              _buildStatItem(Icons.speed, '${stats['avgPing']}ms', 'Avg Ping'),
              _buildStatItem(Icons.flag, '${stats['countries']}', 'Countries'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).primaryColor),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Theme.of(context).primaryColor,
          ),
        ),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey[600])),
      ],
    );
  }

  // ✅ UPDATED: Server list with API server connection
  Widget _buildServerList(List servers, VPNProvider vpnProvider) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: servers.length,
      itemBuilder: (context, index) {
        final server = servers[index];
        final isConnected = vpnProvider.connectedServer?.id == server.id;
        final isConnecting = vpnProvider.isConnecting && isConnected;

        final countryInfo = _countries.firstWhere(
          (c) => c['name'] == server.country,
          orElse: () => {'code': 'us', 'name': server.country},
        );
        final flagUrl = _getFlagUrl(countryInfo['code']!);

        final loadValue = server.load is double
            ? server.load as double
            : (server.load as int).toDouble();

        final pingValue = server.ping is int
            ? server.ping as int
            : (server.ping as double).toInt();

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: isConnected
                ? Theme.of(context).primaryColor.withOpacity(0.1)
                : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: isConnected
                ? Border.all(color: Theme.of(context).primaryColor, width: 1.5)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                if (vpnProvider.isConnecting) {
                  _showSnackBar(
                    context,
                    'Connection in progress...',
                    Colors.orange,
                  );
                  return;
                }

                if (vpnProvider.isConnected && isConnected) {
                  await vpnProvider.disconnect();
                  _showSnackBar(context, 'VPN Disconnected', Colors.orange);
                } else if (!vpnProvider.isConnected) {
                  // ✅ Connect using API server
                  _showSnackBar(
                    context,
                    'Connecting to ${server.country}...',
                    Colors.blue,
                  );
                  final success = await vpnProvider.connect(server);
                  if (success && mounted) {
                    _showSnackBar(
                      context,
                      '✅ Connected to ${server.country}!',
                      Colors.green,
                    );
                  } else if (!success && mounted) {
                    _showSnackBar(context, '❌ Failed to connect', Colors.red);
                  }
                } else if (vpnProvider.isConnected && !isConnected) {
                  _showSnackBar(
                    context,
                    'Disconnecting from current server...',
                    Colors.orange,
                  );
                  await vpnProvider.disconnect();
                  _showSnackBar(
                    context,
                    'Connecting to ${server.country}...',
                    Colors.blue,
                  );
                  final success = await vpnProvider.connect(server);
                  if (success && mounted) {
                    _showSnackBar(
                      context,
                      '✅ Connected to ${server.country}!',
                      Colors.green,
                    );
                  } else if (!success && mounted) {
                    _showSnackBar(context, '❌ Failed to connect', Colors.red);
                  }
                }
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CachedNetworkImage(
                        imageUrl: flagUrl,
                        width: 45,
                        height: 32,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 45,
                          height: 32,
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.flag,
                            size: 20,
                            color: Colors.grey,
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 45,
                          height: 32,
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.public,
                            size: 20,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                server.country,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (server.isPremium)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        Colors.amber,
                                        Colors.orange.shade700,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'PRO',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Icons.location_city,
                                size: 12,
                                color: Colors.grey[500],
                              ),
                              const SizedBox(width: 4),
                              Text(
                                server.city.isNotEmpty
                                    ? server.city
                                    : 'Main Server',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: _getPingColor(pingValue).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.speed,
                                size: 12,
                                color: _getPingColor(pingValue),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${pingValue} ms',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _getPingColor(pingValue),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          width: 80,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Load',
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                  Text(
                                    '${(loadValue * 100).toInt()}%',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: _getLoadColor(loadValue),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              LinearProgressIndicator(
                                value: loadValue.clamp(0.0, 1.0),
                                backgroundColor: Colors.grey[200],
                                color: _getLoadColor(loadValue),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    if (isConnected)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 16,
                          color: Colors.white,
                        ),
                      )
                    else if (isConnecting)
                      const SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Theme.of(context).primaryColor,
                              Theme.of(context).primaryColor.withOpacity(0.7),
                            ],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getPingColor(int ping) {
    if (ping < 50) return Colors.green;
    if (ping < 100) return Colors.lightGreen;
    if (ping < 150) return Colors.orange;
    return Colors.red;
  }

  Color _getLoadColor(double load) {
    if (load < 0.3) return Colors.green;
    if (load < 0.6) return Colors.orange;
    return Colors.red;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            'No servers found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Try selecting a different country or search term',
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () {
              _searchController.clear();
              setState(() => _selectedCountry = 'All');
              context.read<ServerProvider>().resetFilters();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Reset Filters'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
