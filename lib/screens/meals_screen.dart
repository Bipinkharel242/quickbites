import 'package:flutter/material.dart';

import '../main.dart';
import 'meal_detail_screen.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  String searchQuery = '';
  String selectedFilter = 'All';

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

  List<Map<String, String>> get filteredMeals {
    return meals.where((meal) {
      final title = (meal['title'] ?? '').toLowerCase();
      final subtitle = (meal['subtitle'] ?? '').toLowerCase();
      final category = meal['category'] ?? '';
      final type = meal['type'] ?? '';
      final time = int.tryParse(meal['time'] ?? '0') ?? 0;

      final matchesSearch =
          title.contains(searchQuery.toLowerCase()) ||
          subtitle.contains(searchQuery.toLowerCase());

      final matchesFilter =
          selectedFilter == 'All' ||
          (selectedFilter == 'Veg' && category == 'Veg') ||
          (selectedFilter == 'Non-Veg' && category == 'Non-Veg') ||
          (selectedFilter == 'Quick' && time <= 20) ||
          (selectedFilter == 'Breakfast' && type == 'Breakfast') ||
          (selectedFilter == 'Lunch' && type == 'Lunch') ||
          (selectedFilter == 'Dinner' && type == 'Dinner');

      return matchesSearch && matchesFilter;
    }).toList();
  }

  Widget buildFilterChip(String label) {
    final isSelected = selectedFilter == label;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = label;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                  )
                : null,
            color: isSelected ? null : cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? Colors.transparent : borderColor,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? const Color(0x55000000)
                    : const Color(0x12000000),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : primaryText,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget buildMealCard(Map<String, String> meal) {
    final bool isVeg = meal['category'] == 'Veg';
    final calories =
        meal['calories'] ??
        mealCalories(meal['title'] ?? '').replaceAll(' kcal', '');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MealDetailScreen(
              title: meal['title'] ?? '',
              imageUrl: meal['image'] ?? '',
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: borderColor.withOpacity(0.75)),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? const Color(0x66000000)
                  : Colors.black.withOpacity(0.05),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: isVeg
                        ? const [Color(0xFF22C55E), Color(0xFF86EFAC)]
                        : const [Color(0xFFF97316), Color(0xFFFDBA74)],
                  ),
                ),
                child: Icon(
                  isVeg ? Icons.eco_rounded : Icons.restaurant_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal['title'] ?? '',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: primaryText,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      meal['subtitle'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: secondaryText,
                        height: 1.35,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _infoPill(
                          icon: Icons.local_fire_department_rounded,
                          text: '$calories kcal',
                          color: Colors.orange,
                        ),
                        _infoPill(
                          icon: Icons.schedule_rounded,
                          text: '${meal['time'] ?? '0'} min',
                          color: Colors.blue,
                        ),
                        _infoPill(
                          icon: isVeg
                              ? Icons.eco_rounded
                              : Icons.set_meal_rounded,
                          text: meal['category'] ?? '',
                          color: isVeg ? Colors.green : Colors.deepOrange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF22C55E).withOpacity(0.25),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: () async {
                    final alreadyExists = plannedMeals.any(
                      (plannedMeal) => plannedMeal['title'] == meal['title'],
                    );

                    if (!alreadyExists) {
                      setState(() {
                        plannedMeals.add({
                          'title': meal['title'] ?? '',
                          'image': meal['image'] ?? '',
                          'subtitle': meal['subtitle'] ?? '',
                          'category': meal['category'] ?? '',
                          'time': meal['time'] ?? '',
                          'type': meal['type'] ?? '',
                          'calories': meal['calories'] ?? '',
                          'ingredients': mealIngredients[meal['title']] ?? [],
                        });
                      });

                      await saveMeals();
                      await saveAllUserDataToCloud();

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${meal['title']} added to planner'),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${meal['title']} is already in planner',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.add, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoPill({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(isDark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(isDark ? 0.28 : 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String mealCalories(String title) {
    switch (title) {
      case 'Greek Lemon Chicken':
        return '420 kcal';
      case 'Moroccan Chicken':
        return '450 kcal';
      case 'Steamed Fish with Vegetables':
        return '350 kcal';
      case 'Chicken Thai Green Curry':
        return '480 kcal';
      case 'Roasted Salmon with Broccolini':
        return '430 kcal';
      case 'Vegetable Pasta':
        return '390 kcal';
      case 'Chicken Meatballs with Pasta':
        return '510 kcal';
      case 'Grilled Chicken with Vegetables':
        return '400 kcal';
      case 'Chickpea Curry with Rice':
        return '440 kcal';
      case 'Dal with Rice and Spinach':
        return '410 kcal';
      case 'Vegetable Soup with Bread':
        return '280 kcal';
      case 'Roast Chicken with Vegetables':
        return '470 kcal';
      case 'Veg Korma with Rice':
        return '430 kcal';
      case 'Paneer with Salad':
        return '360 kcal';
      default:
        return '400 kcal';
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = filteredMeals;

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Discover Meals',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: primaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Search smart, filter fast, and add meals to your plan.',
                    style: TextStyle(color: secondaryText, fontSize: 14),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: borderColor.withOpacity(0.75)),
                      boxShadow: [
                        BoxShadow(
                          color: isDark
                              ? const Color(0x55000000)
                              : const Color(0x12000000),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },
                      style: TextStyle(color: primaryText),
                      decoration: InputDecoration(
                        hintText: 'Search meals',
                        hintStyle: TextStyle(color: secondaryText),
                        prefixIcon: Icon(
                          Icons.search_rounded,
                          color: secondaryText,
                        ),
                        filled: true,
                        fillColor: Colors.transparent,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 14,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        buildFilterChip('All'),
                        buildFilterChip('Breakfast'),
                        buildFilterChip('Lunch'),
                        buildFilterChip('Dinner'),
                        buildFilterChip('Veg'),
                        buildFilterChip('Non-Veg'),
                        buildFilterChip('Quick'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: results.isEmpty
                  ? Center(
                      child: Text(
                        'No meals found',
                        style: TextStyle(
                          fontSize: 16,
                          color: secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 170),
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        final meal = results[index];
                        return buildMealCard(meal);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
