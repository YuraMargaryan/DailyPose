import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/home/pose_screen.dart';
import 'package:flutter_application_1/home/pose_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  final List<String> history;

  const HistoryScreen({super.key, required this.history});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _titleController;
  late AnimationController _itemController;
  
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _titleAnimation;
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
    
    _titleController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _itemController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Анимации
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
    
    _titleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _titleController,
      curve: Curves.bounceOut,
    ));

    // Анимации для элементов истории
    for (int i = 0; i < widget.history.length; i++) {
      _itemAnimations.add(
        Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(CurvedAnimation(
          parent: _itemController,
          curve: Interval(
            (i * 0.1).clamp(0.0, 1.0),
            ((i + 1) * 0.1).clamp(0.0, 1.0),
            curve: Curves.easeOutBack,
          ),
        )),
      );
    }
  }

  void _startAnimations() {
    try {
      _fadeController.forward();
      _slideController.forward();
      _titleController.forward();
      _itemController.forward();
    } catch (e) {
      print('Animation error: $e');
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _titleController.dispose();
    _itemController.dispose();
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
          "The history of poses",
          style: TextStyle(color: CupertinoColors.black),
        ),
      ),
      child: SafeArea(
        child: widget.history.isEmpty
            ? _buildEmptyState()
            : _buildHistoryList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Анимированная иконка
          SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _titleAnimation,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: CupertinoColors.systemGrey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: CupertinoColors.systemGrey.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    CupertinoIcons.photo,
                    size: 50,
                    color: CupertinoColors.systemGrey,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Анимированный заголовок
          FadeTransition(
            opacity: _fadeAnimation,
            child: const Text(
              "The story is empty 😢",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: CupertinoColors.black,
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Анимированный текст
          FadeTransition(
            opacity: _fadeAnimation,
            child: const Text(
              "Check out the poses of the day to complete the story",
              style: TextStyle(
                fontSize: 16,
                color: CupertinoColors.systemGrey,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList() {
    return Column(
      children: [
        // Анимированный заголовок
        Padding(
          padding: const EdgeInsets.all(20),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemOrange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: CupertinoColors.systemOrange.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemOrange,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        CupertinoIcons.clock,
                        color: CupertinoColors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "History of viewed poses",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: CupertinoColors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        
        // Анимированный список
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: widget.history.length,
            itemBuilder: (context, index) {
              return _buildAnimatedHistoryItem(
                context: context,
                poseTitle: widget.history[index],
                animation: _itemAnimations[index < _itemAnimations.length ? index : 0],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedHistoryItem({
    required BuildContext context,
    required String poseTitle,
    required Animation<double> animation,
  }) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        // Безопасные значения для анимации
        if (!mounted || animation.value.isNaN || animation.value.isInfinite) {
          return _buildHistoryItem(context, poseTitle);
        }
        
        final safeScale = animation.value.clamp(0.0, 1.0);
        final safeOpacity = animation.value.clamp(0.0, 1.0);
        final safeOffset = ((1 - animation.value) * 50).clamp(-50.0, 50.0);
        
        return Transform.scale(
          scale: safeScale,
          child: Opacity(
            opacity: safeOpacity,
            child: Transform.translate(
              offset: Offset(0, safeOffset),
              child: _buildHistoryItem(context, poseTitle),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistoryItem(BuildContext context, String poseTitle) {
    final pose = PoseData.poses.firstWhere(
      (p) => p["title"] == poseTitle,
      orElse: () => {"title": poseTitle, "image": "", "tip": ""},
    );
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: CupertinoColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Анимация нажатия
            _animatePress();
            // Открываем детальный экран позы
            _showPoseDetail(context, pose);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (pose["image"]?.isNotEmpty == true)
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: CupertinoColors.systemOrange.withOpacity(0.2),
                          blurRadius: 8,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        pose["image"]!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pose["title"]!,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: CupertinoColors.black,
                        ),
                      ),
                      if (pose["tip"]?.isNotEmpty == true) ...[
                        const SizedBox(height: 8),
                        Text(
                          pose["tip"]!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: CupertinoColors.systemGrey,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: CupertinoColors.systemOrange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          "Viewed",
                          style: TextStyle(
                            fontSize: 12,
                            color: CupertinoColors.systemOrange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  CupertinoIcons.chevron_right,
                  color: CupertinoColors.systemGrey3,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPoseDetail(BuildContext context, Map<String, String> pose) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => PoseDetailScreen(pose: pose),
      ),
    );
  }

  void _animatePress() {
    // Простая анимация нажатия
    _titleController.forward().then((_) {
      _titleController.reverse();
    });
  }
}