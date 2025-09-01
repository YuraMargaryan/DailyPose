import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/home/pose_screen.dart';
import 'package:flutter_application_1/home/pose_detail_screen.dart';
import 'package:flutter_application_1/screen/history_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/screen/settings_screen.dart';

class PoseScreen extends StatefulWidget {
  const PoseScreen({super.key});

  @override
  State<PoseScreen> createState() => _PoseScreenState();
}

class _PoseScreenState extends State<PoseScreen> with TickerProviderStateMixin {
  late SharedPreferences prefs;
  List<Map<String, String>> dailyPoses = [];
  List<String> poseHistory = [];
  int currentPoseIndex = 0;
  bool canChangePose = true;
  
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _loadPoses();
  }

  void _initAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.3, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadPoses() async {
    prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);

    final savedDate = prefs.getString("lastDate");
    final savedPoses = prefs.getStringList("todayPoses") ?? [];
    final savedHistory = prefs.getStringList("poseHistory") ?? [];
    final savedPoseIndex = prefs.getInt("currentPoseIndex") ?? 0;
    final savedCanChange = prefs.getBool("canChangePose") ?? true;

    if (savedDate == today && savedPoses.isNotEmpty) {
      setState(() {
        dailyPoses = PoseData.poses.where((pose) => savedPoses.contains(pose["title"])).toList();
        poseHistory = savedHistory;
        currentPoseIndex = savedPoseIndex;
        canChangePose = savedCanChange;
      });
      _startAnimation();
      return;
    }

    _generateDailyPoses();
    prefs.setString("lastDate", today);
  }

  void _generateDailyPoses() {
    final random = Random();
    final availablePoses = List<Map<String, String>>.from(PoseData.poses);
    final newPoses = <Map<String, String>>[];
    final poseTitles = <String>[];

    // Выбираем 2 случайные позы
    for (int i = 0; i < 2 && availablePoses.isNotEmpty; i++) {
      final randomIndex = random.nextInt(availablePoses.length);
      final selectedPose = availablePoses.removeAt(randomIndex);
      newPoses.add(selectedPose);
      poseTitles.add(selectedPose["title"]!);
      
      // Добавляем в историю
      if (!poseHistory.contains(selectedPose["title"]!)) {
        poseHistory.add(selectedPose["title"]!);
      }
    }

    setState(() {
      dailyPoses = newPoses;
      currentPoseIndex = 0;
      canChangePose = true;
    });

    // Сохраняем позы и историю
    prefs.setStringList("todayPoses", poseTitles);
    prefs.setStringList("poseHistory", poseHistory);
    prefs.setInt("currentPoseIndex", 0);
    prefs.setBool("canChangePose", true);
    
    _startAnimation();
  }

  void _startAnimation() {
    _animationController.reset();
    _animationController.forward();
  }

  void _changePose() {
    if (!canChangePose) return;
    
    if (currentPoseIndex < dailyPoses.length - 1) {
      // Показываем следующую позу
      setState(() {
        currentPoseIndex++;
      });
      prefs.setInt("currentPoseIndex", currentPoseIndex);
      _startAnimation();
    } else {
      // Показали все позы дня, больше нельзя менять
      setState(() {
        canChangePose = false;
      });
      prefs.setBool("canChangePose", false);
      
      // Показываем сообщение
      showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text("Poses are over for today"),
          content: const Text("New poses will be available tomorrow!"),
          actions: [
            CupertinoDialogAction(
              child: const Text("Clear"),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    }
  }

  void _showHistory() {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => HistoryScreen(history: poseHistory),
      ),
    );
  }

  void _showSettings(BuildContext context) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => const SettingsScreen(),
      ),
    );
  }

  void _showPoseDetail(Map<String, String> pose) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => PoseDetailScreen(pose: pose),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text("DailyPose"),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => _showSettings(context),
              child: const Icon(Icons.settings, color: CupertinoColors.black),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _showHistory,
              child: const Icon(Icons.history, color: CupertinoColors.black),
            ),
          ],
        ),
      ),
      child: dailyPoses.isEmpty
          ? const Center(child: CupertinoActivityIndicator())
          : SafeArea(
              child: Column(
                children: [
                  // Индикатор прогресса
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        dailyPoses.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: currentPoseIndex == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: currentPoseIndex == index 
                                ? CupertinoColors.systemBlue 
                                : CupertinoColors.systemGrey4,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  // Основная поза с анимацией
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: GestureDetector(
                            onTap: () => _showPoseDetail(dailyPoses[currentPoseIndex]),
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  // Изображение позы
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                                      child: Image.asset(
                                        dailyPoses[currentPoseIndex]["image"]!,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                      ),
                                    ),
                                  ),
                                  
                                  // Информация о позе
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(28),
                                    decoration: const BoxDecoration(
                                      color: CupertinoColors.white,
                                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                                    ),
                                    child: Column(
                                      children: [
                                        Text(
                                          dailyPoses[currentPoseIndex]["title"]!,
                                          style: const TextStyle(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          dailyPoses[currentPoseIndex]["tip"]!,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            color: CupertinoColors.systemGrey,
                                            height: 1.5,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        const SizedBox(height: 20),
                                        const Text(
                                          "Click for details",
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: CupertinoColors.systemBlue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  // Кнопка "Мне не нравится"
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        CupertinoButton.filled(
                          onPressed: canChangePose ? _changePose : null,
                          child: Text(
                            canChangePose 
                                ? "If I don't like it, change it"
                                : "Poses are over for today",
                          ),
                        ),
                        if (!canChangePose) ...[
                          const SizedBox(height: 8),
                          const Text(
                            "New poses will be available tomorrow",
                            style: TextStyle(
                              fontSize: 14,
                              color: CupertinoColors.systemGrey,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}