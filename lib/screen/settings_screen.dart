import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_application_1/core/env/terms_of_use_screen.dart';
import 'package:flutter_application_1/core/env/privacy_policy_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _iconController;
  
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _iconAnimation;
  
  late AnimationController _itemController;
  late List<Animation<double>> _itemAnimations = [];

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startAnimations();
  }

  void _initAnimations() {
    // Основные анимации
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _iconController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _itemController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Анимации с безопасными значениями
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
      curve: Curves.easeOutCubic, // Упростил кривую
    ));
    
    _iconAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _iconController,
      curve: Curves.easeOutCubic, // Упростил кривую
    ));

    // Анимации для элементов списка с безопасными интервалами
    for (int i = 0; i < 5; i++) {
      _itemAnimations.add(
        Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(CurvedAnimation(
          parent: _itemController,
          curve: Interval(
            (i * 0.15).clamp(0.0, 1.0), // Безопасные интервалы
            ((i + 1) * 0.15).clamp(0.0, 1.0),
            curve: Curves.easeOutCubic, // Упростил кривую
          ),
        )),
      );
    }
  }

 
  void _startAnimations() {
    try {
      _fadeController.forward();
      _slideController.forward();
      _iconController.forward();
      _itemController.forward();
    } catch (e) {
      // Игнорируем ошибки анимации
      print('Animation error: $e');
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _iconController.dispose();
    _itemController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Проверяем, что виджет все еще в дереве
    if (!mounted) {
      return const CupertinoPageScaffold(
        backgroundColor: CupertinoColors.white,
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.white,
      navigationBar: const CupertinoNavigationBar(
        backgroundColor: CupertinoColors.white,
        border: null,
        middle: Text(
          "Settings",
          style: TextStyle(color: CupertinoColors.black),
        ),
        // Убираем кнопку назад, так как она вызывает ошибку
        // leading: CupertinoNavigationBarBackButton(
        //   color: CupertinoColors.white,
        // ),
      ),
      child: PopScope(
        canPop: true,
        onPopInvoked: (didPop) {
          if (didPop) {
            // Останавливаем анимации перед переходом назад
            _stopAllAnimations();
          }
        },
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // App Branding с анимациями
                const SizedBox(height: 40),
                SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(
                      width: 80,
                      height: 80,
                      child: ScaleTransition(
                        scale: _iconAnimation,
                        child: Image.asset('assets/ios/Logo.png')
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: const Text(
                    "DailyPose",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: CupertinoColors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                
                // Support & Feedback Section
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Support & Feedback",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: CupertinoColors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Rate this app
                _buildAnimatedSettingItem(
                  context: context,
                  icon: Icons.star,
                  title: "Rate this app",
                  subtitle: "Rate us on the App Store",
                  onTap: () => _rateApp(context),
                  animation: _itemAnimations[0],
                ),
                
                // Share this app
                _buildAnimatedSettingItem(
                  context: context,
                  icon: Icons.share,
                  title: "Share this app",
                  subtitle: "Share this app",
                  onTap: () => _shareApp(context),
                  animation: _itemAnimations[1],
                ),
                
                // Send feedback
                _buildAnimatedSettingItem(
                  context: context,
                  icon: Icons.email,
                  title: "Send feedback",
                  subtitle: "Send feedback",
                  onTap: () => _sendFeedback(context),
                  animation: _itemAnimations[2],
                ),
                
                const SizedBox(height: 32),
                
                // Legal Section
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Legal",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: CupertinoColors.black,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Terms of Use
                _buildAnimatedSettingItem(
                  context: context,
                  icon: Icons.description,
                  title: "Terms of Use",
                  subtitle: "Terms of Use",
                  onTap: () => _showTerms(context),
                  animation: _itemAnimations[3],
                ),
                
                // Privacy Policy
                _buildAnimatedSettingItem(
                  context: context,
                  icon: Icons.security,
                  title: "Privacy Policy",
                  subtitle: "Privacy Policy",
                  onTap: () => _showPrivacy(context),
                  animation: _itemAnimations[4],
                ),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedSettingItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Animation<double> animation,
  }) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        // Дополнительные проверки безопасности
        if (!mounted || animation.value.isNaN || animation.value.isInfinite) {
          return _buildSettingItem(
            context: context,
            icon: icon,
            title: title,
            subtitle: subtitle,
            onTap: onTap,
          );
        }
        
        // Безопасные значения для анимации
        final safeScale = animation.value.clamp(0.0, 1.0);
        final safeOpacity = animation.value.clamp(0.0, 1.0);
        final safeOffset = ((1 - animation.value) * 50).clamp(-50.0, 50.0);
        
        return Transform.scale(
          scale: safeScale,
          child: Opacity(
            opacity: safeOpacity,
            child: Transform.translate(
              offset: Offset(0, safeOffset),
              child: _buildSettingItem(
                context: context,
                icon: icon,
                title: title,
                subtitle: subtitle,
                onTap: onTap,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSettingItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey6.withOpacity(0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: CupertinoColors.systemOrange.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemOrange,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: CupertinoColors.systemOrange.withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: CupertinoColors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: CupertinoColors.black,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: CupertinoColors.systemGrey,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                CupertinoIcons.chevron_right,
                color: CupertinoColors.systemGrey,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _stopAllAnimations() {
    try {
      _fadeController.stop();
      _slideController.stop();
      _iconController.stop();
      _itemController.stop();
    } catch (e) {
      // Игнорируем ошибки остановки анимации
      print('Stop animation error: $e');
    }
  }

  void _rateApp(BuildContext context) async {
    try {
      final InAppReview inAppReview = InAppReview.instance;
      
      // Проверяем доступность in-app review
      if (await inAppReview.isAvailable()) {
        // Показываем in-app review
        await inAppReview.requestReview();
      } else {
        // Если in-app review недоступен, открываем App Store
        await inAppReview.openStoreListing();
      }
    } catch (e) {
      // Fallback: открываем App Store
      _launchURL('https://apps.apple.com/app/dailypose/id123456789');
    }
  }



  Future<void> _sendFeedback(BuildContext context) async {
  final subject = Uri.encodeComponent('DailyPose Feedback');
  final body = Uri.encodeComponent(
    'Hi DailyPose team,\n\nI would like to share my feedback:\n\n',
  );

  final mailtoUrl = Uri.parse(
    'mailto:support@dailypose.com?subject=$subject&body=$body',
  );

  if (await canLaunchUrl(mailtoUrl)) {
    await launchUrl(
      mailtoUrl,
      mode: LaunchMode.externalApplication, // открывает сразу почтовое приложение
    );
  } else {
    debugPrint('Could not launch $mailtoUrl');
  }
}

  void _showTerms(BuildContext context) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) => const TermsOfUseScreen(),
      ),
    );
  }

  void _showPrivacy(BuildContext context) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) => const PrivacyPolicyScreen(),
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $url';
      }
    } catch (e) {
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Error'),
          content: Text('Could not open: $url'),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    }
  }

  
  void _shareApp(BuildContext context) {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    
    Share.share(
      'Try this cool app! Download it from the link: [ВСТАВЬТЕ_ССЫЛКУ_НА_ПРИЛОЖЕНИЕ]',
      subject: 'I recommend this app',
      sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
    );
  }
}

