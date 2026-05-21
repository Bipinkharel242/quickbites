import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../user_profile_service.dart';
import 'daily_calories_screen.dart';
import 'grocery_screen.dart';
import 'add_hydration_screen.dart';
import 'planner_screen.dart';
import 'smart_progress_screen.dart';
import 'goal_settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int collectedGroceryCount = 0;
  int todayCaloriesBurned = 0;

  int calorieGoal = 2200;
  int waterGoalMl = 3000;
  int stepGoal = 8000;
  double sleepGoal = 8.0;

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  Color get pageBg =>
      isDark ? const Color(0xFF0F172A) : const Color(0xFFF4F7FB);

  Color get cardBg => isDark ? const Color(0xFF1E293B) : Colors.white;

  Color get primaryText =>
      isDark ? const Color(0xFFF8FAFC) : const Color(0xFF111827);

  Color get secondaryText =>
      isDark ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280);

  Color get borderColor =>
      isDark ? const Color(0xFF334155) : const Color(0xFFE5E7EB);

  @override
  void initState() {
    super.initState();
    loadCollectedGroceryCount();
    loadTodayCaloriesBurned();
    loadUserGoals();
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String aiGreetingMessage({
    required int totalTodayCalories,
    required int groceryLeft,
  }) {
    if (todayHydrationMl < waterGoalMl * 0.5) {
      return 'AI tip: You are behind your water goal. Add a glass of water soon.';
    }

    if (totalTodayCalories > calorieGoal) {
      return 'AI tip: You passed your calorie goal today. Keep dinner lighter.';
    }

    if (todayCaloriesBurned == 0) {
      return 'AI tip: Add today’s activity to make your progress report accurate.';
    }

    if (groceryLeft > 0) {
      return 'AI tip: Complete your grocery list to stay ready for the week.';
    }

    return 'AI tip: Your plan looks balanced today. Keep the same rhythm.';
  }

  String motivationalQuote() {
    final hour = DateTime.now().hour;

    if (hour < 11) {
      return 'Start strong with a balanced breakfast and hydration.';
    }

    if (hour < 17) {
      return 'Small healthy choices today become strong habits tomorrow.';
    }

    return 'Finish the day smart with light meals and good hydration.';
  }

  String currentWeekKey() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return '${monday.year}-${monday.month}-${monday.day}';
  }

  List<String> getGroceryItems() {
    final Set<String> uniqueItems = {};

    for (final day in weeklyPlan.values) {
      for (final meal in day.values) {
        if (meal.isNotEmpty) {
          final title = meal['title'];
          if (title != null) {
            uniqueItems.addAll(mealIngredients[title] ?? []);
          }
        }
      }
    }

    return uniqueItems.toList()..sort();
  }

  Future<void> loadCollectedGroceryCount() async {
    final prefs = await SharedPreferences.getInstance();
    final savedWeek = prefs.getString('groceryWeekKey') ?? '';
    final thisWeek = currentWeekKey();

    if (savedWeek != thisWeek) {
      await prefs.setString('groceryWeekKey', thisWeek);
      await prefs.setStringList('checkedGroceryItems', []);

      if (!mounted) return;
      setState(() {
        collectedGroceryCount = 0;
      });
      return;
    }

    final savedItems = prefs.getStringList('checkedGroceryItems') ?? [];
    final currentItems = getGroceryItems();

    if (!mounted) return;
    setState(() {
      collectedGroceryCount = savedItems
          .where((item) => currentItems.contains(item))
          .length;
    });
  }

  Future<void> loadTodayCaloriesBurned() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;
    setState(() {
      todayCaloriesBurned = prefs.getInt('todayCaloriesBurned') ?? 0;
    });
  }

  Future<void> loadUserGoals() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;
    setState(() {
      calorieGoal = prefs.getInt('goalCalories') ?? 2200;
      waterGoalMl = prefs.getInt('goalWaterMl') ?? 3000;
      stepGoal = prefs.getInt('goalSteps') ?? 8000;
      sleepGoal = prefs.getDouble('goalSleepHours') ?? 8.0;
    });
  }

  List<Map<String, dynamic>> smartNotifications({
    required int totalTodayCalories,
    required int extraCalories,
    required int groceryLeft,
  }) {
    final List<Map<String, dynamic>> alerts = [];

    final remainingWater = waterGoalMl - todayHydrationMl;
    if (remainingWater > 0) {
      alerts.add({
        'icon': Icons.water_drop_rounded,
        'color': const Color(0xFF3B82F6),
        'title': 'Hydration reminder',
        'message':
            '$remainingWater ml remaining to reach your water goal today.',
      });
    } else {
      alerts.add({
        'icon': Icons.check_circle_rounded,
        'color': const Color(0xFF22C55E),
        'title': 'Hydration completed',
        'message': 'Great job! You reached your water goal today.',
      });
    }

    if (totalTodayCalories > calorieGoal) {
      alerts.add({
        'icon': Icons.local_fire_department_rounded,
        'color': const Color(0xFFF97316),
        'title': 'Calorie goal exceeded',
        'message':
            'You are ${totalTodayCalories - calorieGoal} kcal over your daily goal.',
      });
    } else {
      alerts.add({
        'icon': Icons.restaurant_rounded,
        'color': const Color(0xFF22C55E),
        'title': 'Calories on track',
        'message': '${calorieGoal - totalTodayCalories} kcal remaining today.',
      });
    }

    if (todayCaloriesBurned == 0) {
      alerts.add({
        'icon': Icons.directions_run_rounded,
        'color': const Color(0xFF8B5CF6),
        'title': 'Activity not logged',
        'message': 'Add today’s burned calories in Smart Progress.',
      });
    } else if (todayCaloriesBurned >= 400) {
      alerts.add({
        'icon': Icons.local_fire_department_rounded,
        'color': const Color(0xFFEF4444),
        'title': 'Great activity',
        'message': 'You burned $todayCaloriesBurned kcal today. Keep going!',
      });
    }

    if (groceryLeft > 0) {
      alerts.add({
        'icon': Icons.shopping_cart_rounded,
        'color': const Color(0xFF2563EB),
        'title': 'Grocery reminder',
        'message':
            '$groceryLeft grocery items still need to be collected this week.',
      });
    }

    if (alerts.isEmpty) {
      alerts.add({
        'icon': Icons.auto_awesome_rounded,
        'color': const Color(0xFF22C55E),
        'title': 'All good',
        'message': 'Your health goals are looking good today.',
      });
    }

    return alerts;
  }

  void showSmartNotifications({
    required int totalTodayCalories,
    required int extraCalories,
    required int groceryLeft,
  }) {
    final alerts = smartNotifications(
      totalTodayCalories: totalTodayCalories,
      extraCalories: extraCalories,
      groceryLeft: groceryLeft,
    );

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(14),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: borderColor.withOpacity(0.8)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55000000),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.notifications_active_rounded,
                      color: Color(0xFF22C55E),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Smart Notifications',
                        style: TextStyle(
                          color: primaryText,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close_rounded, color: secondaryText),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...alerts.map(
                  (alert) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF111827)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: (alert['color'] as Color)
                              .withOpacity(0.14),
                          child: Icon(
                            alert['icon'] as IconData,
                            color: alert['color'] as Color,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                alert['title'].toString(),
                                style: TextStyle(
                                  color: primaryText,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                alert['message'].toString(),
                                style: TextStyle(
                                  color: secondaryText,
                                  height: 1.35,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int getTotalPlannedMeals() {
    int count = 0;

    for (final day in weeklyPlan.values) {
      for (final meal in day.values) {
        if (meal.isNotEmpty) count++;
      }
    }

    return count;
  }

  int getMealCalories(dynamic mealData) {
    if (mealData is! Map || mealData.isEmpty) return 0;

    final title = mealData['title']?.toString();
    if (title == null || title.isEmpty) return 0;

    final directCalories = int.tryParse(mealData['calories']?.toString() ?? '');
    if (directCalories != null && directCalories > 0) return directCalories;

    for (final meal in plannedMeals) {
      if (meal['title'] == title) {
        final calories = int.tryParse(meal['calories']?.toString() ?? '');
        if (calories != null && calories > 0) return calories;
      }
    }

    switch (title) {
      case 'Greek Lemon Chicken':
        return 420;
      case 'Moroccan Chicken':
        return 450;
      case 'Steamed Fish with Vegetables':
        return 350;
      case 'Chicken Thai Green Curry':
        return 480;
      case 'Roasted Salmon with Broccolini':
        return 430;
      case 'Vegetable Pasta':
        return 390;
      case 'Chicken Meatballs with Pasta':
        return 510;
      case 'Grilled Chicken with Vegetables':
        return 400;
      case 'Chickpea Curry with Rice':
        return 440;
      case 'Dal with Rice and Spinach':
        return 410;
      case 'Vegetable Soup with Bread':
        return 280;
      case 'Roast Chicken with Vegetables':
        return 470;
      case 'Veg Korma with Rice':
        return 430;
      case 'Paneer with Salad':
        return 360;
      default:
        return 400;
    }
  }

  int getWeeklyPlannedCalories() {
    int total = 0;

    for (final day in weeklyPlan.values) {
      for (final meal in day.values) {
        total += getMealCalories(meal);
      }
    }

    return total;
  }

  String todayName() {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return days[DateTime.now().weekday - 1];
  }

  int getTodayPlannedCalories() {
    final todayPlan = weeklyPlan[todayName()];
    if (todayPlan == null) return 0;

    int total = 0;
    for (final meal in todayPlan.values) {
      total += getMealCalories(meal);
    }

    return total;
  }

  double progressValue(num value, num goal) {
    if (goal <= 0) return 0;
    return (value / goal).clamp(0.0, 1.0).toDouble();
  }

  BoxDecoration cardDecoration({double radius = 24}) {
    return BoxDecoration(
      color: cardBg,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: borderColor.withOpacity(0.75)),
      boxShadow: [
        BoxShadow(
          color: isDark ? const Color(0x66000000) : const Color(0x12000000),
          blurRadius: 14,
          offset: const Offset(0, 7),
        ),
      ],
    );
  }

  Widget heroPill({
    required IconData icon,
    required String text,
    required Color color,
    VoidCallback? onTap,
  }) {
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return child;
    return GestureDetector(onTap: onTap, child: child);
  }

  Widget miniBar({
    required String label,
    required double value,
    required Color color,
    required String amount,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(color: primaryText, fontWeight: FontWeight.w800),
            ),
            const Spacer(),
            Text(
              amount,
              style: TextStyle(
                color: secondaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: isDark
                ? const Color(0xFF334155)
                : const Color(0xFFE5E7EB),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget metricCard({
    required IconData icon,
    required String value,
    required String title,
    required String subtitle,
    required List<Color> colors,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 170,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: colors.last.withOpacity(0.24),
                blurRadius: 18,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white.withOpacity(0.18),
                child: Icon(icon, color: Colors.white, size: 20),
              ),
              const Spacer(),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget premiumHeroBanner({
    required String fullName,
    required int totalTodayCalories,
    required int groceryLeft,
  }) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 250),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        image: const DecorationImage(
          image: AssetImage('assets/images/22.jpeg'),
          fit: BoxFit.cover,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.45 : 0.24),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withOpacity(0.82),
                      Colors.black.withOpacity(0.52),
                      Colors.black.withOpacity(0.20),
                    ],
                  ),
                ),
              ),
            ),

            // Soft floating particles
            ...List.generate(12, (index) {
              final left = (index * 47) % 330;
              final top = 16 + ((index * 31) % 180);
              final size = 4.0 + (index % 4) * 2;

              return Positioned(
                left: left.toDouble(),
                top: top.toDouble(),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 1200 + (index * 120)),
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(
                        math.sin((value * math.pi * 2) + index) * 6,
                        math.cos((value * math.pi * 2) + index) * 4,
                      ),
                      child: Opacity(
                        opacity: 0.22,
                        child: Container(
                          width: size,
                          height: size,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            }),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${getGreeting()},',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.84),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    fullName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Track calories, hydration, grocery progress and weekly meal planning.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.86),
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.13),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white.withOpacity(0.16)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Color(0xFF86EFAC),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            aiGreetingMessage(
                              totalTodayCalories: totalTodayCalories,
                              groceryLeft: groceryLeft,
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              height: 1.35,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    motivationalQuote(),
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.82),
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      heroPill(
                        icon: Icons.local_fire_department,
                        text: 'Daily calories',
                        color: Colors.orangeAccent,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DailyCaloriesScreen(),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                      ),
                      heroPill(
                        icon: Icons.insights_rounded,
                        text: 'Smart progress',
                        color: Colors.lightGreenAccent,
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SmartProgressScreen(),
                            ),
                          );
                          await loadTodayCaloriesBurned();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget calorieTrackerCard({
    required int todayPlannedCalories,
    required int extraCalories,
    required int totalTodayCalories,
    required int weeklyCalories,
    required int calorieGoal,
  }) {
    final displayGoal = calorieGoal <= 0 ? 1 : calorieGoal;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: cardDecoration(radius: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              SizedBox(
                height: 116,
                width: 116,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 104,
                      width: 104,
                      child: CircularProgressIndicator(
                        value: progressValue(totalTodayCalories, displayGoal),
                        strokeWidth: 11,
                        backgroundColor: isDark
                            ? const Color(0xFF334155)
                            : const Color(0xFFE5E7EB),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF22C55E),
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(
                            begin: 0,
                            end: totalTodayCalories.toDouble(),
                          ),
                          duration: const Duration(milliseconds: 900),
                          builder: (context, value, child) {
                            return Text(
                              value.toInt().toString(),
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: primaryText,
                              ),
                            );
                          },
                        ),
                        Text(
                          'kcal',
                          style: TextStyle(
                            color: secondaryText,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Today Calorie Intake',
                style: TextStyle(
                  color: primaryText,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '$totalTodayCalories / $calorieGoal kcal today • $todayPlannedCalories planned + $extraCalories extra',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: secondaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 15),
              miniBar(
                label: 'Today Planned Meals',
                value: progressValue(todayPlannedCalories, calorieGoal),
                color: const Color(0xFF22C55E),
                amount: '$todayPlannedCalories kcal',
              ),
              const SizedBox(height: 13),
              miniBar(
                label: 'Extra Foods',
                value: progressValue(extraCalories, 1000),
                color: const Color(0xFFF97316),
                amount: '$extraCalories kcal',
              ),
              const SizedBox(height: 13),
              miniBar(
                label: 'Weekly Planned Calories',
                value: progressValue(weeklyCalories, calorieGoal * 7),
                color: const Color(0xFF8B5CF6),
                amount: '$weeklyCalories kcal',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget hydrationCard() {
    final goal = waterGoalMl;
    final litres = (todayHydrationMl / 1000).toStringAsFixed(1);
    final goalLitres = (goal / 1000).toStringAsFixed(1);

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddHydrationScreen()),
        );
        await loadUserGoals();
        if (mounted) setState(() {});
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(radius: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.water_drop_rounded,
                  color: Color(0xFF3B82F6),
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Hydration Today',
                  style: TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                Text(
                  '$litres / $goalLitres L',
                  style: TextStyle(
                    color: secondaryText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LinearProgressIndicator(
                value: progressValue(todayHydrationMl, goal),
                minHeight: 12,
                backgroundColor: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFE5E7EB),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF60A5FA),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              todayHydrationMl >= goal
                  ? 'Great job! Hydration goal completed today.'
                  : '${goal - todayHydrationMl} ml remaining today. Tap to add water.',
              style: TextStyle(
                color: secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget weeklyTrendCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.show_chart_rounded,
                color: Color(0xFF8B5CF6),
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                'Weekly Health Trend',
                style: TextStyle(
                  color: primaryText,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Real weekly reports for calories, hydration and activity will appear here.',
            style: TextStyle(color: secondaryText, fontSize: 13),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final h in [12.0, 18.0, 14.0, 22.0, 20.0, 24.0, 28.0])
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(right: 5),
                    height: h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xFF8B5CF6), Color(0xFFC4B5FD)],
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget goalSettingsCard() {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const GoalSettingsScreen()),
        );
        await loadUserGoals();
        if (mounted) setState(() {});
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF020617), Color(0xFF1E293B), Color(0xFF22C55E)],
          ),
        ),
        child: const Row(
          children: [
            Icon(Icons.flag_rounded, color: Colors.white, size: 34),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Set Your Health Goals\nCalories • Water • Steps • Sleep',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  height: 1.4,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget weeklyPlanCard({required int meals, required int weeklyCalories}) {
    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PlannerScreen()),
        );
        await loadCollectedGroceryCount();
        if (mounted) setState(() {});
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF020617), Color(0xFF1E293B), Color(0xFF22C55E)],
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.13),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.calendar_month_rounded,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Weekly Plan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$meals / 21 meals planned • $weeklyCalories kcal',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progressValue(meals, 21),
                      minHeight: 7,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalMeals = getTotalPlannedMeals();
    final groceryTotal = getGroceryItems().length;
    final groceryLeft = (groceryTotal - collectedGroceryCount).clamp(0, 999);
    final weeklyCalories = getWeeklyPlannedCalories();
    final todayPlannedCalories = getTodayPlannedCalories();
    final extraCalories = todayExtraCalories;
    final totalTodayCalories = todayPlannedCalories + extraCalories;

    return FutureBuilder<Map<String, dynamic>?>(
      future: UserProfileService().getCurrentUserProfile(),
      builder: (context, snapshot) {
        final userData = snapshot.data;
        final currentUser = FirebaseAuth.instance.currentUser;

        final fullName =
            (userData?['fullName'] ??
                    currentUser?.displayName ??
                    currentUser?.email?.split('@').first ??
                    'User')
                .toString()
                .split(' ')
                .first;

        return Scaffold(
          backgroundColor: pageBg,
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await loadCollectedGroceryCount();
                await loadTodayCaloriesBurned();
                await loadUserGoals();
                if (mounted) setState(() {});
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 150),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Image.asset(
                          'assets/images/logo.png',
                          height: 70,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          showSmartNotifications(
                            totalTodayCalories: totalTodayCalories,
                            extraCalories: extraCalories,
                            groceryLeft: groceryLeft,
                          );
                        },
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: cardDecoration(radius: 18),
                              child: Icon(
                                Icons.notifications_none_rounded,
                                color: primaryText,
                              ),
                            ),
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEF4444),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  smartNotifications(
                                    totalTodayCalories: totalTodayCalories,
                                    extraCalories: extraCalories,
                                    groceryLeft: groceryLeft,
                                  ).length.toString(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  premiumHeroBanner(
                    fullName: fullName,
                    totalTodayCalories: totalTodayCalories,
                    groceryLeft: groceryLeft,
                  ),
                  calorieTrackerCard(
                    todayPlannedCalories: todayPlannedCalories,
                    extraCalories: extraCalories,
                    totalTodayCalories: totalTodayCalories,
                    weeklyCalories: weeklyCalories,
                    calorieGoal: calorieGoal,
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      metricCard(
                        icon: Icons.calendar_month_rounded,
                        title: 'Meals Planned',
                        value: '$totalMeals / 21',
                        subtitle: 'Tap to edit weekly plan',
                        colors: const [Color(0xFF22C55E), Color(0xFF16A34A)],
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PlannerScreen(),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                      ),
                      const SizedBox(width: 12),
                      metricCard(
                        icon: Icons.shopping_cart_rounded,
                        title: 'Grocery Progress',
                        value: '$collectedGroceryCount / $groceryTotal',
                        subtitle: '$groceryLeft items left',
                        colors: const [Color(0xFF3B82F6), Color(0xFF2563EB)],
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GroceryScreen(),
                            ),
                          );
                          await loadCollectedGroceryCount();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      metricCard(
                        icon: Icons.local_fire_department_rounded,
                        title: 'Extra Foods',
                        value: '$extraCalories',
                        subtitle: 'kcal added today',
                        colors: const [Color(0xFFF97316), Color(0xFFEA580C)],
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const DailyCaloriesScreen(),
                            ),
                          );
                          if (mounted) setState(() {});
                        },
                      ),
                      const SizedBox(width: 12),
                      metricCard(
                        icon: Icons.directions_run_rounded,
                        title: 'Calories Burned',
                        value: '$todayCaloriesBurned',
                        subtitle: 'kcal burned today',
                        colors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SmartProgressScreen(),
                            ),
                          );
                          await loadTodayCaloriesBurned();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  hydrationCard(),
                  const SizedBox(height: 14),
                  goalSettingsCard(),
                  const SizedBox(height: 16),
                  weeklyPlanCard(
                    meals: totalMeals,
                    weeklyCalories: weeklyCalories,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF86EFAC), Color(0xFF22C55E)],
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x16000000),
                          blurRadius: 14,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.tips_and_updates_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'AI Tip: Your goals, meal plan, water intake and activity data work together to create smarter progress insights.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
