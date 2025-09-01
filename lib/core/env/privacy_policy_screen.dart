import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startAnimations();
  }

  void _initAnimations() {
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOutCubic,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
  }

  void _startAnimations() {
    try {
      _fadeController.forward();
      _slideController.forward();
    } catch (e) {
      print('Animation error: $e');
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.white,
      navigationBar: const CupertinoNavigationBar(
        backgroundColor: CupertinoColors.white,
        border: null,
        middle: Text(
          "Privacy Policy",
          style: TextStyle(color: CupertinoColors.black),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with animation
              SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          CupertinoColors.systemGreen.withOpacity(0.1),
                          CupertinoColors.systemTeal.withOpacity(0.1),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: CupertinoColors.systemGreen.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemGreen,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            CupertinoIcons.shield,
                            color: CupertinoColors.white,
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Privacy Policy',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: CupertinoColors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Last updated: December 2024',
                          style: TextStyle(
                            fontSize: 14,
                            color: CupertinoColors.systemGrey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Privacy content with animations
              FadeTransition(
                opacity: _fadeAnimation,
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _PrivacySection(
                      title: '1. Information We Collect',
                      content: 'We collect minimal information necessary to provide our service, including: app usage data, preferences, and device information to ensure optimal performance.',
                    ),
                    
                    _PrivacySection(
                      title: '2. How We Use Information',
                      content: 'We use collected information to: improve our app functionality, provide personalized content, analyze usage patterns, and ensure app security.',
                    ),
                    
                    _PrivacySection(
                      title: '3. Information Sharing',
                      content: 'We do not sell, trade, or otherwise transfer your personal information to third parties. Your data is used solely for app improvement and service delivery.',
                    ),
                    
                    _PrivacySection(
                      title: '4. Data Security',
                      content: 'We implement appropriate security measures to protect your information, including encryption, secure servers, and regular security audits.',
                    ),
                    
                    _PrivacySection(
                      title: '5. Data Retention',
                      content: 'We retain your information only as long as necessary to provide our services. You can request data deletion at any time.',
                    ),
                    
                    _PrivacySection(
                      title: '6. Your Rights',
                      content: 'You have the right to: access your data, request corrections, delete your data, and opt-out of data collection.',
                    ),
                    
                    _PrivacySection(
                      title: '7. Cookies and Tracking',
                      content: 'We use minimal cookies for essential app functionality. We do not use tracking cookies or third-party analytics.',
                    ),
                    
                    _PrivacySection(
                      title: '8. Children\'s Privacy',
                      content: 'Our app is not intended for children under 13. We do not knowingly collect personal information from children under 13.',
                    ),
                    
                    _PrivacySection(
                      title: '9. International Transfers',
                      content: 'Your information is processed and stored in secure locations. We ensure compliance with applicable data protection laws.',
                    ),
                    
                    _PrivacySection(
                      title: '10. Changes to Policy',
                      content: 'We may update this Privacy Policy periodically. We will notify you of any significant changes via the app.',
                    ),
                    
                    _PrivacySection(
                      title: '11. Contact Us',
                      content: 'If you have questions about this Privacy Policy or data practices, contact us at:\n\nEmail: privacy@dailypose.com\nData Protection Officer: dpo@dailypose.com',
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrivacySection extends StatelessWidget {
  final String title;
  final String content;

  const _PrivacySection({
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CupertinoColors.systemGrey6.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: CupertinoColors.systemGrey5.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.black,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontSize: 16,
              color: CupertinoColors.systemGrey,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
