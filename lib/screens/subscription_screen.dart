// import 'package:flutter/material.dart';
// import 'package:kingvpn/config/colors.dart';
// import 'package:provider/provider.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../providers/settings_provider.dart';
// import '../config/app_config.dart';

// class SubscriptionScreen extends StatefulWidget {
//   const SubscriptionScreen({super.key});

//   @override
//   State<SubscriptionScreen> createState() => _SubscriptionScreenState();
// }

// class _SubscriptionScreenState extends State<SubscriptionScreen> {
//   bool _isProcessing = false;
//   String? _selectedPlanId;
//   int _selectedPlanIndex = 1;
//   final List<String> _paymentMethods = [
//     'Card',
//     'PayPal',
//     'Google Pay',
//     'Apple Pay',
//   ];
//   String _selectedPaymentMethod = 'Card';
//   bool _termsAccepted = false;

//   final List<Map<String, dynamic>> _plans = [
//     {
//       'id': 'monthly',
//       'name': 'Monthly',
//       'price': '\$9.99',
//       'period': 'month',
//       'days': 30,
//       'save': 0,
//       'color': Colors.green, // ✅ Green color
//       'popular': false,
//       'features': ['Full Access', '1 Device', 'Standard Support'],
//     },
//     {
//       'id': 'yearly',
//       'name': 'Yearly',
//       'price': '\$59.99',
//       'period': 'year',
//       'days': 365,
//       'save': 50,
//       'color': Colors.green, // ✅ Green color
//       'popular': true,
//       'features': [
//         'Full Access',
//         '5 Devices',
//         'Priority Support',
//         'Kill Switch',
//       ],
//     },
//     {
//       'id': 'lifetime',
//       'name': 'Lifetime',
//       'price': '\$149.99',
//       'period': 'lifetime',
//       'days': 99999,
//       'save': 70,
//       'color': Colors.green.shade300, // ✅ Light green
//       'popular': false,
//       'features': [
//         'Full Access',
//         'Unlimited Devices',
//         'Lifetime Updates',
//         '24/7 Support',
//       ],
//     },
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadSavedPreferences();
//     _loadCurrentPlan();
//   }

//   Future<void> _loadSavedPreferences() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _selectedPaymentMethod = prefs.getString('payment_method') ?? 'Card';
//     });
//   }

//   Future<void> _loadCurrentPlan() async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedPlan = prefs.getString('purchase_plan');
//     if (savedPlan != null) {
//       final index = _plans.indexWhere((plan) => plan['id'] == savedPlan);
//       if (index != -1) {
//         setState(() {
//           _selectedPlanIndex = index;
//         });
//       }
//     }
//   }

//   Future<void> _savePaymentMethod(String method) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('payment_method', method);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final settingsProvider = context.watch<SettingsProvider>();
//     final isPro = settingsProvider.isPro;

//     return Scaffold(
//       backgroundColor: Colors.black, // ✅ Black background
//       appBar: AppBar(
//         title: const Text(
//           'Premium Subscription',
//           style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
//         ),
//         centerTitle: true,
//         elevation: 0,
//         backgroundColor: Colors.black,
//         foregroundColor: Colors.white,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           if (!isPro)
//             TextButton(
//               onPressed: () => _showRestoreDialog(context),
//               child: Text(
//                 'Restore',
//                 style: TextStyle(color: Colors.green), // ✅ Green text
//               ),
//             ),
//         ],
//       ),
//       body: _buildSubscriptionUI(context, isPro),
//     );
//   }

//   Widget _buildSubscriptionUI(BuildContext context, bool isPro) {
//     return Stack(
//       children: [
//         SingleChildScrollView(
//           physics: const BouncingScrollPhysics(),
//           child: Column(
//             children: [
//               _buildHeader(context, isPro),
//               if (!isPro) ...[
//                 _buildLimitedOffer(),
//                 _buildPricingCards(context),
//                 _buildFeaturesGrid(context),
//                 _buildPaymentMethodSelector(context),
//                 _buildTermsAndConditions(context),
//                 _buildSubscribeButton(context),
//               ] else ...[
//                 _buildPremiumInfoCard(context),
//               ],
//               _buildFooter(context),
//               const SizedBox(height: 30),
//             ],
//           ),
//         ),
//         if (_isProcessing)
//           Container(
//             color: Colors.black.withOpacity(0.7),
//             child: const Center(
//               child: Card(
//                 elevation: 5,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.all(Radius.circular(20)),
//                 ),
//                 child: Padding(
//                   padding: EdgeInsets.all(20),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       CircularProgressIndicator(
//                         valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
//                       ),
//                       SizedBox(height: 16),
//                       Text('Processing your request...'),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//       ],
//     );
//   }

