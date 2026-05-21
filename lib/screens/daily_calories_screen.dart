import 'package:flutter/material.dart';

import '../main.dart';

class DailyCaloriesScreen extends StatefulWidget {
  const DailyCaloriesScreen({super.key});

  @override
  State<DailyCaloriesScreen> createState() => _DailyCaloriesScreenState();
}

class _DailyCaloriesScreenState extends State<DailyCaloriesScreen> {
  final foodController = TextEditingController();
  final caloriesController = TextEditingController();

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
  void dispose() {
    foodController.dispose();
    caloriesController.dispose();
    super.dispose();
  }

  BoxDecoration _cardDecoration({double radius = 24}) {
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

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: secondaryText),
      hintStyle: TextStyle(color: secondaryText.withOpacity(0.75)),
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
        borderSide: const BorderSide(color: Color(0xFFF97316), width: 2),
      ),
    );
  }

  Future<void> saveFood() async {
    final foodName = foodController.text.trim();
    final calories = int.tryParse(caloriesController.text.trim());

    if (foodName.isEmpty || calories == null || calories <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter food name and valid calories')),
      );
      return;
    }

    await addExtraFoodCalories(foodName: foodName, calories: calories);

    if (!mounted) return;

    foodController.clear();
    caloriesController.clear();

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Food added to today calories')),
    );
  }

  @override
  Widget build(BuildContext context) {
    const dailyGoal = 2200;
    final total = todayExtraCalories;
    final progress = (total / dailyGoal).clamp(0.0, 1.0);
    final remaining = dailyGoal - total;
    final isOverGoal = total > dailyGoal;

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('Daily Calories'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          _heroCard(total, dailyGoal, progress, remaining, isOverGoal),
          const SizedBox(height: 22),
          _addFoodCard(),
          const SizedBox(height: 22),
          Text(
            'Today Added Foods',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 12),
          if (todayExtraFoods.isEmpty)
            _emptyFoodCard()
          else
            ...todayExtraFoods.reversed.map((food) => _foodItemCard(food)),
        ],
      ),
    );
  }

  Widget _heroCard(
    int total,
    int dailyGoal,
    double progress,
    int remaining,
    bool isOverGoal,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF020617), Color(0xFF7C2D12), Color(0xFFF97316)],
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
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: Colors.white.withOpacity(0.14)),
            ),
            child: const Icon(
              Icons.local_fire_department_rounded,
              color: Colors.white,
              size: 46,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '$total / $dailyGoal kcal',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isOverGoal
                ? '${total - dailyGoal} kcal over your daily goal'
                : '${remaining < 0 ? 0 : remaining} kcal remaining today',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 14,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.13),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.10)),
            ),
            child: Row(
              children: [
                Icon(
                  isOverGoal
                      ? Icons.warning_amber_rounded
                      : Icons.insights_rounded,
                  color: isOverGoal ? Colors.amberAccent : Colors.white,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    isOverGoal
                        ? 'You are above the goal today. Try lighter meals and more hydration.'
                        : 'Add snacks, drinks or extra foods you eat today to track realistically.',
                    style: const TextStyle(
                      color: Colors.white,
                      height: 1.35,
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

  Widget _addFoodCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFFFEDD5),
                child: Icon(Icons.fastfood_rounded, color: Color(0xFFF97316)),
              ),
              const SizedBox(width: 10),
              Text(
                'Add Extra Food',
                style: TextStyle(
                  color: primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: foodController,
            style: TextStyle(color: primaryText),
            decoration: _inputDecoration(
              label: 'Food name',
              hint: 'Burger, chips, coffee, ice cream',
              icon: Icons.fastfood_rounded,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: caloriesController,
            keyboardType: TextInputType.number,
            style: TextStyle(color: primaryText),
            decoration: _inputDecoration(
              label: 'Calories',
              hint: 'Example: 350',
              icon: Icons.local_fire_department_rounded,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: saveFood,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Food'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF97316),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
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
    );
  }

  Widget _emptyFoodCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(radius: 22),
      child: Row(
        children: [
          Icon(Icons.restaurant_menu_rounded, color: secondaryText, size: 34),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'No extra food added today.',
              style: TextStyle(
                color: secondaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _foodItemCard(Map<String, dynamic> food) {
    final calories = food['calories']?.toString() ?? '0';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(radius: 22),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFF97316).withOpacity(isDark ? 0.18 : 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.fastfood_rounded, color: Color(0xFFF97316)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              food['name'].toString(),
              style: TextStyle(fontWeight: FontWeight.w900, color: primaryText),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFF97316).withOpacity(isDark ? 0.18 : 0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFF97316).withOpacity(0.25),
              ),
            ),
            child: Text(
              '$calories kcal',
              style: const TextStyle(
                color: Color(0xFFF97316),
                fontWeight: FontWeight.w900,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
