import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GoalSettingsScreen extends StatefulWidget {
  const GoalSettingsScreen({super.key});

  @override
  State<GoalSettingsScreen> createState() => _GoalSettingsScreenState();
}

class _GoalSettingsScreenState extends State<GoalSettingsScreen> {
  final calorieController = TextEditingController();
  final waterController = TextEditingController();
  final stepsController = TextEditingController();
  final sleepController = TextEditingController();

  int calorieGoal = 2200;
  int waterGoalMl = 3000;
  int stepGoal = 8000;
  double sleepGoal = 8.0;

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
    loadGoals();
  }

  @override
  void dispose() {
    calorieController.dispose();
    waterController.dispose();
    stepsController.dispose();
    sleepController.dispose();
    super.dispose();
  }

  Future<void> loadGoals() async {
    final prefs = await SharedPreferences.getInstance();

    calorieGoal = prefs.getInt('goalCalories') ?? 2200;
    waterGoalMl = prefs.getInt('goalWaterMl') ?? 3000;
    stepGoal = prefs.getInt('goalSteps') ?? 8000;
    sleepGoal = prefs.getDouble('goalSleepHours') ?? 8.0;

    calorieController.text = calorieGoal.toString();
    waterController.text = waterGoalMl.toString();
    stepsController.text = stepGoal.toString();
    sleepController.text = sleepGoal.toString();

    if (mounted) setState(() {});
  }

  Future<void> saveGoals() async {
    final prefs = await SharedPreferences.getInstance();

    final newCalories =
        int.tryParse(calorieController.text.trim()) ?? calorieGoal;
    final newWater = int.tryParse(waterController.text.trim()) ?? waterGoalMl;
    final newSteps = int.tryParse(stepsController.text.trim()) ?? stepGoal;
    final newSleep = double.tryParse(sleepController.text.trim()) ?? sleepGoal;

    await prefs.setInt('goalCalories', newCalories);
    await prefs.setInt('goalWaterMl', newWater);
    await prefs.setInt('goalSteps', newSteps);
    await prefs.setDouble('goalSleepHours', newSleep);

    setState(() {
      calorieGoal = newCalories;
      waterGoalMl = newWater;
      stepGoal = newSteps;
      sleepGoal = newSleep;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Goals saved successfully')));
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

  InputDecoration inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    required Color color,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: secondaryText),
      hintStyle: TextStyle(color: secondaryText.withOpacity(0.75)),
      prefixIcon: Icon(icon, color: color),
      filled: true,
      fillColor: softBg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: 2),
      ),
    );
  }

  Widget goalField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color color,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      style: TextStyle(color: primaryText),
      decoration: inputDecoration(
        label: label,
        hint: hint,
        icon: icon,
        color: color,
      ),
    );
  }

  Widget quickGoalChip({
    required String text,
    required VoidCallback onTap,
    required Color color,
  }) {
    return ActionChip(
      onPressed: onTap,
      label: Text(text),
      avatar: Icon(Icons.bolt_rounded, color: color, size: 18),
      backgroundColor: color.withOpacity(isDark ? 0.18 : 0.10),
      side: BorderSide(color: color.withOpacity(0.25)),
      labelStyle: TextStyle(
        color: isDark ? Colors.white : const Color(0xFF111827),
        fontWeight: FontWeight.w800,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final waterLitres = (waterGoalMl / 1000).toStringAsFixed(1);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('Goals & Preferences'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF020617),
                  Color(0xFF1E293B),
                  Color(0xFF22C55E),
                ],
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
                const Icon(Icons.flag_rounded, color: Colors.white, size: 46),
                const SizedBox(height: 12),
                const Text(
                  'Personal Health Goals',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Set your own calorie, water, steps and sleep goals. Smart Progress will use these targets.',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    heroBadge(
                      Icons.local_fire_department_rounded,
                      '$calorieGoal kcal',
                    ),
                    heroBadge(Icons.water_drop_rounded, '$waterLitres L'),
                    heroBadge(Icons.directions_walk_rounded, '$stepGoal steps'),
                    heroBadge(
                      Icons.bedtime_rounded,
                      '${sleepGoal.toStringAsFixed(1)}h sleep',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Targets',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                goalField(
                  controller: calorieController,
                  label: 'Daily calorie goal',
                  hint: 'Example: 2200',
                  icon: Icons.local_fire_department_rounded,
                  color: const Color(0xFFF97316),
                ),
                const SizedBox(height: 12),
                goalField(
                  controller: waterController,
                  label: 'Daily water goal in ml',
                  hint: 'Example: 3000',
                  icon: Icons.water_drop_rounded,
                  color: const Color(0xFF3B82F6),
                ),
                const SizedBox(height: 12),
                goalField(
                  controller: stepsController,
                  label: 'Daily step goal',
                  hint: 'Example: 8000',
                  icon: Icons.directions_walk_rounded,
                  color: const Color(0xFF8B5CF6),
                ),
                const SizedBox(height: 12),
                goalField(
                  controller: sleepController,
                  label: 'Sleep goal in hours',
                  hint: 'Example: 8',
                  icon: Icons.bedtime_rounded,
                  color: const Color(0xFF06B6D4),
                ),
                const SizedBox(height: 16),
                Text(
                  'Quick presets',
                  style: TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    quickGoalChip(
                      text: 'Weight loss',
                      color: const Color(0xFFF97316),
                      onTap: () {
                        calorieController.text = '1800';
                        waterController.text = '3000';
                        stepsController.text = '10000';
                        sleepController.text = '8';
                      },
                    ),
                    quickGoalChip(
                      text: 'Balanced',
                      color: const Color(0xFF22C55E),
                      onTap: () {
                        calorieController.text = '2200';
                        waterController.text = '3000';
                        stepsController.text = '8000';
                        sleepController.text = '8';
                      },
                    ),
                    quickGoalChip(
                      text: 'Active',
                      color: const Color(0xFF8B5CF6),
                      onTap: () {
                        calorieController.text = '2600';
                        waterController.text = '3500';
                        stepsController.text = '12000';
                        sleepController.text = '8';
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: saveGoals,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Save Goals'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      textStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: cardDecoration(),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFEFF6FF),
                  child: Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'These goals will be used by Smart Progress, Home dashboard, hydration tracker and future reports.',
                    style: TextStyle(
                      color: secondaryText,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget heroBadge(IconData icon, String text) {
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
}