//   Widget _buildHeader(BuildContext context, bool isPro) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: isPro
//               ? [Colors.green.shade700, Colors.green.shade900]
//               : [Colors.green.shade600, Colors.green.shade800],
//         ),
//         borderRadius: const BorderRadius.only(
//           bottomLeft: Radius.circular(30),
//           bottomRight: Radius.circular(30),
//         ),
//       ),
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.2),
//                   blurRadius: 10,
//                   offset: const Offset(0, 5),
//                 ),
//               ],
//             ),
//             child: Icon(
//               isPro ? Icons.verified : Icons.workspace_premium,
//               size: 40,
//               color: isPro ? Colors.green : Colors.green.shade600,
//             ),
//           ),
//           const SizedBox(height: 16),
//           Text(
//             isPro ? 'Premium Member! 🎉' : 'Upgrade to Premium',
//             style: const TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 8),
//           Text(
//             isPro
//                 ? 'You have unlimited access to all premium features'
//                 : 'Get unlimited access to all premium features',
//             style: const TextStyle(fontSize: 14, color: Colors.white70),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 16),
//           if (!isPro)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Text(
//                 '30-Day Money Back Guarantee',
//                 style: TextStyle(color: Colors.white, fontSize: 12),
//               ),
//             ),
//           if (isPro)
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.check_circle, size: 14, color: Colors.white),
//                   SizedBox(width: 4),
//                   Text(
//                     'Active Subscription',
//                     style: TextStyle(color: Colors.white, fontSize: 12),
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPremiumInfoCard(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         children: [
//           Card(
//             elevation: 5,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(20),
//             ),
//             color: Colors.grey.shade900, // ✅ Dark card
//             child: Container(
//               width: double.infinity,
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 children: [
//                   const Icon(Icons.verified, size: 50, color: Colors.green),
//                   const SizedBox(height: 16),
//                   const Text(
//                     'Your Premium Benefits',
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   _buildProInfoRow(
//                     'Current Plan',
//                     'Premium ${_plans[_selectedPlanIndex]['name']}',
//                   ),
//                   const Divider(color: Color.fromARGB(255, 97, 91, 91)),
//                   _buildProInfoRow('Status', 'Active'),
//                   const Divider(color: Color.fromARGB(255, 97, 91, 91)),
//                   _buildProInfoRow(
//                     'Devices',
//                     _plans[_selectedPlanIndex]['id'] == 'lifetime'
//                         ? 'Unlimited'
//                         : 'Up to 5 Devices',
//                   ),
//                   const Divider(color: Color.fromARGB(255, 97, 91, 91)),
//                   _buildProInfoRow('Speed', 'Up to 1 Gbps'),
//                   const Divider(color: Color.fromARGB(255, 97, 91, 91)),
//                   _buildProInfoRow('Support', '24/7 Priority Support'),
//                   if (_plans[_selectedPlanIndex]['id'] != 'lifetime') ...[
//                     const Divider(color: Color.fromARGB(255, 97, 91, 91)),
//                     _buildProInfoRow(
//                       'Next Billing',
//                       '${_plans[_selectedPlanIndex]['period']}ly',
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ),
//           const SizedBox(height: 16),
//           GridView.count(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             crossAxisCount: 2,
//             mainAxisSpacing: 12,
//             crossAxisSpacing: 12,
//             childAspectRatio: 1.5,
//             children: [
//               _buildFeatureItem(
//                 Icons.speed,
//                 '10x Faster',
//                 'Ultra-fast speeds',
//                 Colors.green,
//               ),
//               _buildFeatureItem(
//                 Icons.public,
//                 '50+ Locations',
//                 'Global coverage',
//                 Colors.green,
//               ),
//               _buildFeatureItem(
//                 Icons.devices,
//                 'Multi-device',
//                 _plans[_selectedPlanIndex]['id'] == 'lifetime'
//                     ? 'Unlimited devices'
//                     : 'Up to 5 devices',
//                 Colors.green,
//               ),
//               _buildFeatureItem(
//                 Icons.security,
//                 'Kill Switch',
//                 'Privacy protection',
//                 Colors.green,
//               ),
//               _buildFeatureItem(
//                 Icons.support_agent,
//                 '24/7 Support',
//                 'Priority assistance',
//                 Colors.green,
//               ),
//               _buildFeatureItem(
//                 Icons.no_accounts,
//                 'No Logs',
//                 'Privacy guaranteed',
//                 Colors.green,
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           _buildManageSubscriptionButton(context),
//         ],
//       ),
//     );
//   }

//   Widget _buildManageSubscriptionButton(BuildContext context) {
//     return Column(
//       children: [
//         OutlinedButton.icon(
//           onPressed: () {
//             _showUpgradeOptionsDialog(context);
//           },
//           icon: const Icon(Icons.upgrade, color: Colors.green),
//           label: const Text(
//             'Upgrade Plan',
//             style: TextStyle(color: Colors.green),
//           ),
//           style: OutlinedButton.styleFrom(
//             minimumSize: const Size(double.infinity, 50),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//             ),
//             side: const BorderSide(color: Colors.green),
//           ),
//         ),
//         const SizedBox(height: 12),
//         if (_plans[_selectedPlanIndex]['id'] != 'lifetime')
//           TextButton.icon(
//             onPressed: () {
//               _showCancelSubscriptionDialog(context);
//             },
//             icon: const Icon(Icons.cancel, color: Colors.red),
//             label: const Text(
//               'Cancel Subscription',
//               style: TextStyle(color: Colors.red),
//             ),
//           ),
//       ],
//     );
//   }

//   void _showUpgradeOptionsDialog(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.grey.shade900,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//       ),
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateModal) {
//             return Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Padding(
//                   padding: EdgeInsets.all(16),
//                   child: Text(
//                     'Upgrade Your Plan',
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//                 const Divider(color: Colors.grey),
//                 ..._plans.map((plan) {
//                   final isCurrentPlan =
//                       plan['id'] == _plans[_selectedPlanIndex]['id'];
//                   final canUpgrade =
//                       !isCurrentPlan &&
//                       ((plan['id'] == 'yearly' &&
//                               _plans[_selectedPlanIndex]['id'] == 'monthly') ||
//                           (plan['id'] == 'lifetime' &&
//                               _plans[_selectedPlanIndex]['id'] != 'lifetime'));

//                   return ListTile(
//                     leading: Icon(
//                       isCurrentPlan
//                           ? Icons.check_circle
//                           : (canUpgrade ? Icons.arrow_upward : Icons.lock),
//                       color: isCurrentPlan
//                           ? Colors.green
//                           : (canUpgrade ? Colors.green : Colors.grey),
//                     ),
//                     title: Text(
//                       plan['name'],
//                       style: TextStyle(
//                         color: isCurrentPlan ? Colors.green : Colors.white,
//                         fontWeight: isCurrentPlan
//                             ? FontWeight.bold
//                             : FontWeight.normal,
//                       ),
//                     ),
//                     subtitle: Text(
//                       '${plan['price']}/${plan['period']}',
//                       style: const TextStyle(color: Colors.grey),
//                     ),
//                     trailing: plan['save'] > 0 && !isCurrentPlan
//                         ? Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 8,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.green.withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Text(
//                               'Save ${plan['save']}%',
//                               style: const TextStyle(
//                                 fontSize: 11,
//                                 color: Colors.green,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           )
//                         : null,
//                     enabled: canUpgrade || isCurrentPlan,
//                     onTap: () {
//                       if (canUpgrade) {
//                         Navigator.pop(context);
//                         _handleUpgrade(context, plan);
//                       } else if (isCurrentPlan) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text('This is your current plan'),
//                             duration: Duration(seconds: 1),
//                           ),
//                         );
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           const SnackBar(
//                             content: Text('Please upgrade to yearly first'),
//                             duration: Duration(seconds: 1),
//                           ),
//                         );
//                       }
//                     },
//                   );
//                 }).toList(),
//                 const SizedBox(height: 16),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   Future<void> _handleUpgrade(
//     BuildContext context,
//     Map<String, dynamic> plan,
//   ) async {
//     setState(() {
//       _isProcessing = true;
//     });

//     await Future.delayed(const Duration(seconds: 2));

//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('purchase_plan', plan['id']);
//     await prefs.setString('purchase_date', DateTime.now().toIso8601String());
//     await prefs.setInt('purchase_days', plan['days']);

//     setState(() {
//       _selectedPlanIndex = _plans.indexWhere((p) => p['id'] == plan['id']);
//       _isProcessing = false;
//     });

//     if (mounted) {
//       showDialog(
//         context: context,
//         builder: (context) => AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           title: const Row(
//             children: [
//               Icon(Icons.check_circle, color: Colors.green),
//               SizedBox(width: 10),
//               Text('Plan Updated!'),
//             ],
//           ),
//           content: Text(
//             'Your plan has been upgraded to ${plan['name']} successfully.',
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('OK'),
//             ),
//           ],
//         ),
//       );
//     }
//   }

//   void _showCancelSubscriptionDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text('Cancel Subscription'),
//         content: const Text(
//           'Are you sure you want to cancel your premium subscription?\n\n'
//           'You will lose access to premium features at the end of your billing period.',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('No, Keep It'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               setState(() {
//                 _isProcessing = true;
//               });

//               await Future.delayed(const Duration(seconds: 1));

//               final settingsProvider = context.read<SettingsProvider>();
//               await settingsProvider.setIsPro(false);

//               final prefs = await SharedPreferences.getInstance();
//               await prefs.remove('purchase_plan');
//               await prefs.remove('purchase_date');
//               await prefs.remove('purchase_days');

//               setState(() {
//                 _isProcessing = false;
//               });

//               showDialog(
//                 context: context,
//                 builder: (context) => AlertDialog(
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   title: const Text('Subscription Cancelled'),
//                   content: const Text(
//                     'Your subscription has been cancelled.\n\n'
//                     'You will continue to have premium access until the end of your billing period.',
//                   ),
//                   actions: [
//                     TextButton(
//                       onPressed: () {
//                         Navigator.pop(context);
//                         Navigator.pop(context);
//                       },
//                       child: const Text('OK'),
//                     ),
//                   ],
//                 ),
//               );
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//               foregroundColor: Colors.white,
//             ),
//             child: const Text('Yes, Cancel'),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLimitedOffer() {
//     return Container(
//       margin: const EdgeInsets.all(16),
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.red.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.red.withOpacity(0.3)),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: Colors.red.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(Icons.timer, color: Colors.red),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Limited Time Offer',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                     color: Colors.white,
//                   ),
//                 ),
//                 Text(
//                   'Save 50% on yearly plan - Offer ends soon!',
//                   style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
//                 ),
//               ],
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//             decoration: BoxDecoration(
//               color: Colors.red,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: const Text(
//               'HOT',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 10,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPricingCards(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               Expanded(child: _buildPlanCard(_plans[0], index: 0)),
//               const SizedBox(width: 12),
//               Expanded(child: _buildPlanCard(_plans[1], index: 1)),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _buildPlanCard(_plans[2], index: 2),
//         ],
//       ),
//     );
//   }

//   Widget _buildPlanCard(Map<String, dynamic> plan, {required int index}) {
//     final isSelected = _selectedPlanIndex == index;
//     final isPopular = plan['popular'] == true;
//     final planColor = Colors.green;

//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           _selectedPlanIndex = index;
//           _selectedPlanId = plan['id'];
//         });
//       },
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         margin: const EdgeInsets.only(bottom: 8),
//         decoration: BoxDecoration(
//           gradient: isSelected
//               ? LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     Colors.green.withOpacity(0.2),
//                     Colors.green.withOpacity(0.1),
//                   ],
//                 )
//               : null,
//           color: isSelected ? Colors.grey.shade900 : Colors.grey.shade900,
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(
//             color: isSelected ? Colors.green : Colors.grey.shade700,
//             width: isSelected ? 2 : 1,
//           ),
//           boxShadow: [
//             if (isSelected)
//               BoxShadow(
//                 color: Colors.green.withOpacity(0.3),
//                 blurRadius: 10,
//                 offset: const Offset(0, 5),
//               ),
//           ],
//         ),
//         child: Stack(
//           children: [
//             if (isPopular)
//               Positioned(
//                 top: 12,
//                 right: 12,
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 8,
//                     vertical: 4,
//                   ),
//                   decoration: BoxDecoration(
//                     gradient: const LinearGradient(
//                       colors: [Colors.orange, Colors.red],
//                     ),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: const Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Icon(Icons.star, size: 12, color: Colors.white),
//                       SizedBox(width: 4),
//                       Text(
//                         'POPULAR',
//                         style: TextStyle(
//                           fontSize: 10,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         plan['name'],
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: isSelected ? Colors.green : Colors.white,
//                         ),
//                       ),
//                       if (isSelected)
//                         Icon(Icons.check_circle, color: Colors.green, size: 24),
//                     ],
//                   ),
//                   const SizedBox(height: 8),
//                   Row(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Text(
//                         plan['price'],
//                         style: TextStyle(
//                           fontSize: 28,
//                           fontWeight: FontWeight.bold,
//                           color: isSelected ? Colors.green : Colors.white,
//                         ),
//                       ),
//                       const SizedBox(width: 4),
//                       Padding(
//                         padding: const EdgeInsets.only(bottom: 6),
//                         child: Text(
//                           '/${plan['period']}',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: Colors.grey.shade400,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   if (plan['save'] > 0)
//                     Container(
//                       margin: const EdgeInsets.only(top: 8),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.green.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Text(
//                         'Save ${plan['save']}%',
//                         style: const TextStyle(
//                           fontSize: 11,
//                           color: Colors.green,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   const SizedBox(height: 12),
//                   ...(plan['features'] as List<String>).map((feature) {
//                     return Padding(
//                       padding: const EdgeInsets.only(bottom: 6),
//                       child: Row(
//                         children: [
//                           Icon(Icons.check, size: 14, color: Colors.green),
//                           const SizedBox(width: 6),
//                           Text(
//                             feature,
//                             style: TextStyle(
//                               fontSize: 11,
//                               color: Colors.grey.shade400,
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   }).toList(),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFeaturesGrid(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Premium Features',
//             style: TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//           const SizedBox(height: 12),
//           GridView.count(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             crossAxisCount: 2,
//             mainAxisSpacing: 12,
//             crossAxisSpacing: 12,
//             childAspectRatio: 1.5,
//             children: [
//               _buildFeatureItem(
//                 Icons.speed,
//                 '10x Faster',
//                 'Ultra-fast speeds',
//                 Colors.green,
//               ),
//               _buildFeatureItem(
//                 Icons.public,
//                 '50+ Locations',
//                 'Global coverage',
//                 Colors.green,
//               ),
//               _buildFeatureItem(
//                 Icons.devices,
//                 'Multi-device',
//                 'Up to 5 devices',
//                 Colors.green,
//               ),
//               _buildFeatureItem(
//                 Icons.security,
//                 'Kill Switch',
//                 'Privacy protection',
//                 Colors.green,
//               ),
//               _buildFeatureItem(
//                 Icons.support_agent,
//                 '24/7 Support',
//                 'Priority assistance',
//                 Colors.green,
//               ),
//               _buildFeatureItem(
//                 Icons.no_accounts,
//                 'No Logs',
//                 'Privacy guaranteed',
//                 Colors.green,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFeatureItem(
//     IconData icon,
//     String title,
//     String subtitle,
//     Color color,
//   ) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.grey.shade900,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.shade800),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.2),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(icon, size: 20, color: color),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontSize: 13,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.white,
//                   ),
//                 ),
//                 Text(
//                   subtitle,
//                   style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPaymentMethodSelector(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Payment Method',
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//           const SizedBox(height: 12),
//           Wrap(
//             spacing: 12,
//             children: _paymentMethods.map((method) {
//               final isSelected = _selectedPaymentMethod == method;
//               return ChoiceChip(
//                 label: Row(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Icon(
//                       _getPaymentIcon(method),
//                       size: 18,
//                       color: isSelected ? Colors.white : Colors.grey,
//                     ),
//                     const SizedBox(width: 6),
//                     Text(
//                       method,
//                       style: TextStyle(
//                         color: isSelected ? Colors.white : Colors.grey,
//                       ),
//                     ),
//                   ],
//                 ),
//                 selected: isSelected,
//                 onSelected: (selected) {
//                   if (selected) {
//                     setState(() {
//                       _selectedPaymentMethod = method;
//                     });
//                     _savePaymentMethod(method);
//                   }
//                 },
//                 selectedColor: Colors.green,
//                 backgroundColor: Colors.grey.shade800,
//               );
//             }).toList(),
//           ),
//         ],
//       ),
//     );
//   }

//   IconData _getPaymentIcon(String method) {
//     switch (method) {
//       case 'Card':
//         return Icons.credit_card;
//       case 'PayPal':
//         return Icons.payments;
//       case 'Google Pay':
//         return Icons.shopping_cart;
//       case 'Apple Pay':
//         return Icons.apple;
//       default:
//         return Icons.payment;
//     }
//   }

//   Widget _buildTermsAndConditions(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Row(
//         children: [
//           Checkbox(
//             value: _termsAccepted,
//             onChanged: (value) {
//               setState(() {
//                 _termsAccepted = value ?? false;
//               });
//             },
//             activeColor: Colors.green,
//             checkColor: Colors.white,
//           ),
//           Expanded(
//             child: GestureDetector(
//               onTap: () => _showTermsDialog(context),
//               child: RichText(
//                 text: TextSpan(
//                   style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
//                   children: [
//                     const TextSpan(text: 'I agree to the '),
//                     TextSpan(
//                       text: 'Terms of Service',
//                       style: const TextStyle(
//                         color: Colors.green,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                     const TextSpan(text: ' and '),
//                     TextSpan(
//                       text: 'Privacy Policy',
//                       style: const TextStyle(
//                         color: Colors.green,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscribeButton(BuildContext context) {
//     final selectedPlan = _plans[_selectedPlanIndex];
//     final isButtonEnabled = _termsAccepted && !_isProcessing;

//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: ElevatedButton(
//         onPressed: isButtonEnabled
//             ? () => _handlePurchase(context, selectedPlan)
//             : null,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.green,
//           foregroundColor: Colors.white,
//           minimumSize: const Size(double.infinity, 54),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           elevation: 3,
//         ),
//         child: Text(
//           'Subscribe Now - ${selectedPlan['price']}',
//           style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//       ),
//     );
//   }

//   Widget _buildFooter(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         children: [
//           Wrap(
//             alignment: WrapAlignment.center,
//             spacing: 12,
//             runSpacing: 8,
//             children: [
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.security, size: 14, color: Colors.grey.shade500),
//                   const SizedBox(width: 4),
//                   Text(
//                     'Secure Payment',
//                     style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
//                   ),
//                 ],
//               ),
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.sync, size: 14, color: Colors.grey.shade500),
//                   const SizedBox(width: 4),
//                   Text(
//                     'Auto-renewable',
//                     style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
//                   ),
//                 ],
//               ),
//               Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.cancel, size: 14, color: Colors.grey.shade500),
//                   const SizedBox(width: 4),
//                   Text(
//                     'Cancel anytime',
//                     style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 16),
//           TextButton(
//             onPressed: () => _showRestoreDialog(context),
//             child: Text(
//               'Already purchased? Restore',
//               style: TextStyle(fontSize: 12, color: Colors.green),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildProInfoRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//               color: Colors.grey,
//             ),
//           ),
//           Text(
//             value,
//             style: const TextStyle(
//               fontSize: 14,
//               color: Colors.green,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _handlePurchase(
//     BuildContext context,
//     Map<String, dynamic> plan,
//   ) async {
//     setState(() {
//       _isProcessing = true;
//     });

//     await Future.delayed(const Duration(seconds: 2));

//     final settingsProvider = context.read<SettingsProvider>();
//     await settingsProvider.setIsPro(true);

//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('purchase_plan', plan['id']);
//     await prefs.setString('purchase_date', DateTime.now().toIso8601String());
//     await prefs.setInt('purchase_days', plan['days']);

//     setState(() {
//       _isProcessing = false;
//     });

//     if (mounted) {
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         builder: (context) => AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           title: const Row(
//             children: [
//               Icon(Icons.check_circle, color: AppColors.success),
//               SizedBox(width: 10),
//               Text('Purchase Successful!'),
//             ],
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               const Text('Thank you for upgrading to premium!'),
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: AppColors.success.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Column(
//                   children: [
//                     Text(
//                       '${plan['name']} Plan',
//                       style: const TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                     Text(
//                       plan['price'],
//                       style: const TextStyle(
//                         color: AppColors.success,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 setState(() {});
//               },
//               child: const Text('OK'),
//             ),
//           ],
//         ),
//       );
//     }
//   }

//   void _showRestoreDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: const Text('Restore Purchases'),
//         content: const Text(
//           'No previous purchases found. Would you like to subscribe now?',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//             },
//             child: const Text('Subscribe'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showTermsDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Terms of Service'),
//         content: const SingleChildScrollView(
//           child: Text(
//             'By subscribing to our premium service, you agree to the following terms:\n\n'
//             '1. The subscription will automatically renew unless auto-renew is turned off at least 24 hours before the end of the current period.\n\n'
//             '2. You can manage your subscription and turn off auto-renewal in your account settings.\n\n'
//             '3. Any unused portion of a free trial period will be forfeited when you purchase a subscription.\n\n'
//             '4. Refunds are available within 30 days of purchase.\n\n'
//             '5. We reserve the right to modify or discontinue the service at any time.',
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:kingvpn/config/colors.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/settings_provider.dart';
import '../config/app_config.dart';

import '../services/storage_service.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  bool _isProcessing = false;
  String? _selectedPlanId;
  int _selectedPlanIndex = 1;
  final List<String> _paymentMethods = [
    'Credit/Debit Card',
    'PayPal',
    'Google Pay',
    'Apple Pay',
  ];
  String _selectedPaymentMethod = 'Credit/Debit Card';
  bool _termsAccepted = false;

  // Card details for manual card entry
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _cardNameController = TextEditingController();
  bool _showCardForm = false;

  final List<Map<String, dynamic>> _plans = [
    {
      'id': 'monthly',
      'name': 'Monthly',
      'price': 9.99,
      'priceDisplay': '\$9.99',
      'period': 'month',
      'days': 30,
      'save': 0,
      'color': Colors.green,
      'popular': false,
      'features': [
        'Full Access',
        '1 Device',
        'Standard Support',
        '10+ Locations',
      ],
    },
    {
      'id': 'yearly',
      'name': 'Yearly',
      'price': 59.99,
      'priceDisplay': '\$59.99',
      'period': 'year',
      'days': 365,
      'save': 50,
      'color': Colors.green,
      'popular': true,
      'features': [
        'Full Access',
        '5 Devices',
        'Priority Support',
        'Kill Switch',
        '50+ Locations',
        'Save 50%',
      ],
    },
    {
      'id': 'lifetime',
      'name': 'Lifetime',
      'price': 149.99,
      'priceDisplay': '\$149.99',
      'period': 'lifetime',
      'days': 36500,
      'save': 70,
      'color': Colors.green.shade300,
      'popular': false,
      'features': [
        'Full Access',
        'Unlimited Devices',
        'Lifetime Updates',
        '24/7 Support',
        'All Locations',
        'Best Value',
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedPreferences();
    _loadCurrentPlan();
    _loadSavedCardDetails();
  }

  Future<void> _loadSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _selectedPaymentMethod =
          prefs.getString('payment_method') ?? 'Credit/Debit Card';
    });
  }

  Future<void> _loadSavedCardDetails() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _cardNumberController.text = prefs.getString('saved_card_number') ?? '';
      _cardNameController.text = prefs.getString('saved_card_name') ?? '';
      if (_cardNumberController.text.isNotEmpty) {
        _showCardForm = true;
      }
    });
  }

  Future<void> _saveCardDetails() async {
    if (_cardNumberController.text.length >= 15 &&
        _cardNameController.text.isNotEmpty) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_card_number', _cardNumberController.text);
      await prefs.setString('saved_card_name', _cardNameController.text);
    }
  }

  Future<void> _loadCurrentPlan() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPlan = prefs.getString('purchase_plan');
    if (savedPlan != null) {
      final index = _plans.indexWhere((plan) => plan['id'] == savedPlan);
      if (index != -1) {
        setState(() {
          _selectedPlanIndex = index;
        });
      }
    }
  }

  Future<void> _savePaymentMethod(String method) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('payment_method', method);
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final isPro = settingsProvider.isPro;
    final expiryDate = settingsProvider.premiumExpiryDate;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text(
          'Premium Subscription',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (!isPro)
            TextButton(
              onPressed: () => _showRestoreDialog(context),
              child: Text('Restore', style: TextStyle(color: Colors.green)),
            ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                _buildHeader(context, isPro, expiryDate),
                if (!isPro) ...[
                  _buildLimitedOffer(),
                  _buildPricingCards(context),
                  _buildFeaturesGrid(context),
                  _buildPaymentMethodSelector(context),
                  if (_selectedPaymentMethod == 'Credit/Debit Card')
                    _buildCardForm(),
                  _buildTermsAndConditions(context),
                  _buildSubscribeButton(context),
                ] else ...[
                  _buildPremiumInfoCard(context, expiryDate),
                ],
                _buildFooter(context),
                const SizedBox(height: 30),
              ],
            ),
          ),
          if (_isProcessing) _buildProcessingOverlay(),
        ],
      ),
    );
  }

  Widget _buildProcessingOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: const Center(
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                ),
                SizedBox(height: 16),
                Text('Processing your request...'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isPro, String? expiryDate) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isPro
              ? [Colors.green.shade700, Colors.green.shade900]
              : [Colors.green.shade600, Colors.green.shade800],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Icon(
              isPro ? Icons.verified : Icons.workspace_premium,
              size: 40,
              color: isPro ? Colors.green : Colors.green.shade600,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isPro ? 'Premium Member! 🎉' : 'Upgrade to Premium',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isPro
                ? 'You have unlimited access to all premium features'
                : 'Get unlimited access to all premium features',
            style: const TextStyle(fontSize: 14, color: Colors.white70),
          ),
          const SizedBox(height: 16),
          if (!isPro)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '30-Day Money Back Guarantee',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          if (isPro && expiryDate != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Valid until: $expiryDate',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPremiumInfoCard(BuildContext context, String? expiryDate) {
    final selectedPlan = _plans[_selectedPlanIndex];
    final settingsProvider = context.read<SettingsProvider>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            color: Colors.grey.shade900,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(Icons.verified, size: 50, color: Colors.green),
                  const SizedBox(height: 16),
                  const Text(
                    'Your Premium Benefits',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildProInfoRow(
                    'Current Plan',
                    '${selectedPlan['name']} Plan',
                  ),
                  const Divider(color: Color.fromARGB(255, 97, 91, 91)),
                  _buildProInfoRow('Status', 'Active'),
                  const Divider(color: Color.fromARGB(255, 97, 91, 91)),
                  if (expiryDate != null && selectedPlan['id'] != 'lifetime')
                    _buildProInfoRow('Valid Until', expiryDate),
                  const Divider(color: Color.fromARGB(255, 97, 91, 91)),
                  _buildProInfoRow(
                    'Devices',
                    selectedPlan['id'] == 'lifetime'
                        ? 'Unlimited'
                        : 'Up to 5 Devices',
                  ),
                  const Divider(color: Color.fromARGB(255, 97, 91, 91)),
                  _buildProInfoRow('Speed', 'Up to 1 Gbps'),
                  const Divider(color: Color.fromARGB(255, 97, 91, 91)),
                  _buildProInfoRow('Support', '24/7 Priority Support'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _buildFeatureItem(
                Icons.speed,
                '10x Faster',
                'Ultra-fast speeds',
                Colors.green,
              ),
              _buildFeatureItem(
                Icons.public,
                '50+ Locations',
                'Global coverage',
                Colors.green,
              ),
              _buildFeatureItem(
                Icons.devices,
                'Multi-device',
                selectedPlan['id'] == 'lifetime'
                    ? 'Unlimited devices'
                    : 'Up to 5 devices',
                Colors.green,
              ),
              _buildFeatureItem(
                Icons.security,
                'Kill Switch',
                'Privacy protection',
                Colors.green,
              ),
              _buildFeatureItem(
                Icons.support_agent,
                '24/7 Support',
                'Priority assistance',
                Colors.green,
              ),
              _buildFeatureItem(
                Icons.no_accounts,
                'No Logs',
                'Privacy guaranteed',
                Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildManageSubscriptionButtons(
            context,
            selectedPlan,
            settingsProvider,
          ),
        ],
      ),
    );
  }

  Widget _buildManageSubscriptionButtons(
    BuildContext context,
    Map<String, dynamic> selectedPlan,
    SettingsProvider settingsProvider,
  ) {
    return Column(
      children: [
        if (selectedPlan['id'] != 'lifetime')
          OutlinedButton.icon(
            onPressed: () => _showUpgradeOptionsDialog(context),
            icon: const Icon(Icons.upgrade, color: Colors.green),
            label: const Text(
              'Upgrade Plan',
              style: TextStyle(color: Colors.green),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              side: const BorderSide(color: Colors.green),
            ),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    _showCancelSubscriptionDialog(context, settingsProvider),
                icon: const Icon(Icons.cancel, color: Colors.red),
                label: const Text(
                  'Cancel Plan',
                  style: TextStyle(color: Colors.red),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showDowngradeOptionsDialog(context),
                icon: const Icon(Icons.arrow_downward, color: Colors.orange),
                label: const Text(
                  'Downgrade',
                  style: TextStyle(color: Colors.orange),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  side: const BorderSide(color: Colors.orange),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLimitedOffer() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.timer, color: Colors.red),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Limited Time Offer',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Save 50% on yearly plan - Offer ends soon!',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'HOT',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCards(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _buildPlanCard(_plans[0], index: 0)),
              const SizedBox(width: 12),
              Expanded(child: _buildPlanCard(_plans[1], index: 1)),
            ],
          ),
          const SizedBox(height: 12),
          _buildPlanCard(_plans[2], index: 2),
        ],
      ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan, {required int index}) {
    final isSelected = _selectedPlanIndex == index;
    final isPopular = plan['popular'] == true;

    return GestureDetector(
      onTap: () => setState(() {
        _selectedPlanIndex = index;
        _selectedPlanId = plan['id'];
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.green.withOpacity(0.2),
                    Colors.green.withOpacity(0.1),
                  ],
                )
              : null,
          color: Colors.grey.shade900,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey.shade700,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [],
        ),
        child: Stack(
          children: [
            if (isPopular)
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.orange, Colors.red],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, size: 12, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'POPULAR',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        plan['name'],
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.green : Colors.white,
                        ),
                      ),
                      if (isSelected)
                        Icon(Icons.check_circle, color: Colors.green, size: 24),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        plan['priceDisplay'],
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.green : Colors.white,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          '/${plan['period']}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (plan['save'] > 0)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Save ${plan['save']}%',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  ...(plan['features'] as List<String>).map(
                    (feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Icon(Icons.check, size: 14, color: Colors.green),
                          const SizedBox(width: 6),
                          Text(
                            feature,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesGrid(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Premium Features',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _buildFeatureItem(
                Icons.speed,
                '10x Faster',
                'Ultra-fast speeds',
                Colors.green,
              ),
              _buildFeatureItem(
                Icons.public,
                '50+ Locations',
                'Global coverage',
                Colors.green,
              ),
              _buildFeatureItem(
                Icons.devices,
                'Multi-device',
                'Up to 5 devices',
                Colors.green,
              ),
              _buildFeatureItem(
                Icons.security,
                'Kill Switch',
                'Privacy protection',
                Colors.green,
              ),
              _buildFeatureItem(
                Icons.support_agent,
                '24/7 Support',
                'Priority assistance',
                Colors.green,
              ),
              _buildFeatureItem(
                Icons.no_accounts,
                'No Logs',
                'Privacy guaranteed',
                Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(
    IconData icon,
    String title,
    String subtitle,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade800),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSelector(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Method',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            children: _paymentMethods.map((method) {
              final isSelected = _selectedPaymentMethod == method;
              return ChoiceChip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getPaymentIcon(method),
                      size: 18,
                      color: isSelected ? Colors.white : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      method,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey,
                      ),
                    ),
                  ],
                ),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _selectedPaymentMethod = method;
                      _showCardForm = method == 'Credit/Debit Card';
                    });
                    _savePaymentMethod(method);
                  }
                },
                selectedColor: Colors.green,
                backgroundColor: Colors.grey.shade800,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'Credit/Debit Card':
        return Icons.credit_card;
      case 'PayPal':
        return Icons.payments;
      case 'Google Pay':
        return Icons.shopping_cart;
      case 'Apple Pay':
        return Icons.apple;
      default:
        return Icons.payment;
    }
  }

  Widget _buildCardForm() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        color: Colors.grey.shade900,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Card Details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _cardNameController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Cardholder Name',
                  labelStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.grey.shade800,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _cardNumberController,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                maxLength: 19,
                decoration: InputDecoration(
                  labelText: 'Card Number',
                  labelStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.grey.shade800,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: Icon(Icons.credit_card, color: Colors.green),
                ),
                onChanged: (value) {
                  if (value.length == 16) _saveCardDetails();
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _expiryController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'MM/YY',
                        labelStyle: TextStyle(color: Colors.grey.shade400),
                        filled: true,
                        fillColor: Colors.grey.shade800,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _cvvController,
                      style: const TextStyle(color: Colors.white),
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'CVV',
                        labelStyle: TextStyle(color: Colors.grey.shade400),
                        filled: true,
                        fillColor: Colors.grey.shade800,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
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

  Widget _buildTermsAndConditions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Checkbox(
            value: _termsAccepted,
            onChanged: (value) => setState(() {
              _termsAccepted = value ?? false;
            }),
            activeColor: Colors.green,
            checkColor: Colors.white,
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _showTermsDialog(context),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  children: [
                    const TextSpan(text: 'I agree to the '),
                    TextSpan(
                      text: 'Terms of Service',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const TextSpan(text: ' and '),
                    TextSpan(
                      text: 'Privacy Policy',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscribeButton(BuildContext context) {
    final selectedPlan = _plans[_selectedPlanIndex];
    final isButtonEnabled = _termsAccepted && !_isProcessing;
    final isValidCard =
        _selectedPaymentMethod != 'Credit/Debit Card' ||
        (_cardNumberController.text.length >= 15 &&
            _cardNameController.text.isNotEmpty);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: isButtonEnabled && isValidCard
            ? () => _handlePurchase(context, selectedPlan)
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 3,
        ),
        child: Text(
          'Subscribe Now - ${selectedPlan['priceDisplay']}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.security, size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    'Secure Payment',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sync, size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    'Auto-renewable',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.cancel, size: 14, color: Colors.grey.shade500),
                  const SizedBox(width: 4),
                  Text(
                    'Cancel anytime',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => _showRestoreDialog(context),
            child: Text(
              'Already purchased? Restore',
              style: TextStyle(fontSize: 12, color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handlePurchase(
    BuildContext context,
    Map<String, dynamic> plan,
  ) async {
    setState(() {
      _isProcessing = true;
    });

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));

    // Validate card if needed
    if (_selectedPaymentMethod == 'Credit/Debit Card') {
      if (_cardNumberController.text.length < 15 ||
          _cvvController.text.length < 3) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter valid card details'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isProcessing = false;
        });
        return;
      }
      await _saveCardDetails();
    }

    final settingsProvider = context.read<SettingsProvider>();
    await settingsProvider.setIsPro(true);

    // Calculate expiry date
    DateTime expiryDate;
    if (plan['id'] == 'lifetime') {
      expiryDate = DateTime.now().add(const Duration(days: 36500));
    } else {
      expiryDate = DateTime.now().add(Duration(days: plan['days']));
    }

    await settingsProvider.setPremiumExpiryDate(expiryDate);
    await settingsProvider.setCurrentPlan(plan['id']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('purchase_plan', plan['id']);
    await prefs.setString('purchase_date', DateTime.now().toIso8601String());
    await prefs.setInt('purchase_days', plan['days']);
    await prefs.setString('purchase_price', plan['price'].toString());

    setState(() {
      _isProcessing = false;
    });

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: AppColors.success),
              SizedBox(width: 10),
              Text('Purchase Successful!'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Thank you for upgrading to premium!'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      '${plan['name']} Plan',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      plan['priceDisplay'],
                      style: const TextStyle(
                        color: AppColors.success,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {});
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _showUpgradeOptionsDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Upgrade Your Plan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Divider(color: Colors.grey),
                ..._plans.map((plan) {
                  final isCurrentPlan =
                      plan['id'] == _plans[_selectedPlanIndex]['id'];
                  final canUpgrade =
                      !isCurrentPlan &&
                      ((plan['id'] == 'yearly' &&
                              _plans[_selectedPlanIndex]['id'] == 'monthly') ||
                          (plan['id'] == 'lifetime' &&
                              _plans[_selectedPlanIndex]['id'] != 'lifetime'));
                  return ListTile(
                    leading: Icon(
                      isCurrentPlan
                          ? Icons.check_circle
                          : (canUpgrade ? Icons.arrow_upward : Icons.lock),
                      color: isCurrentPlan
                          ? Colors.green
                          : (canUpgrade ? Colors.green : Colors.grey),
                    ),
                    title: Text(
                      plan['name'],
                      style: TextStyle(
                        color: isCurrentPlan ? Colors.green : Colors.white,
                        fontWeight: isCurrentPlan
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(
                      '${plan['priceDisplay']}/${plan['period']}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    trailing: plan['save'] > 0 && !isCurrentPlan
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Save ${plan['save']}%',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : null,
                    enabled: canUpgrade || isCurrentPlan,
                    onTap: () {
                      if (canUpgrade) {
                        Navigator.pop(context);
                        _handleUpgrade(context, plan);
                      } else if (isCurrentPlan) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('This is your current plan'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      }
                    },
                  );
                }).toList(),
                const SizedBox(height: 16),
              ],
            );
          },
        );
      },
    );
  }

  void _showDowngradeOptionsDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey.shade900,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Downgrade Plan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const Divider(color: Colors.grey),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Downgrading will take effect at the end of your current billing period.',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.arrow_downward, color: Colors.orange),
              title: const Text(
                'Monthly Plan',
                style: TextStyle(color: Colors.white),
              ),
              subtitle: const Text(
                '\$9.99/month',
                style: TextStyle(color: Colors.grey),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmDowngrade(context, 'monthly');
              },
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Future<void> _confirmDowngrade(BuildContext context, String planId) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Confirm Downgrade'),
        content: const Text(
          'Your plan will be downgraded at the end of your current billing period. Do you want to proceed?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Downgrade scheduled'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleUpgrade(
    BuildContext context,
    Map<String, dynamic> plan,
  ) async {
    setState(() {
      _isProcessing = true;
    });
    await Future.delayed(const Duration(seconds: 2));

    final settingsProvider = context.read<SettingsProvider>();
    await settingsProvider.setCurrentPlan(plan['id']);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('purchase_plan', plan['id']);

    setState(() {
      _selectedPlanIndex = _plans.indexWhere((p) => p['id'] == plan['id']);
      _isProcessing = false;
    });

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 10),
              Text('Plan Updated!'),
            ],
          ),
          content: Text(
            'Your plan has been upgraded to ${plan['name']} successfully.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  Future<void> _showCancelSubscriptionDialog(
    BuildContext context,
    SettingsProvider settingsProvider,
  ) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cancel Subscription'),
        content: const Text(
          'Are you sure you want to cancel your premium subscription?\n\nYou will lose access to premium features at the end of your billing period.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No, Keep It'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (shouldCancel == true) {
      setState(() {
        _isProcessing = true;
      });
      await Future.delayed(const Duration(seconds: 1));

      await settingsProvider.setIsPro(false);
      await settingsProvider.clearPremiumData();

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('purchase_plan');
      await prefs.remove('purchase_date');
      await prefs.remove('purchase_days');

      setState(() {
        _isProcessing = false;
      });

      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Subscription Cancelled'),
            content: const Text(
              'Your subscription has been cancelled.\n\nYou will continue to have premium access until the end of your billing period.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  void _showRestoreDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Restore Purchases'),
        content: const Text(
          'No previous purchases found. Would you like to subscribe now?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Subscribe'),
          ),
        ],
      ),
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'By subscribing to our premium service, you agree to the following terms:\n\n'
            '1. The subscription will automatically renew unless auto-renew is turned off at least 24 hours before the end of the current period.\n\n'
            '2. You can manage your subscription and turn off auto-renewal in your account settings.\n\n'
            '3. Any unused portion of a free trial period will be forfeited when you purchase a subscription.\n\n'
            '4. Refunds are available within 30 days of purchase.\n\n'
            '5. We reserve the right to modify or discontinue the service at any time.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _cardNameController.dispose();
    super.dispose();
  }
}
