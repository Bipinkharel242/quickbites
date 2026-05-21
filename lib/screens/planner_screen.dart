import 'package:flutter/material.dart';

import '../main.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final List<String> days = const [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  final List<String> mealTypes = const ['Breakfast', 'Lunch', 'Dinner'];

  int selectedDayIndex = 0;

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

  int getTotalCalories(String day) {
    int total = 0;
    for (final mealType in mealTypes) {
      final meal = weeklyPlan[day]?[mealType];
      if (meal != null && meal.isNotEmpty) {
        final cal = int.tryParse(meal['calories'] ?? '0') ?? 0;
        total += cal;
      }
    }
    return total;
  }

  int getTotalWeeklyMeals() {
    int total = 0;
    for (final day in days) {
      for (final mealType in mealTypes) {
        if ((weeklyPlan[day]?[mealType] ?? {}).isNotEmpty) total++;
      }
    }
    return total;
  }

  int getTotalWeeklyCalories() {
    int total = 0;
    for (final day in days) {
      for (final mealType in mealTypes) {
        final meal = weeklyPlan[day]?[mealType];
        if (meal != null && meal.isNotEmpty) {
          total += int.tryParse(meal['calories'] ?? '0') ?? 0;
        }
      }
    }
    return total;
  }

  double getWeeklyProgress() {
    final totalSlots = days.length * mealTypes.length;
    return getTotalWeeklyMeals() / totalSlots;
  }

  double getProgress(String day) => getDayFilledCount(day) / 3;

  int getDayFilledCount(String day) {
    int count = 0;
    for (final mealType in mealTypes) {
      if ((weeklyPlan[day]?[mealType] ?? {}).isNotEmpty) count++;
    }
    return count;
  }

  BoxDecoration _cardDecoration({double radius = 22}) {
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

  Widget _pill({required String text, required Color color, IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(isDark ? 0.28 : 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> assignMealToSlot(String day, String mealType) async {
    if (plannedMeals.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add meals first before planning your week'),
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: borderColor.withOpacity(0.75)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF475569)
                        : Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                Text(
                  'Choose $mealType for $day',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: primaryText,
                  ),
                ),
                const SizedBox(height: 14),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: plannedMeals.length,
                    itemBuilder: (context, index) {
                      final meal = plannedMeals[index];
                      final image = meal['image'] ?? '';
                      final title = meal['title'] ?? '';
                      final subtitle = meal['subtitle'] ?? '';
                      final calories = meal['calories'] ?? '';
                      final time = meal['time'] ?? '';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: softBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: borderColor),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: image.toString().isNotEmpty
                                ? Image.asset(
                                    image,
                                    width: 52,
                                    height: 52,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _imagePlaceholder(52),
                                  )
                                : _imagePlaceholder(52),
                          ),
                          title: Text(
                            title,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: primaryText,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (subtitle.toString().isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: secondaryText),
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  if (calories.toString().isNotEmpty)
                                    _pill(
                                      text: '$calories kcal',
                                      color: Colors.orange,
                                      icon: Icons.local_fire_department_rounded,
                                    ),
                                  if (time.toString().isNotEmpty)
                                    _pill(
                                      text: '$time min',
                                      color: Colors.blue,
                                      icon: Icons.schedule_rounded,
                                    ),
                                ],
                              ),
                            ],
                          ),
                          onTap: () async {
                            setState(() {
                              weeklyPlan[day]?[mealType] = {
                                'title': meal['title'] ?? '',
                                'image': meal['image'] ?? '',
                                'calories': meal['calories'] ?? '0',
                                'time': meal['time'] ?? '',
                              };
                            });

                            await saveWeeklyPlan();
                            await saveAllUserDataToCloud();

                            if (!mounted) return;
                            Navigator.pop(context);

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '$title assigned to $day $mealType',
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _imagePlaceholder(double size) {
    return Container(
      width: size,
      height: size,
      color: isDark ? const Color(0xFF334155) : const Color(0xFFE5E7EB),
      child: Icon(Icons.restaurant_menu_rounded, color: secondaryText),
    );
  }

  Future<void> removeMealFromSlot(String day, String mealType) async {
    setState(() {
      weeklyPlan[day]?[mealType] = {};
    });

    await saveWeeklyPlan();
    await saveAllUserDataToCloud();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$mealType removed from $day')));
  }

  Widget buildMealSlot(String day, String mealType) {
    final meal = weeklyPlan[day]?[mealType] ?? {};
    final hasMeal = meal.isNotEmpty;
    final image = meal['image'] ?? '';
    final title = meal['title'] ?? '';
    final calories = meal['calories'] ?? '';
    final time = meal['time'] ?? '';

    IconData slotIcon;
    Color slotColor;

    switch (mealType) {
      case 'Breakfast':
        slotIcon = Icons.wb_sunny_rounded;
        slotColor = const Color(0xFFF59E0B);
        break;
      case 'Lunch':
        slotIcon = Icons.lunch_dining_rounded;
        slotColor = const Color(0xFF22C55E);
        break;
      default:
        slotIcon = Icons.nightlight_round;
        slotColor = const Color(0xFF6366F1);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: slotColor.withOpacity(isDark ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(slotIcon, color: slotColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  mealType,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: primaryText,
                  ),
                ),
              ),
              if (hasMeal)
                GestureDetector(
                  onTap: () => removeMealFromSlot(day, mealType),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(isDark ? 0.18 : 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: Colors.red,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          hasMeal
              ? Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: softBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: borderColor),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: image.toString().isNotEmpty
                            ? Image.asset(
                                image,
                                width: 62,
                                height: 62,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _imagePlaceholder(62),
                              )
                            : _imagePlaceholder(62),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: primaryText,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                if (calories.toString().isNotEmpty)
                                  _pill(
                                    text: '$calories kcal',
                                    color: Colors.orange,
                                    icon: Icons.local_fire_department_rounded,
                                  ),
                                if (time.toString().isNotEmpty)
                                  _pill(
                                    text: '$time min',
                                    color: Colors.blue,
                                    icon: Icons.schedule_rounded,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : GestureDetector(
                  onTap: () => assignMealToSlot(day, mealType),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    decoration: BoxDecoration(
                      color: softBg,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: borderColor),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.add_circle_outline_rounded,
                          size: 28,
                          color: secondaryText,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap to assign meal',
                          style: TextStyle(
                            color: secondaryText,
                            fontWeight: FontWeight.w700,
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

  Widget buildDayChip(String day, int index) {
    final isSelected = selectedDayIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedDayIndex = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                )
              : null,
          color: isSelected ? null : cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? Colors.transparent : borderColor,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? const Color(0x55000000) : const Color(0x12000000),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          day.substring(0, 3),
          style: TextStyle(
            color: isSelected ? Colors.white : primaryText,
            fontWeight: FontWeight.w900,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedDay = days[selectedDayIndex];
    final filledCount = getDayFilledCount(selectedDay);

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 140),
          children: [
            Text(
              'Weekly Planner',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: primaryText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Plan breakfast, lunch, and dinner for the week.',
              style: TextStyle(fontSize: 14, color: secondaryText),
            ),
            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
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
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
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
                        Text(
                          selectedDay,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$filledCount of 3 meals planned',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${getTotalCalories(selectedDay)} kcal total',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: getProgress(selectedDay),
                            minHeight: 6,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: _cardDecoration(radius: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.insights_rounded,
                        color: Color(0xFF22C55E),
                        size: 24,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Weekly Summary',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: primaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _summaryBox(
                        title: 'Meals Planned',
                        value: '${getTotalWeeklyMeals()} / 21',
                      ),
                      const SizedBox(width: 12),
                      _summaryBox(
                        title: 'Weekly Calories',
                        value: '${getTotalWeeklyCalories()} kcal',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: getWeeklyProgress(),
                      minHeight: 8,
                      backgroundColor: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE5E7EB),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF22C55E),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(
                  days.length,
                  (index) => buildDayChip(days[index], index),
                ),
              ),
            ),

            const SizedBox(height: 18),

            buildMealSlot(selectedDay, 'Breakfast'),
            buildMealSlot(selectedDay, 'Lunch'),
            buildMealSlot(selectedDay, 'Dinner'),
          ],
        ),
      ),
    );
  }

  Widget _summaryBox({required String title, required String value}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: softBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor.withOpacity(0.75)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
