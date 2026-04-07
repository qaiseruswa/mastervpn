// lib/screens/allowed_apps_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/allowed_apps_provider.dart';

class AllowedAppsScreen extends StatefulWidget {
  const AllowedAppsScreen({super.key});

  @override
  State<AllowedAppsScreen> createState() => _AllowedAppsScreenState();
}

class _AllowedAppsScreenState extends State<AllowedAppsScreen> {
  bool _isSelectionMode = false;
  final List<AppInfo> _selectedApps = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AllowedAppsProvider>().loadInstalledApps();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_isSelectionMode ? 'Select Apps' : 'VPN Allowed Apps'),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(_isSelectionMode ? Icons.close : Icons.arrow_back_ios),
          onPressed: () {
            if (_isSelectionMode) {
              _exitSelectionMode();
            } else {
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          if (!_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => _showSearchDialog(context),
            ),
          if (!_isSelectionMode)
            PopupMenuButton<String>(
              onSelected: (value) {
                final provider = context.read<AllowedAppsProvider>();
                switch (value) {
                  case 'select_mode':
                    setState(() => _isSelectionMode = true);
                    break;
                  case 'allow_all':
                    _showConfirmDialog(
                      'Allow All Apps',
                      'Allow all apps to use VPN?',
                      () {
                        provider.allowAll();
                      },
                    );
                    break;
                  case 'block_all':
                    _showConfirmDialog(
                      'Block All Apps',
                      'Block all apps from using VPN?',
                      () {
                        provider.blockAll();
                      },
                    );
                    break;
                  case 'reset':
                    _showConfirmDialog(
                      'Reset',
                      'Reset all apps to default (all allowed)?',
                      () {
                        provider.resetToDefault();
                      },
                    );
                    break;
                  case 'refresh':
                    provider.refreshApps();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'select_mode',
                  child: Row(
                    children: [
                      Icon(Icons.check_box, size: 20),
                      SizedBox(width: 12),
                      Text('Select Multiple'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'allow_all',
                  child: Row(
                    children: [
                      Icon(Icons.done_all, size: 20, color: Colors.green),
                      SizedBox(width: 12),
                      Text('Allow All Apps'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'block_all',
                  child: Row(
                    children: [
                      Icon(Icons.block, size: 20, color: Colors.red),
                      SizedBox(width: 12),
                      Text('Block All Apps'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'reset',
                  child: Row(
                    children: [
                      Icon(Icons.refresh, size: 20),
                      SizedBox(width: 12),
                      Text('Reset to Default'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'refresh',
                  child: Row(
                    children: [
                      Icon(Icons.sync, size: 20),
                      SizedBox(width: 12),
                      Text('Refresh List'),
                    ],
                  ),
                ),
              ],
            ),
          if (_isSelectionMode)
            TextButton(
              onPressed: _selectedApps.isEmpty
                  ? null
                  : () {
                      _showConfirmDialog(
                        'Apply to ${_selectedApps.length} Apps',
                        'Allow or Block selected apps?',
                        () {
                          final provider = context.read<AllowedAppsProvider>();
                          final isAllow = _selectedApps.any(
                            (app) => !app.isAllowed,
                          );
                          if (isAllow) {
                            provider.allowSelected(_selectedApps);
                          } else {
                            provider.blockSelected(_selectedApps);
                          }
                          _exitSelectionMode();
                        },
                        actionText: 'Apply',
                      );
                    },
              child: Text(
                'Apply (${_selectedApps.length})',
                style: const TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
      body: Consumer<AllowedAppsProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading your apps...'),
                  SizedBox(height: 8),
                  Text('Please wait', style: TextStyle(fontSize: 12)),
                ],
              ),
            );
          }

          if (provider.errorMessage.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(provider.errorMessage, textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => provider.refreshApps(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.allApps.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.api_outlined, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No apps found',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('Make sure app has necessary permissions'),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => provider.refreshApps(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              _buildStatsBar(context, provider),
              _buildFilterChips(context, provider),
              Expanded(
                child: provider.filteredApps.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.all(12),
                        itemCount: provider.filteredApps.length,
                        itemBuilder: (context, index) {
                          final app = provider.filteredApps[index];
                          return _buildAppTile(context, app, provider);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatsBar(BuildContext context, AllowedAppsProvider provider) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            Icons.check_circle,
            '${provider.allowedCount}',
            'Allowed',
            Colors.white,
          ),
          Container(width: 1, height: 30, color: Colors.white.withOpacity(0.3)),
          _buildStatItem(
            Icons.block,
            '${provider.blockedCount}',
            'Blocked',
            Colors.white,
          ),
          Container(width: 1, height: 30, color: Colors.white.withOpacity(0.3)),
          _buildStatItem(
            Icons.apps,
            '${provider.totalCount}',
            'Total',
            Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    IconData icon,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.8)),
        ),
      ],
    );
  }

  Widget _buildFilterChips(BuildContext context, AllowedAppsProvider provider) {
    final filters = ['All', 'Allowed', 'Blocked'];
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final isSelected = provider.selectedFilter == filter;
          return FilterChip(
            label: Text(filter),
            selected: isSelected,
            onSelected: (selected) =>
                selected ? provider.setFilter(filter) : null,
            backgroundColor: Colors.grey.withOpacity(0.1),
            selectedColor: const Color(0xFF3B82F6).withOpacity(0.2),
            labelStyle: TextStyle(
              color: isSelected ? const Color(0xFF3B82F6) : Colors.grey[700],
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
            checkmarkColor: const Color(0xFF3B82F6),
          );
        },
      ),
    );
  }

  Widget _buildAppTile(
    BuildContext context,
    AppInfo app,
    AllowedAppsProvider provider,
  ) {
    final isSelected = _selectedApps.contains(app);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          if (_isSelectionMode) {
            setState(() {
              if (isSelected) {
                _selectedApps.remove(app);
              } else {
                _selectedApps.add(app);
              }
            });
          } else {
            provider.toggleAppAllowed(app);
          }
        },
        onLongPress: () {
          if (!_isSelectionMode) {
            setState(() {
              _isSelectionMode = true;
              _selectedApps.add(app);
            });
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (_isSelectionMode)
                Checkbox(
                  value: isSelected,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selectedApps.add(app);
                      } else {
                        _selectedApps.remove(app);
                      }
                    });
                  },
                  activeColor: const Color(0xFF3B82F6),
                ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    app.iconEmoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.appName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      app.packageName,
                      style: TextStyle(fontSize: 11, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              if (!_isSelectionMode)
                Column(
                  children: [
                    Switch(
                      value: app.isAllowed,
                      onChanged: (value) => provider.toggleAppAllowed(app),
                      activeColor: const Color(0xFF3B82F6),
                      activeTrackColor: const Color(
                        0xFF3B82F6,
                      ).withOpacity(0.5),
                    ),
                    Text(
                      app.isAllowed ? 'Allowed' : 'Blocked',
                      style: TextStyle(
                        fontSize: 10,
                        color: app.isAllowed ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No apps found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try changing your search or filter',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    final provider = context.read<AllowedAppsProvider>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Search Apps'),
        content: TextField(
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter app name...',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (value) => provider.setSearchQuery(value),
        ),
        actions: [
          TextButton(
            onPressed: () => provider.clearSearch(),
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showConfirmDialog(
    String title,
    String message,
    VoidCallback onConfirm, {
    String actionText = 'Confirm',
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('$title completed'),
                  duration: const Duration(seconds: 1),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
            ),
            child: Text(actionText),
          ),
        ],
      ),
    );
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedApps.clear();
    });
  }
}
