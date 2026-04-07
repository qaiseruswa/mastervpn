import 'package:flutter/material.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Service'),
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
              'Terms of Service',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              'Last updated: January 1, 2024',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            _buildSection(
              '1. Acceptance of Terms',
              'By downloading, installing, or using King VPN, you agree to be bound by these Terms of Service.',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '2. Service Description',
              'King VPN provides virtual private network services that encrypt your internet connection '
                  'and protect your online privacy.',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '3. User Obligations',
              'You agree to:\n\n'
                  '• Use the service for lawful purposes only\n'
                  '• Not attempt to bypass security measures\n'
                  '• Not use the service for illegal activities\n'
                  '• Respect intellectual property rights\n'
                  '• Not share your account credentials',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '4. Subscription and Payments',
              '• Premium features require a paid subscription\n'
                  '• Subscriptions auto-renew unless cancelled\n'
                  '• You can cancel anytime from account settings\n'
                  '• Refunds available within 30 days of purchase',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '5. Fair Usage Policy',
              'We reserve the right to limit excessive bandwidth usage that affects other users. '
                  'Premium users have higher bandwidth limits.',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '6. Termination',
              'We may terminate or suspend your account immediately for violations of these terms. '
                  'You may cancel your account at any time.',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '7. Limitation of Liability',
              'King VPN is provided "as is" without warranties. We are not liable for any damages '
                  'arising from your use of the service.',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '8. Changes to Terms',
              'We may modify these terms at any time. Continued use of the service constitutes '
                  'acceptance of the modified terms.',
            ),

            const SizedBox(height: 20),

            _buildSection(
              '9. Contact Information',
              'For questions about these Terms, contact us at:\n\n'
                  'Email: legal@kingvpn.com',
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
