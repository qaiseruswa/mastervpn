import 'package:flutter/material.dart';
import 'package:kingvpn/models/server.dart';
import 'package:provider/provider.dart';
import '../providers/vpn_provider.dart';
import '../providers/server_provider.dart';
import '../widgets/vpn_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoading = true;
  DateTime? _lastPressed;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Cache for recommended servers
  List<VPNServer> _cachedServers = [];
  bool _hasLoadedOnce = false;
  bool _isConnecting = false;

  // Pure Black Theme Colors
  static const Color pureBlack = Color(0xFF000000);
  static const Color darkBlack = Color(0xFF0A0A0A);
  static const Color cardBlack = Color(0xFF111111);
  static const Color surfaceBlack = Color(0xFF1A1A1A);
  static const Color accentGreen = Color(0xFF4CAF50);
  static const Color accentBlue = Color(0xFF2196F3);
  static const Color accentOrange = Color(0xFFFF9800);
  static const Color accentRed = Color(0xFFF44336);

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadInitialData();
  }

  void _initAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  void _loadInitialData() async {
    final serverProvider = context.read<ServerProvider>();

    if (serverProvider.allServers.isNotEmpty && !_hasLoadedOnce) {
      _cachedServers = List.from(serverProvider.allServers);
      _hasLoadedOnce = true;
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (serverProvider.servers.isEmpty) {
        await serverProvider.loadServers();
      }
      final vpnProvider = context.read<VPNProvider>();
      await vpnProvider.fetchRealIp();

      _cachedServers = List.from(serverProvider.allServers);
      if (mounted) {
        setState(() {});
      }
    });

    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted && !_hasLoadedOnce) {
      setState(() => _isLoading = false);
      _hasLoadedOnce = true;
    }
  }

  Future<bool> _onWillPop() async {
    final now = DateTime.now();
    if (_lastPressed == null ||
        now.difference(_lastPressed!) > const Duration(seconds: 2)) {
      _lastPressed = now;
      _showSnackBar(context, 'Press back again to exit', Colors.grey);
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vpnProvider = context.watch<VPNProvider>();
    final serverProvider = context.watch<ServerProvider>();
    final size = MediaQuery.of(context).size;

    final displayServers = _cachedServers.isNotEmpty
        ? _cachedServers
        : serverProvider.allServers;
    final fastestServer = displayServers.isNotEmpty
        ? displayServers.reduce((a, b) => a.ping < b.ping ? a : b)
        : null;
    final recommendedServer = displayServers.isNotEmpty
        ? _getRecommendedServer(displayServers)
        : null;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [pureBlack, darkBlack, pureBlack],
            ),
          ),
          child: SafeArea(
            child: _isLoading && !_hasLoadedOnce
                ? const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(accentGreen),
                    ),
                  )
                : RefreshIndicator(
                    color: accentGreen,
                    onRefresh: () async {
                      await context.read<ServerProvider>().loadServers();
                      _cachedServers = List.from(
                        context.read<ServerProvider>().allServers,
                      );
                      await context.read<VPNProvider>().fetchRealIp();
                      if (mounted) setState(() {});
                    },
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        children: [
                          SizedBox(height: size.height * 0.02),
                          _buildHeader(context),
                          SizedBox(height: size.height * 0.03),
                          _buildConnectionCard(context, vpnProvider),
                          SizedBox(height: size.height * 0.03),
                          _buildStatsRow(context, vpnProvider),
                          SizedBox(height: size.height * 0.03),
                          SizedBox(height: size.height * 0.02),
                          _buildServerSection(
                            context,
                            vpnProvider,
                            displayServers,
                            fastestServer,
                            recommendedServer,
                          ),
                          SizedBox(height: size.height * 0.03),
                          _buildFeaturesSection(context),
                          SizedBox(height: size.height * 0.04),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  VPNServer? _getRecommendedServer(List<VPNServer> servers) {
    if (servers.isEmpty) return null;

    final sorted = List<VPNServer>.from(servers);
    sorted.sort((a, b) {
      final scoreA = (a.ping * 0.6) + (a.load * 0.4);
      final scoreB = (b.ping * 0.6) + (b.load * 0.4);
      return scoreA.compareTo(scoreB);
    });

    return sorted.first;
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'KingVPN',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: accentGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accentGreen.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: accentGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Secure Connection',
                      style: TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            children: [
              _buildGlassIcon(
                icon: Icons.public,
                onPressed: () => Navigator.pushNamed(context, '/servers'),
              ),
              const SizedBox(width: 12),
              _buildGlassIcon(
                icon: Icons.settings,
                onPressed: () => Navigator.pushNamed(context, '/settings'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGlassIcon({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 22),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildConnectionCard(BuildContext context, VPNProvider vpnProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Center(
            child: vpnProvider.isConnected
                ? AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseAnimation.value,
                        child: VPNButton(
                          isConnected: vpnProvider.isConnected,
                          isConnecting: vpnProvider.isConnecting,
                          onTap: () => _handleVPNTap(context, vpnProvider),
                        ),
                      );
                    },
                  )
                : VPNButton(
                    isConnected: vpnProvider.isConnected,
                    isConnecting: vpnProvider.isConnecting,
                    onTap: () => _handleVPNTap(context, vpnProvider),
                  ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: cardBlack,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: vpnProvider.isConnected
                    ? accentGreen.withOpacity(0.3)
                    : vpnProvider.hasError
                    ? accentRed.withOpacity(0.3)
                    : Colors.white.withOpacity(0.08),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                _buildStatusRow(vpnProvider),
                if (vpnProvider.isConnected) ...[
                  const SizedBox(height: 20),
                  _buildInfoTile(
                    icon: Icons.public,
                    label: 'Connected Server',
                    value: 'KingVPN Server', // ✅ Changed to show local config
                  ),
                  const SizedBox(height: 16),
                  _buildInfoTile(
                    icon: Icons.devices,
                    label: 'Your IP',
                    value: vpnProvider.realIp.isEmpty
                        ? 'Detecting...'
                        : vpnProvider.realIp,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoTile(
                    icon: Icons.vpn_key,
                    label: 'VPN IP',
                    value: vpnProvider.vpnIp.isEmpty
                        ? 'Protected'
                        : vpnProvider.vpnIp,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoTile(
                    icon: Icons.timer,
                    label: 'Connection Time',
                    value: vpnProvider.formattedDuration,
                  ),
                  const SizedBox(height: 16),
                  _buildInfoTile(
                    icon: Icons.cloud_upload,
                    label: 'Data Used',
                    value: vpnProvider.formattedDataUsage,
                  ),
                ],
                if (vpnProvider.hasError) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: accentRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accentRed.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: accentRed,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            vpnProvider.errorMessage,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => vpnProvider.resetError(),
                          style: TextButton.styleFrom(
                            foregroundColor: accentGreen,
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(VPNProvider vpnProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'STATUS',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: vpnProvider.isConnected
                ? accentGreen.withOpacity(0.15)
                : vpnProvider.isConnecting
                ? accentOrange.withOpacity(0.15)
                : accentRed.withOpacity(0.15),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: vpnProvider.isConnected
                  ? accentGreen.withOpacity(0.3)
                  : vpnProvider.isConnecting
                  ? accentOrange.withOpacity(0.3)
                  : accentRed.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: vpnProvider.isConnected
                      ? accentGreen
                      : vpnProvider.isConnecting
                      ? accentOrange
                      : accentRed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                vpnProvider.isConnected
                    ? 'PROTECTED'
                    : vpnProvider.isConnecting
                    ? 'CONNECTING'
                    : vpnProvider.hasError
                    ? 'ERROR'
                    : 'DISCONNECTED',
                style: TextStyle(
                  color: vpnProvider.isConnected
                      ? accentGreen
                      : vpnProvider.isConnecting
                      ? accentOrange
                      : accentRed,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: surfaceBlack,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 18, color: accentGreen),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(BuildContext context, VPNProvider vpnProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _buildStatCard(
            icon: Icons.cloud_download,
            title: 'DOWNLOAD',
            value: vpnProvider.isConnected
                ? vpnProvider.formattedDownloadSpeed
                : '0 KB/s',
            color: accentBlue,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            icon: Icons.cloud_upload,
            title: 'UPLOAD',
            value: vpnProvider.isConnected
                ? vpnProvider.formattedUploadSpeed
                : '0 KB/s',
            color: accentGreen,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            icon: Icons.data_usage,
            title: 'DATA',
            value: vpnProvider.formattedDataUsage,
            color: accentOrange,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: cardBlack,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServerSection(
    BuildContext context,
    VPNProvider vpnProvider,
    List<VPNServer> servers,
    VPNServer? fastestServer,
    VPNServer? recommendedServer,
  ) {
    if (servers.isEmpty) {
      return const SizedBox.shrink();
    }

    final topServers = servers.length > 6 ? servers.sublist(0, 6) : servers;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '⭐ RECOMMENDED SERVERS',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: topServers.length,
              itemBuilder: (context, index) {
                final server = topServers[index];
                final isFastest = fastestServer?.id == server.id;
                final isRecommended = recommendedServer?.id == server.id;
                return _buildServerCard(
                  server,
                  isFastest,
                  isRecommended,
                  vpnProvider,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServerCard(
    VPNServer server,
    bool isFastest,
    bool isRecommended,
    VPNProvider vpnProvider,
  ) {
    final isDisabled = vpnProvider.isConnected || vpnProvider.isConnecting;

    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: cardBlack,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isFastest
              ? accentGreen.withOpacity(0.5)
              : Colors.white.withOpacity(0.08),
          width: isFastest ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: isDisabled
            ? null
            : () async {
                // ✅ Using local config instead of server connection
                _showSnackBar(context, 'Connecting to VPN...', accentBlue);

                final success = await vpnProvider.connectWithLocalConfig();

                if (success && mounted) {
                  _showSnackBar(context, '✅ VPN Connected!', accentGreen);
                  setState(() {});
                } else if (mounted) {
                  _showSnackBar(context, '❌ Connection failed', accentRed);
                }
              },
        borderRadius: BorderRadius.circular(20),
        child: Opacity(
          opacity: isDisabled ? 0.5 : 1.0,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      server.flagEmoji,
                      style: const TextStyle(fontSize: 32),
                    ),
                    if (isFastest)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: accentGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'FASTEST',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 7,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  server.country,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.speed, size: 10, color: Colors.white54),
                    const SizedBox(width: 4),
                    Text(
                      '${server.ping} ms',
                      style: const TextStyle(
                        fontSize: 9,
                        color: Colors.white54,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: server.isLowLoad ? accentGreen : accentOrange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${server.load.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 9,
                        color: server.isLowLoad ? accentGreen : accentOrange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturesSection(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: cardBlack,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          _buildFeatureItem(Icons.security, 'No Logs'),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.1)),
          _buildFeatureItem(Icons.speed, '10+ Gbps'),
          Container(width: 1, height: 40, color: Colors.white.withOpacity(0.1)),
          _buildFeatureItem(Icons.public, '50+ Servers'),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: accentGreen, size: 22),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ UPDATED: Main VPN button handler - uses local config
  void _handleVPNTap(BuildContext context, VPNProvider vpnProvider) async {
    if (vpnProvider.isConnected) {
      _showDisconnectDialog(context);
    } else if (vpnProvider.isConnecting) {
      _showSnackBar(context, 'Already connecting...', accentOrange);
    } else {
      // ✅ Using local .ovpn file (kingvpn.ovpn)
      _showSnackBar(context, 'Connecting to VPN...', accentBlue);

      final success = await vpnProvider.connectWithLocalConfig();

      if (success && mounted) {
        _showSnackBar(context, '✅ Connected to VPN!', accentGreen);
        setState(() {});
      } else if (mounted) {
        _showSnackBar(
          context,
          '❌ Connection failed. Please try again.',
          accentRed,
        );
      }
    }
  }

  void _showDisconnectDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Disconnect VPN?'),
        content: const Text('Your real IP address will be exposed.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: cardBlack,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: const TextStyle(color: Colors.white70),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<VPNProvider>().disconnect();
              _showSnackBar(context, 'VPN Disconnected', accentOrange);
              setState(() {});
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: accentGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Disconnect'),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
