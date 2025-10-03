import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/cloud_functions_service.dart';
import '../services/ide_service.dart';
import '../widgets/free_credits_widget.dart';

/// Screen for purchasing IDE credits
class CreditPurchaseScreen extends ConsumerStatefulWidget {
  const CreditPurchaseScreen({super.key});

  @override
  ConsumerState<CreditPurchaseScreen> createState() => _CreditPurchaseScreenState();
}

class _CreditPurchaseScreenState extends ConsumerState<CreditPurchaseScreen> {
  int _selectedCreditPackage = 0;
  bool _isLoading = false;
  int _currentCredits = 0;

  // Credit packages with pricing
  final List<Map<String, dynamic>> _creditPackages = [
    {
      'credits': 10,
      'price': 4.99,
      'bonus': 0,
      'popular': false,
      'description': 'Perfect for trying out the IDE',
    },
    {
      'credits': 50,
      'price': 19.99,
      'bonus': 5,
      'popular': true,
      'description': 'Great for regular coding practice',
    },
    {
      'credits': 100,
      'price': 34.99,
      'bonus': 15,
      'popular': false,
      'description': 'Best value for serious learners',
    },
    {
      'credits': 250,
      'price': 79.99,
      'bonus': 50,
      'popular': false,
      'description': 'For power users and professionals',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadCurrentCredits();
  }

  void _loadCurrentCredits() async {
    final credits = await IdeService.getRemainingCredits();
    if (mounted) {
      setState(() {
        _currentCredits = credits;
      });
    }
  }

  Future<void> _purchaseCredits() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final package = _creditPackages[_selectedCreditPackage];
      final totalCredits = package['credits'] + package['bonus'];
      
      // For now, we'll simulate a successful purchase
      // In a real app, you'd integrate with Stripe, PayPal, or another payment processor
      await _simulatePayment(package['price']);
      
      // Call the cloud function to add credits
      await CloudFunctionsService.purchaseIdeCredits(
        credits: totalCredits,
        paymentMethodId: 'simulated_payment', // Replace with real payment method ID
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully purchased $totalCredits credits!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Update current credits
        _loadCurrentCredits();
        
        // Navigate back
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Purchase failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _simulatePayment(double amount) async {
    // Simulate payment processing delay
    await Future.delayed(const Duration(seconds: 2));
    
    // In a real app, this would be replaced with actual payment processing
    // For example, using Stripe:
    // final paymentIntent = await Stripe.instance.createPaymentMethod(...);
    // await Stripe.instance.confirmPayment(...);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Purchase Credits',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Credits Display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1D4ED8), Color(0xFF3B82F6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.code,
                    color: Colors.white,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Current Credits',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_currentCredits',
                    style: GoogleFonts.inter(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Free Credits Section
            const FreeCreditsWidget(),
            
            const SizedBox(height: 24),
            
            // Credit Packages
            Text(
              'Choose a Credit Package',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            
            const SizedBox(height: 16),
            
            ...List.generate(_creditPackages.length, (index) {
              final package = _creditPackages[index];
              final isSelected = _selectedCreditPackage == index;
              final totalCredits = package['credits'] + package['bonus'];
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedCreditPackage = index;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF1D4ED8).withOpacity(0.1) : const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? const Color(0xFF1D4ED8) : const Color(0xFF2A2A2A),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Selection indicator
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? const Color(0xFF1D4ED8) : Colors.white30,
                              width: 2,
                            ),
                            color: isSelected ? const Color(0xFF1D4ED8) : Colors.transparent,
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check,
                                  size: 12,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        
                        const SizedBox(width: 16),
                        
                        // Package details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${package['credits']} Credits',
                                    style: GoogleFonts.inter(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  if (package['bonus'] > 0) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.green,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '+${package['bonus']} bonus',
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                  if (package['popular']) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.orange,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Popular',
                                        style: GoogleFonts.inter(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                package['description'],
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Price
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '\$${package['price'].toStringAsFixed(2)}',
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              '${(package['price'] / totalCredits).toStringAsFixed(2)}/credit',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            
            const SizedBox(height: 32),
            
            // Purchase Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _purchaseCredits,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D4ED8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        'Purchase ${_creditPackages[_selectedCreditPackage]['credits'] + _creditPackages[_selectedCreditPackage]['bonus']} Credits',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Free Credits Info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF2A2A2A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: const Color(0xFF80D8EB),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Free Credits',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'New users receive 5 free credits to get started. You can also earn credits by completing lessons and daily challenges.',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Colors.white70,
                      height: 1.4,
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
}
