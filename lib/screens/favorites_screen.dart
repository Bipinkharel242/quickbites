import 'package:flutter/material.dart';

import '../main.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: favoriteMeals.isEmpty ? _emptyState() : _favoritesList(),
      ),
    );
  }

  Widget _screenTitle({required String subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Favorite Meals',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: primaryText,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: TextStyle(
            color: secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _emptyState() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 140),
      children: [
        _screenTitle(
          subtitle: 'Meals you save as favourites will appear here.',
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(26),
          decoration: _cardDecoration(),
          child: Column(
            children: [
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF5A7A), Color(0xFFFF8A65)],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF5A7A).withOpacity(0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No favorite meals yet',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Open a meal and tap the heart button to save it here for quick access.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: secondaryText,
                  height: 1.45,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _favoritesList() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 140),
      children: [
        _screenTitle(
          subtitle:
              '${favoriteMeals.length} saved meal${favoriteMeals.length == 1 ? '' : 's'} ready for your planner.',
        ),
        const SizedBox(height: 18),
        _topSummaryCard(),
        const SizedBox(height: 18),
        ...favoriteMeals.map((favoriteTitle) {
          final matchedMeal = meals.firstWhere(
            (m) => m['title'] == favoriteTitle,
            orElse: () => {
              'title': favoriteTitle.toString(),
              'subtitle': 'Saved favorite meal',
              'image': '',
              'category': '',
              'time': '',
              'type': '',
              'calories': '',
            },
          );

          return _favoriteCard(matchedMeal);
        }),
      ],
    );
  }

  Widget _topSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF020617), Color(0xFF1E293B), Color(0xFFFF5A7A)],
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
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.12)),
            ),
            child: const Icon(
              Icons.favorite_rounded,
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
                  '${favoriteMeals.length} favorites',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Quickly add saved meals to your planner',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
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

  Widget _favoriteCard(Map<String, String> matchedMeal) {
    final title = matchedMeal['title'] ?? '';
    final subtitle = matchedMeal['subtitle'] ?? '';
    final image = matchedMeal['image'] ?? '';
    final calories = matchedMeal['calories'] ?? '';
    final time = matchedMeal['time'] ?? '';
    final category = matchedMeal['category'] ?? '';
    final bool isVeg = category == 'Veg';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: _cardDecoration(radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image.toString().isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              child: Image.asset(
                image,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _imagePlaceholder(),
              ),
            )
          else
            _imagePlaceholder(),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: primaryText,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.favorite_rounded,
                      color: Color(0xFFFF5A7A),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  subtitle,
                  style: TextStyle(
                    color: secondaryText,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (calories.toString().isNotEmpty)
                      _pill(
                        icon: Icons.local_fire_department_rounded,
                        text: '$calories kcal',
                        color: Colors.orange,
                      ),
                    if (time.toString().isNotEmpty)
                      _pill(
                        icon: Icons.schedule_rounded,
                        text: '$time min',
                        color: Colors.blue,
                      ),
                    if (category.toString().isNotEmpty)
                      _pill(
                        icon: isVeg
                            ? Icons.eco_rounded
                            : Icons.restaurant_rounded,
                        text: category,
                        color: isVeg ? Colors.green : Colors.deepOrange,
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          setState(() {
                            favoriteMeals.remove(title);
                          });

                          await saveFavorites();
                          await saveAllUserDataToCloud();
                        },
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Remove'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final alreadyExists = plannedMeals.any(
                            (plannedMeal) => plannedMeal['title'] == title,
                          );

                          if (!alreadyExists) {
                            plannedMeals.add({
                              'title': matchedMeal['title'] ?? '',
                              'image': matchedMeal['image'] ?? '',
                              'subtitle': matchedMeal['subtitle'] ?? '',
                              'category': matchedMeal['category'] ?? '',
                              'time': matchedMeal['time'] ?? '',
                              'type': matchedMeal['type'] ?? '',
                              'calories': matchedMeal['calories'] ?? '',
                            });

                            await saveMeals();
                            await saveAllUserDataToCloud();

                            if (!mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$title added to planner'),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$title is already in planner'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF22C55E),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 130,
      width: double.infinity,
      decoration: BoxDecoration(
        color: softBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Icon(
        Icons.restaurant_menu_rounded,
        size: 48,
        color: secondaryText,
      ),
    );
  }

  Widget _pill({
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
}
