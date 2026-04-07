import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy Policy',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Last updated: January 1, 2024',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            _buildSection(
              '1. Information We Collect',
              'We collect minimal information to provide our VPN service:\n\n'
                  '• Account information (email address)\n'
                  '• Payment information (processed securely by third parties)\n'
                  '• App usage statistics (anonymous)\n'
                  '• Device information for compatibility',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '2. What We DO NOT Collect',
              'We have a strict no-logs policy:\n\n'
                  '• No browsing history\n'
                  '• No connection timestamps\n'
                  '• No IP addresses\n'
                  '• No DNS queries\n'
                  '• No bandwidth usage logs',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '3. How We Use Your Information',
              'We use the limited information we collect to:\n\n'
                  '• Provide and maintain our VPN service\n'
                  '• Process your payments\n'
                  '• Improve our app performance\n'
                  '• Send important service updates',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '4. Data Security',
              'We use industry-standard encryption to protect your data. '
                  'All payment information is processed through secure, PCI-compliant payment processors.',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '5. Third-Party Services',
              'We use trusted third-party services for:\n\n'
                  '• Payment processing (Stripe, PayPal)\n'
                  '• Analytics (anonymous only)\n'
                  '• Crash reporting',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '6. Your Rights',
              'You have the right to:\n\n'
                  '• Access your personal data\n'
                  '• Request data deletion\n'
                  '• Opt-out of analytics\n'
                  '• Cancel your subscription anytime',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '7. Contact Us',
              'If you have questions about this Privacy Policy, contact us at:\n\n'
                  'Email: privacy@kingvpn.com',
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(content, style: const TextStyle(fontSize: 14, height: 1.5)),
      ],
    );
  }
}
