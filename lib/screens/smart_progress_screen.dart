import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'health_report_screen.dart';

import '../main.dart';

class SmartProgressScreen extends StatefulWidget {
  const SmartProgressScreen({super.key});

  @override
  State<SmartProgressScreen> createState() => _SmartProgressScreenState();
}

class _SmartProgressScreenState extends State<SmartProgressScreen> {
  int selectedTab = 0;

  final TextEditingController stepsController = TextEditingController();
  final TextEditingController burnedController = TextEditingController();
  final TextEditingController sleepController = TextEditingController();

  int manualSteps = 0;
  int manualBurned = 0;
  double sleepHours = 0;

  int calorieGoal = 2200;
  int waterGoalMl = 3000;
  int stepGoal = 8000;
  double sleepGoal = 8.0;

  Map<String, dynamic> progressHistory = {};

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  Color get pageBg =>
      isDark ? const Color(0xFF0F172A) : const Color(0xFFF4F7FB);
  Color get cardBg => isDark ? const Color(0xFF1E293B) : Colors.white;
  Color get softBg =>
      isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC);
  Color get primaryText =>
      isDark ? const Color(0xFFF8FAFC) : const Color(0xFF111827);
  Color get secondaryText =>
      isDark ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280);
  Color get borderColor =>
      isDark ? const Color(0xFF334155) : const Color(0xFFE5E7EB);

  @override
  void initState() {
    super.initState();
    loadSmartProgress();
  }

  @override
  void dispose() {
    stepsController.dispose();
    burnedController.dispose();
    sleepController.dispose();
    super.dispose();
  }

  String todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  String dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  Future<void> loadSmartProgress() async {
    final prefs = await SharedPreferences.getInstance();

    calorieGoal = prefs.getInt('goalCalories') ?? 2200;
    waterGoalMl = prefs.getInt('goalWaterMl') ?? 3000;
    stepGoal = prefs.getInt('goalSteps') ?? 8000;
    sleepGoal = prefs.getDouble('goalSleepHours') ?? 8.0;

    final raw = prefs.getString('smartProgressHistory');

    if (raw != null && raw.isNotEmpty) {
      progressHistory = Map<String, dynamic>.from(jsonDecode(raw));
    }

    final todayData = Map<String, dynamic>.from(
      progressHistory[todayKey()] ?? {},
    );

    manualSteps = int.tryParse(todayData['steps']?.toString() ?? '') ?? 0;
    manualBurned =
        int.tryParse(todayData['caloriesBurned']?.toString() ?? '') ?? 0;
    sleepHours =
        double.tryParse(todayData['sleepHours']?.toString() ?? '') ?? 0;

    stepsController.text = manualSteps == 0 ? '' : manualSteps.toString();
    burnedController.text = manualBurned == 0 ? '' : manualBurned.toString();
    sleepController.text = sleepHours == 0 ? '' : sleepHours.toString();

    if (mounted) setState(() {});
  }

  Future<void> saveSmartProgress() async {
    final prefs = await SharedPreferences.getInstance();

    progressHistory[todayKey()] = {
      'steps': manualSteps,
      'caloriesBurned': manualBurned,
      'sleepHours': sleepHours,
      'caloriesIn': todayCaloriesIn,
      'hydrationMl': todayHydrationMl,
      'savedAt': DateTime.now().toIso8601String(),
    };

    await prefs.setString('smartProgressHistory', jsonEncode(progressHistory));
    await prefs.setInt('todayCaloriesBurned', manualBurned);
  }

  Future<void> saveManualProgress() async {
    setState(() {
      manualSteps = int.tryParse(stepsController.text.trim()) ?? manualSteps;
      manualBurned = int.tryParse(burnedController.text.trim()) ?? manualBurned;
      sleepHours = double.tryParse(sleepController.text.trim()) ?? sleepHours;
    });

    await saveSmartProgress();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Smart progress saved for today')),
    );
  }

  int get todayCaloriesIn => todayExtraCalories + getTodayPlannedCalories();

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
      if (meal is Map && meal.isNotEmpty) {
        total += getMealCalories(meal);
      }
    }
    return total;
  }

  int getMealCalories(dynamic mealData) {
    if (mealData is! Map || mealData.isEmpty) return 0;

    final title = mealData['title']?.toString();
    if (title == null || title.isEmpty) return 0;

    final directCalories = int.tryParse(mealData['calories']?.toString() ?? '');
    if (directCalories != null && directCalories > 0) return directCalories;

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

  double progress(num value, num goal) {
    if (goal <= 0) return 0;
    return (value / goal).clamp(0.0, 1.0).toDouble();
  }

  int historyInt(String key, String field) {
    final item = progressHistory[key];
    if (item is! Map) return 0;
    return int.tryParse(item[field]?.toString() ?? '') ?? 0;
  }

  double historyDouble(String key, String field) {
    final item = progressHistory[key];
    if (item is! Map) return 0;
    return double.tryParse(item[field]?.toString() ?? '') ?? 0;
  }

  List<double> weeklyValues(String field, num goal) {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));

    return List.generate(7, (index) {
      final key = dateKey(monday.add(Duration(days: index)));
      final value = field == 'sleepHours'
          ? historyDouble(key, field)
          : historyInt(key, field);
      return progress(value, goal);
    });
  }

  List<double> monthlyValues(String field, num goal) {
    final now = DateTime.now();

    return List.generate(4, (weekIndex) {
      double total = 0;

      for (int day = 0; day < 7; day++) {
        final date = now.subtract(
          Duration(days: ((3 - weekIndex) * 7) + (6 - day)),
        );
        final key = dateKey(date);
        final value = field == 'sleepHours'
            ? historyDouble(key, field)
            : historyInt(key, field);
        total += value;
      }

      return progress(total, goal * 7);
    });
  }

  int weeklyTotal(String field) {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));

    int total = 0;
    for (int i = 0; i < 7; i++) {
      total += historyInt(dateKey(monday.add(Duration(days: i))), field);
    }
    return total;
  }

  double weeklyAverageSleep() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));

    double total = 0;
    int daysWithData = 0;

    for (int i = 0; i < 7; i++) {
      final sleep = historyDouble(
        dateKey(monday.add(Duration(days: i))),
        'sleepHours',
      );
      if (sleep > 0) {
        total += sleep;
        daysWithData++;
      }
    }

    if (daysWithData == 0) return 0;
    return total / daysWithData;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('Smart Progress'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Health Report',
            icon: const Icon(Icons.analytics_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HealthReportScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
        children: [
          _heroCard(),
          const SizedBox(height: 16),
          _tabs(),
          const SizedBox(height: 16),
          if (selectedTab == 0) _dailyView(),
          if (selectedTab == 1) _weeklyView(),
          if (selectedTab == 2) _monthlyView(),

          const SizedBox(height: 18),
          _aiInsightsCard(),
        ],
      ),
    );
  }

  Widget _heroCard() {
    final netCalories = todayCaloriesIn - manualBurned;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF020617), Color(0xFF1E293B), Color(0xFF8B5CF6)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 22,
            offset: Offset(0, 11),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.insights_rounded, color: Colors.white, size: 46),
          const SizedBox(height: 12),
          const Text(
            'Health Progress Dashboard',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Net calories today: $netCalories kcal',
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _heroBadge(
                Icons.local_fire_department_rounded,
                '$todayCaloriesIn kcal in',
              ),
              _heroBadge(
                Icons.directions_run_rounded,
                '$manualBurned kcal burned',
              ),
              _heroBadge(
                Icons.water_drop_rounded,
                '${todayHydrationMl}ml water',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    final tabs = ['Daily', 'Weekly', 'Monthly'];

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = selectedTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedTab = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  tabs[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.white : secondaryText,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _dailyView() {
    return Column(
      children: [
        Row(
          children: [
            _smallStatCard(
              icon: Icons.local_fire_department_rounded,
              title: 'Calories In',
              value: '$todayCaloriesIn',
              subtitle: 'kcal today',
              color: const Color(0xFFF97316),
            ),
            const SizedBox(width: 12),
            _smallStatCard(
              icon: Icons.directions_run_rounded,
              title: 'Calories Burned',
              value: '$manualBurned',
              subtitle: 'saved today',
              color: const Color(0xFF8B5CF6),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _smallStatCard(
              icon: Icons.water_drop_rounded,
              title: 'Hydration',
              value: '${(todayHydrationMl / 1000).toStringAsFixed(1)}L',
              subtitle: 'goal ${(waterGoalMl / 1000).toStringAsFixed(1)}L',
              color: const Color(0xFF3B82F6),
            ),
            const SizedBox(width: 12),
            _smallStatCard(
              icon: Icons.bedtime_rounded,
              title: 'Sleep',
              value: '${sleepHours.toStringAsFixed(1)}h',
              subtitle: 'goal ${sleepGoal.toStringAsFixed(1)}h',
              color: const Color(0xFF06B6D4),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _manualInputCard(),
        const SizedBox(height: 16),
        _chartCard(
          title: 'Daily Health Graph',
          values: [
            progress(todayCaloriesIn, calorieGoal),
            progress(manualBurned, 700),
            progress(todayHydrationMl, waterGoalMl),
            progress(sleepHours, sleepGoal),
            progress(manualSteps, stepGoal),
          ],
          labels: const ['Food', 'Burn', 'Water', 'Sleep', 'Steps'],
        ),
      ],
    );
  }

  Widget _weeklyView() {
    return Column(
      children: [
        _summaryCard(
          title: 'Weekly Summary',
          text:
              'Calories burned: ${weeklyTotal('caloriesBurned')} kcal\nSteps: ${weeklyTotal('steps')}\nAverage sleep: ${weeklyAverageSleep().toStringAsFixed(1)} hours',
          icon: Icons.calendar_month_rounded,
          color: const Color(0xFF22C55E),
        ),
        const SizedBox(height: 16),
        _chartCard(
          title: 'Weekly Calories Burned',
          values: weeklyValues('caloriesBurned', 700),
          labels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        ),
        const SizedBox(height: 16),
        _chartCard(
          title: 'Weekly Steps',
          values: weeklyValues('steps', stepGoal),
          labels: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        ),
      ],
    );
  }

  Widget _monthlyView() {
    return Column(
      children: [
        _summaryCard(
          title: 'Monthly Report',
          text:
              'This report uses saved daily smart-progress data. Add daily steps, burned calories and sleep to make the monthly chart more accurate.',
          icon: Icons.analytics_rounded,
          color: const Color(0xFF8B5CF6),
        ),
        const SizedBox(height: 16),
        _chartCard(
          title: 'Monthly Calories Burned',
          values: monthlyValues('caloriesBurned', 700),
          labels: const ['W1', 'W2', 'W3', 'W4'],
        ),
        const SizedBox(height: 16),
        _chartCard(
          title: 'Monthly Steps',
          values: monthlyValues('steps', stepGoal),
          labels: const ['W1', 'W2', 'W3', 'W4'],
        ),
      ],
    );
  }

  Widget _smallStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 170,
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(isDark ? 0.18 : 0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: 18),
            Text(
              value,
              style: TextStyle(
                color: primaryText,
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              style: TextStyle(color: primaryText, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: TextStyle(
                color: secondaryText,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _manualInputCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Manual Health Input',
            style: TextStyle(
              color: primaryText,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          _field(
            controller: stepsController,
            label: 'Walking steps',
            icon: Icons.directions_walk_rounded,
          ),
          const SizedBox(height: 10),
          _field(
            controller: burnedController,
            label: 'Calories burned',
            icon: Icons.local_fire_department_rounded,
          ),
          const SizedBox(height: 10),
          _field(
            controller: sleepController,
            label: 'Sleep hours',
            icon: Icons.bedtime_rounded,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: saveManualProgress,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Update Progress'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: TextStyle(color: primaryText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: secondaryText),
        prefixIcon: Icon(icon, color: secondaryText),
        filled: true,
        fillColor: softBg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF22C55E), width: 2),
        ),
      ),
    );
  }

  Widget _summaryCard({
    required String title,
    required String text,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: color.withOpacity(isDark ? 0.18 : 0.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  text,
                  style: TextStyle(
                    color: secondaryText,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _aiInsightsCard() {
    final hydrationGoalReached = todayHydrationMl >= waterGoalMl;
    final lowSleep = sleepHours > 0 && sleepHours < sleepGoal;
    final activeCalories = manualBurned >= 400;
    final goodSteps = manualSteps >= stepGoal;

    List<Map<String, dynamic>> insights = [];

    if (!hydrationGoalReached) {
      insights.add({
        'icon': Icons.water_drop_rounded,
        'color': Colors.blue,
        'text': '⚠️ Hydration is below your daily goal (${waterGoalMl}ml).',
      });
    } else {
      insights.add({
        'icon': Icons.water_drop_rounded,
        'color': Colors.green,
        'text': '✅ Excellent! You reached your water goal (${waterGoalMl}ml).',
      });
    }

    if (lowSleep) {
      insights.add({
        'icon': Icons.bedtime_rounded,
        'color': Colors.orange,
        'text':
            '😴 Sleep is below your goal (${sleepGoal.toStringAsFixed(1)}h).',
      });
    }

    if (activeCalories) {
      insights.add({
        'icon': Icons.local_fire_department_rounded,
        'color': Colors.deepOrange,
        'text': '🔥 Calories burned improved today.',
      });
    }

    if (!goodSteps) {
      insights.add({
        'icon': Icons.directions_walk_rounded,
        'color': Colors.purple,
        'text':
            '🚶 Walking activity is lower than your goal ($stepGoal steps).',
      });
    } else {
      insights.add({
        'icon': Icons.directions_walk_rounded,
        'color': Colors.green,
        'text': '🏃 Great job! You reached your step goal ($stepGoal steps).',
      });
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_rounded, color: Color(0xFF22C55E)),
              const SizedBox(width: 10),
              Text(
                'AI Health Insights',
                style: TextStyle(
                  color: primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          ...insights.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: softBg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: (item['color'] as Color).withOpacity(0.12),
                    child: Icon(item['icon'], color: item['color']),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      item['text'],
                      style: TextStyle(
                        color: primaryText,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartCard({
    required String title,
    required List<double> values,
    required List<String> labels,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: primaryText,
              fontSize: 19,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Progress is based on your personal goals from Goal Settings.',
            style: TextStyle(
              color: secondaryText,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 1,
                minX: 0,
                maxX: (values.length - 1).toDouble(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 0.25,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: borderColor.withOpacity(0.6),
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 38,
                      interval: 0.25,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${(value * 100).toInt()}%',
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= labels.length) {
                          return const SizedBox.shrink();
                        }

                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            labels[index],
                            style: TextStyle(
                              color: secondaryText,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      values.length,
                      (index) => FlSpot(
                        index.toDouble(),
                        values[index].clamp(0.0, 1.0).toDouble(),
                      ),
                    ),
                    isCurved: true,
                    barWidth: 4,
                    color: const Color(0xFF22C55E),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF22C55E).withOpacity(0.35),
                          const Color(0xFF22C55E).withOpacity(0.02),
                        ],
                      ),
                    ),
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 5,
                          color: const Color(0xFF22C55E),
                          strokeWidth: 3,
                          strokeColor: cardBg,
                        );
                      },
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(enabled: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
