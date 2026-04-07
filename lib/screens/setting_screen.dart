import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/settings_provider.dart';
import '../providers/vpn_provider.dart';
import '../providers/allowed_apps_provider.dart';
import '../config/app_config.dart';
import '../services/storage_service.dart';
import '../services/vpn_service.dart';
import 'subscription_screen.dart';
import 'profile_screen.dart';
import 'support_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_screen.dart';
import 'allowed_apps_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isLoading = false;
  final _feedbackController = TextEditingController();
  final _emailController = TextEditingController();
  String _selectedFeedbackType = 'Bug Report';
  double _satisfactionRating = 3;
  bool _sendDiagnostics = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadSavedFeedback();
    // Initialize allowed apps provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AllowedAppsProvider>().loadInstalledApps();
    });
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() => _isLoading = false);
  }

  Future<void> _loadSavedFeedback() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _sendDiagnostics = prefs.getBool('send_diagnostics') ?? true;
      _selectedFeedbackType =
          prefs.getString('feedback_feedback_type') ?? 'Bug Report';
      _satisfactionRating = prefs.getDouble('feedback_rating') ?? 3;
      _emailController.text = prefs.getString('feedback_email') ?? '';
      _feedbackController.text = prefs.getString('feedback_message') ?? '';
    });
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A), // Dark black background
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(color: Colors.white)),
        elevation: 0,
        centerTitle: true,
        backgroundColor: const Color(0xFF0A0A0A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              _loadSettings();
              _showSnackBar('Settings refreshed');
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                _buildPremiumCard(),
                const SizedBox(height: 12),
                _buildConnectionCard(),
                const SizedBox(height: 12),
                _buildSecurityCard(),
                const SizedBox(height: 12),
                _buildProtocolCard(),
                const SizedBox(height: 12),
                _buildAllowedAppsCard(),
                const SizedBox(height: 12),
                _buildAccountCard(),
                const SizedBox(height: 12),
                _buildFeedbackCard(),
                const SizedBox(height: 12),
                _buildSupportCard(),
                const SizedBox(height: 20),
              ],
            ),
    );
  }

  // ==================== PREMIUM CARD ====================
  Widget _buildPremiumCard() {
    final settingsProvider = context.watch<SettingsProvider>();

    if (settingsProvider.isPro) {
      return GestureDetector(
        onTap: () => _navigateToSubscription(),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF59E0B), Color(0xFFF97316)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.orange.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 12,
            ),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.workspace_premium,
                color: Colors.white,
                size: 28,
              ),
            ),
            title: const Text(
              'Premium Member',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            subtitle: const Text(
              'Tap to manage subscription',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 18),
                  SizedBox(width: 4),
                  Text('Active', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => _navigateToSubscription(),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.workspace_premium,
              color: Colors.white,
              size: 28,
            ),
          ),
          title: const Text(
            'Upgrade to Premium',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          subtitle: const Text(
            'Get 50% OFF • Unlimited servers • No ads',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'UPGRADE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==================== CONNECTION CARD ====================
  Widget _buildConnectionCard() {
    final settingsProvider = context.watch<SettingsProvider>();

    return Card(
      elevation: 4,
      color: const Color(0xFF1A1A1A), // Dark card background
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.speed, size: 22, color: Color(0xFF3B82F6)),
                SizedBox(width: 12),
                Text(
                  'Connection',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            title: const Text(
              'Auto Connect',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Connect automatically on app start',
              style: TextStyle(color: Colors.grey),
            ),
            value: settingsProvider.autoConnect,
            onChanged: (value) {
              settingsProvider.setAutoConnect(value);
              _showSnackBar(
                value ? 'Auto Connect enabled' : 'Auto Connect disabled',
              );
            },
            secondary: const Icon(
              Icons.autorenew,
              color: Color(0xFF3B82F6),
              size: 22,
            ),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            title: const Text(
              'Connect on Wi-Fi',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Auto-connect on trusted Wi-Fi',
              style: TextStyle(color: Colors.grey),
            ),
            value: settingsProvider.autoConnectWifi,
            onChanged: (value) {
              settingsProvider.setAutoConnectWifi(value);
              _showSnackBar(
                value ? 'Wi-Fi Connect enabled' : 'Wi-Fi Connect disabled',
              );
            },
            secondary: const Icon(
              Icons.wifi,
              color: Color(0xFF10B981),
              size: 22,
            ),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(
              Icons.timer,
              color: Color(0xFFF59E0B),
              size: 22,
            ),
            title: const Text(
              'Connection Timeout',
              style: TextStyle(color: Colors.white),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.remove,
                      size: 18,
                      color: Colors.white,
                    ),
                    onPressed: () {
                      if (settingsProvider.connectionTimeout > 10) {
                        settingsProvider.setConnectionTimeout(
                          settingsProvider.connectionTimeout - 5,
                        );
                        _showSnackBar(
                          'Timeout set to ${settingsProvider.connectionTimeout}s',
                        );
                      }
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${settingsProvider.connectionTimeout}s',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    onPressed: () {
                      if (settingsProvider.connectionTimeout < 60) {
                        settingsProvider.setConnectionTimeout(
                          settingsProvider.connectionTimeout + 5,
                        );
                        _showSnackBar(
                          'Timeout set to ${settingsProvider.connectionTimeout}s',
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==================== SECURITY CARD ====================
  Widget _buildSecurityCard() {
    final settingsProvider = context.watch<SettingsProvider>();

    return Card(
      elevation: 4,
      color: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.shield, size: 22, color: Color(0xFF10B981)),
                SizedBox(width: 12),
                Text(
                  'Security',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            title: const Text(
              'Kill Switch',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Block internet if VPN disconnects',
              style: TextStyle(color: Colors.grey),
            ),
            value: settingsProvider.killSwitch,
            onChanged: (value) {
              settingsProvider.setKillSwitch(value);
              _showSnackBar(
                value ? 'Kill Switch enabled' : 'Kill Switch disabled',
              );
            },
            secondary: const Icon(
              Icons.power_settings_new,
              color: Color(0xFFEF4444),
              size: 22,
            ),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            title: const Text(
              'DNS Leak Protection',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Prevent DNS leaks while connected',
              style: TextStyle(color: Colors.grey),
            ),
            value: settingsProvider.dnsLeakProtection,
            onChanged: (value) {
              settingsProvider.setDnsLeakProtection(value);
              _showSnackBar(
                value
                    ? 'DNS Leak Protection enabled'
                    : 'DNS Leak Protection disabled',
              );
            },
            secondary: const Icon(
              Icons.dns,
              color: Color(0xFF8B5CF6),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== PROTOCOL CARD ====================
  Widget _buildProtocolCard() {
    final settingsProvider = context.watch<SettingsProvider>();

    return Card(
      elevation: 4,
      color: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.settings_ethernet,
                  size: 22,
                  color: Color(0xFFF59E0B),
                ),
                SizedBox(width: 12),
                Text(
                  'Protocol',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(
              Icons.swap_horiz,
              color: Color(0xFF3B82F6),
              size: 22,
            ),
            title: const Text(
              'VPN Protocol',
              style: TextStyle(color: Colors.white),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    settingsProvider.selectedProtocol.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                      color: Color(0xFF3B82F6),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
              ],
            ),
            onTap: () => _showProtocolDialog(context),
          ),
        ],
      ),
    );
  }

  // ==================== ALLOWED APPS CARD ====================
  Widget _buildAllowedAppsCard() {
    return Consumer<AllowedAppsProvider>(
      builder: (context, provider, child) {
        return Card(
          elevation: 4,
          color: const Color(0xFF1A1A1A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.apps, size: 22, color: Color(0xFF8B5CF6)),
                    SizedBox(width: 12),
                    Text(
                      'App Management',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                leading: const Icon(
                  Icons.check_circle_outline,
                  color: Color(0xFF10B981),
                  size: 22,
                ),
                title: const Text(
                  'Allowed Apps',
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  '${provider.allowedCount} of ${provider.totalCount} apps allowed',
                  style: const TextStyle(color: Colors.grey),
                ),
                trailing: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.chevron_right, size: 20, color: Colors.grey),
                  ],
                ),
                onTap: () => _navigateToAllowedApps(),
              ),
              const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => provider.selectAll(),
                        icon: const Icon(Icons.select_all, size: 18),
                        label: const Text('Allow All'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B82F6),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => provider.selectNone(),
                        icon: const Icon(Icons.block, size: 18),
                        label: const Text('Block All'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==================== ACCOUNT CARD ====================
  Widget _buildAccountCard() {
    return Card(
      elevation: 4,
      color: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.account_circle, size: 22, color: Color(0xFF10B981)),
                SizedBox(width: 12),
                Text(
                  'Account',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(
              Icons.person,
              color: Color(0xFF3B82F6),
              size: 22,
            ),
            title: const Text('Profile', style: TextStyle(color: Colors.white)),
            subtitle: const Text(
              'View and edit your profile',
              style: TextStyle(color: Colors.grey),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              size: 20,
              color: Colors.grey,
            ),
            onTap: () => _navigateToProfile(),
          ),
        ],
      ),
    );
  }

  // ==================== FEEDBACK CARD ====================
  Widget _buildFeedbackCard() {
    return Card(
      elevation: 4,
      color: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.feedback, size: 22, color: Color(0xFF8B5CF6)),
                SizedBox(width: 12),
                Text(
                  'Feedback',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),

          // Feedback Type Selection
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Feedback Type',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFeedbackTypeChip('Bug Report', Icons.bug_report),
                    _buildFeedbackTypeChip('Feature Request', Icons.star),
                    _buildFeedbackTypeChip('Suggestion', Icons.lightbulb),
                    _buildFeedbackTypeChip('Complaint', Icons.warning),
                    _buildFeedbackTypeChip('Other', Icons.message),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),

          // Rating Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'How satisfied are you?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      onPressed: () {
                        setState(() {
                          _satisfactionRating = index + 1;
                        });
                        _saveFeedbackPreference('rating', _satisfactionRating);
                      },
                      icon: Icon(
                        index < _satisfactionRating
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                        size: 32,
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),

          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),

          // Email Input
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Email (Optional)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'your@email.com',
                    hintStyle: const TextStyle(color: Colors.grey),
                    prefixIcon: const Icon(
                      Icons.email,
                      size: 20,
                      color: Colors.grey,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF2A2A2A)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF2A2A2A)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF3B82F6)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    fillColor: const Color(0xFF0A0A0A),
                    filled: true,
                  ),
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (value) => _saveFeedbackPreference('email', value),
                ),
              ],
            ),
          ),

          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),

          // Feedback Message
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Message',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _feedbackController,
                  maxLines: 4,
                  maxLength: 500,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Tell us about your experience...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF2A2A2A)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF2A2A2A)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF3B82F6)),
                    ),
                    contentPadding: const EdgeInsets.all(16),
                    fillColor: const Color(0xFF0A0A0A),
                    filled: true,
                  ),
                  onChanged: (value) =>
                      _saveFeedbackPreference('message', value),
                ),
              ],
            ),
          ),

          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),

          // Send Diagnostics
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            title: const Text(
              'Send Diagnostic Information',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Help us improve by sending anonymous data',
              style: TextStyle(color: Colors.grey),
            ),
            value: _sendDiagnostics,
            onChanged: (value) {
              setState(() {
                _sendDiagnostics = value;
              });
              _saveFeedbackPreference('diagnostics', value);
              _showSnackBar(
                value ? 'Diagnostics enabled' : 'Diagnostics disabled',
              );
            },
            secondary: const Icon(
              Icons.analytics,
              color: Color(0xFF10B981),
              size: 22,
            ),
          ),

          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),

          // Submit Button
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: _submitFeedback,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Submit Feedback',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // Social Media Links
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              children: [
                const Divider(color: Color(0xFF2A2A2A)),
                const SizedBox(height: 12),
                const Text(
                  'Connect with us',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildSocialButton(
                      Icons.telegram,
                      'Telegram',
                      () => _launchURL('https://t.me/kingvpn'),
                    ),
                    const SizedBox(width: 16),
                    _buildSocialButton(
                      Icons.facebook,
                      'Facebook',
                      () => _launchURL('https://facebook.com/kingvpn'),
                    ),
                    const SizedBox(width: 16),
                    _buildSocialButton(
                      Icons.chat_bubble_outline,
                      'Blog',
                      () => _launchURL('https://blog.kingvpn.com'),
                    ),
                    const SizedBox(width: 16),
                    _buildSocialButton(
                      Icons.alternate_email,
                      'Twitter',
                      () => _launchURL('https://twitter.com/kingvpn'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackTypeChip(String label, IconData icon) {
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: _selectedFeedbackType == label ? Colors.white : Colors.grey,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: _selectedFeedbackType == label
                  ? Colors.white
                  : Colors.grey[400],
            ),
          ),
        ],
      ),
      selected: _selectedFeedbackType == label,
      onSelected: (selected) {
        setState(() {
          _selectedFeedbackType = label;
        });
        _saveFeedbackPreference('feedback_type', label);
        _showSnackBar('Feedback type: $label');
      },
      backgroundColor: const Color(0xFF2A2A2A),
      selectedColor: const Color(0xFF3B82F6),
      checkmarkColor: Colors.white,
    );
  }

  Widget _buildSocialButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          children: [
            Icon(icon, size: 24, color: const Color(0xFF3B82F6)),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitFeedback() async {
    if (_feedbackController.text.isEmpty) {
      _showSnackBar('Please enter your feedback message');
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    // Save feedback locally
    final prefs = await SharedPreferences.getInstance();
    final feedbackList = prefs.getStringList('feedback_history') ?? [];
    final feedbackData = {
      'type': _selectedFeedbackType,
      'rating': _satisfactionRating,
      'message': _feedbackController.text,
      'email': _emailController.text,
      'diagnostics': _sendDiagnostics,
      'timestamp': DateTime.now().toIso8601String(),
    };
    feedbackList.add(feedbackData.toString());
    await prefs.setStringList('feedback_history', feedbackList);

    // Clear form
    _feedbackController.clear();
    _emailController.clear();
    setState(() {
      _selectedFeedbackType = 'Bug Report';
      _satisfactionRating = 3;
    });

    Navigator.pop(context); // Close loading dialog

    // Show success dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 10),
            Text('Thank You!', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'Your feedback has been submitted successfully.\n\nWe appreciate your input and will use it to improve our service.',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF3B82F6)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveFeedbackPreference(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) {
      await prefs.setString('feedback_$key', value);
    } else if (value is bool) {
      await prefs.setBool('feedback_$key', value);
    } else if (value is double) {
      await prefs.setDouble('feedback_$key', value);
    } else if (value is int) {
      await prefs.setInt('feedback_$key', value);
    }
  }

  // ==================== SUPPORT CARD ====================
  Widget _buildSupportCard() {
    return Card(
      elevation: 4,
      color: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.support_agent, size: 22, color: Color(0xFF10B981)),
                SizedBox(width: 12),
                Text(
                  'Support & About',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(
              Icons.email,
              color: Color(0xFF3B82F6),
              size: 22,
            ),
            title: const Text(
              'Contact Support',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Get help 24/7',
              style: TextStyle(color: Colors.grey),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              size: 20,
              color: Colors.grey,
            ),
            onTap: () => _navigateToSupport(),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(
              Icons.privacy_tip,
              color: Color(0xFF8B5CF6),
              size: 22,
            ),
            title: const Text(
              'Privacy Policy',
              style: TextStyle(color: Colors.white),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              size: 20,
              color: Colors.grey,
            ),
            onTap: () => _navigateToPrivacy(),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(
              Icons.description,
              color: Color(0xFFF59E0B),
              size: 22,
            ),
            title: const Text(
              'Terms of Service',
              style: TextStyle(color: Colors.white),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              size: 20,
              color: Colors.grey,
            ),
            onTap: () => _navigateToTerms(),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(Icons.info, color: Color(0xFF6B7280), size: 22),
            title: const Text('About', style: TextStyle(color: Colors.white)),
            subtitle: Text(
              'Version ${AppConfig.version}',
              style: const TextStyle(color: Colors.grey),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              size: 20,
              color: Colors.grey,
            ),
            onTap: () => _showAboutDialog(context),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(
              Icons.history,
              color: Color(0xFF10B981),
              size: 22,
            ),
            title: const Text(
              'Feedback History',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'View your past feedback',
              style: TextStyle(color: Colors.grey),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              size: 20,
              color: Colors.grey,
            ),
            onTap: () => _showFeedbackHistory(context),
          ),
          const Divider(height: 0, thickness: 1, color: Color(0xFF2A2A2A)),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: const Icon(
              Icons.delete_outline,
              color: Color(0xFFEF4444),
              size: 22,
            ),
            title: const Text(
              'Clear Data',
              style: TextStyle(color: Colors.white),
            ),
            subtitle: const Text(
              'Reset all settings',
              style: TextStyle(color: Colors.grey),
            ),
            trailing: const Icon(
              Icons.chevron_right,
              size: 20,
              color: Colors.grey,
            ),
            onTap: () => _showClearDataDialog(context),
          ),
        ],
      ),
    );
  }

  void _showFeedbackHistory(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => FutureBuilder(
        future: SharedPreferences.getInstance(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final prefs = snapshot.data!;
          final feedbackList = prefs.getStringList('feedback_history') ?? [];

          return AlertDialog(
            backgroundColor: const Color(0xFF1A1A1A),
            title: const Text(
              'Feedback History',
              style: TextStyle(color: Colors.white),
            ),
            content: feedbackList.isEmpty
                ? const Text(
                    'No feedback submitted yet',
                    style: TextStyle(color: Colors.white),
                  )
                : SizedBox(
                    width: double.maxFinite,
                    height: 300,
                    child: ListView.builder(
                      itemCount: feedbackList.length,
                      itemBuilder: (context, index) {
                        return ListTile(
                          title: Text(
                            'Feedback #${feedbackList.length - index}',
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            feedbackList[index].substring(
                              0,
                              feedbackList[index].length > 50
                                  ? 50
                                  : feedbackList[index].length,
                            ),
                            style: const TextStyle(color: Colors.grey),
                          ),
                          dense: true,
                        );
                      },
                    ),
                  ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Close',
                  style: TextStyle(color: Color(0xFF3B82F6)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ==================== NAVIGATION METHODS ====================
  void _navigateToSubscription() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SubscriptionScreen()),
    );
  }

  void _navigateToProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileScreen()),
    );
  }

  void _navigateToSupport() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SupportScreen()),
    );
  }

  void _navigateToPrivacy() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()),
    );
  }

  void _navigateToTerms() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TermsScreen()),
    );
  }

  void _navigateToAllowedApps() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AllowedAppsScreen()),
    );
  }

  // ==================== DIALOGS ====================
  void _showProtocolDialog(BuildContext context) {
    final settingsProvider = context.read<SettingsProvider>();
    final protocols = ['VLESS', 'VMess', 'Trojan', 'Shadowsocks'];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: const Text(
                'Select Protocol',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const Divider(height: 0, color: Color(0xFF2A2A2A)),
            ...protocols.map((protocol) {
              return ListTile(
                leading: Icon(
                  settingsProvider.selectedProtocol.toUpperCase() ==
                          protocol.toUpperCase()
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: const Color(0xFF3B82F6),
                ),
                title: Text(
                  protocol,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  _getProtocolDescription(protocol),
                  style: const TextStyle(color: Colors.grey),
                ),
                onTap: () {
                  settingsProvider.setSelectedProtocol(protocol.toLowerCase());
                  Navigator.pop(context);
                  _showSnackBar('Protocol changed to $protocol');
                },
              );
            }),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Row(
          children: [
            Icon(Icons.vpn_key, color: Color(0xFF3B82F6)),
            SizedBox(width: 10),
            Text('About KingVPN', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.security, size: 60, color: Color(0xFF3B82F6)),
            const SizedBox(height: 16),
            Text(
              'KingVPN v${AppConfig.version}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Secure & Fast VPN Service',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text(
              'Protect your privacy with our secure VPN service. '
              'No logs, fast servers, and military-grade encryption.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.privacy_tip, color: Color(0xFF3B82F6)),
                  onPressed: () => _navigateToPrivacy(),
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.description, color: Color(0xFF3B82F6)),
                  onPressed: () => _navigateToTerms(),
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(Icons.star, color: Color(0xFF3B82F6)),
                  onPressed: () => _rateApp(context),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Color(0xFF3B82F6)),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    final settingsProvider = context.read<SettingsProvider>();
    final allowedAppsProvider = context.read<AllowedAppsProvider>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFF1A1A1A),
        title: const Text(
          'Clear All Data',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'This will reset all your settings and feedback history. This action cannot be undone.',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              await settingsProvider.clearAllData();
              await StorageService.clearAll();
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('feedback_history');
              await prefs.remove('allowed_apps_list');
              allowedAppsProvider.selectAll(); // Reset allowed apps
              Navigator.pop(context);
              _showSnackBar('All data cleared successfully');
              setState(() {});
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  // ==================== HELPER METHODS ====================
  String _getProtocolDescription(String protocol) {
    switch (protocol.toLowerCase()) {
      case 'vless':
        return 'Modern protocol, best performance';
      case 'vmess':
        return 'Reliable, widely supported';
      case 'trojan':
        return 'Lightweight, high speed';
      case 'shadowsocks':
        return 'Simple and fast proxy';
      default:
        return 'Standard VPN protocol';
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1A1A1A),
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _rateApp(BuildContext context) {
    _showSnackBar('Rate us on Play Store!');
  }
}
