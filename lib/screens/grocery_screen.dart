import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';

class GroceryScreen extends StatefulWidget {
  const GroceryScreen({super.key});

  @override
  State<GroceryScreen> createState() => _GroceryScreenState();
}

class _GroceryScreenState extends State<GroceryScreen> {
  final Map<String, bool> checkedItems = {};
  final TextEditingController manualItemController = TextEditingController();

  List<String> manualGroceryItems = [];

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  Color get pageBg =>
      isDark ? const Color(0xFF0F172A) : const Color(0xFFF4F7FB);
  Color get cardBg => isDark ? const Color(0xFF1E293B) : Colors.white;
  Color get softBg =>
      isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC);
  Color get checkedBg =>
      isDark ? const Color(0xFF123524) : const Color(0xFFF0FDF4);
  Color get primaryText =>
      isDark ? const Color(0xFFF8FAFC) : const Color(0xFF111827);
  Color get secondaryText =>
      isDark ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280);
  Color get borderColor =>
      isDark ? const Color(0xFF334155) : const Color(0xFFE5E7EB);

  @override
  void initState() {
    super.initState();
    loadManualGroceryItems();
    loadCheckedItemsForWeek();
  }

  @override
  void dispose() {
    manualItemController.dispose();
    super.dispose();
  }

  String currentWeekKey() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return '${monday.year}-${monday.month}-${monday.day}';
  }

  String normaliseItem(String item) {
    return item.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  Future<void> loadManualGroceryItems() async {
    final prefs = await SharedPreferences.getInstance();
    final savedWeek = prefs.getString('manualGroceryWeekKey') ?? '';
    final thisWeek = currentWeekKey();

    if (savedWeek != thisWeek) {
      await prefs.setString('manualGroceryWeekKey', thisWeek);
      await prefs.setStringList('manualGroceryItems', []);
      manualGroceryItems = [];
    } else {
      manualGroceryItems = prefs.getStringList('manualGroceryItems') ?? [];
    }

    if (mounted) setState(() {});
  }

  Future<void> saveManualGroceryItems() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('manualGroceryWeekKey', currentWeekKey());
    await prefs.setStringList('manualGroceryItems', manualGroceryItems);
  }

  Future<void> addManualItem() async {
    final item = normaliseItem(manualItemController.text);
    if (item.isEmpty) return;

    final exists = groceryItems.any(
      (existing) => existing.toLowerCase() == item.toLowerCase(),
    );

    if (exists) {
      manualItemController.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This grocery item is already listed.')),
      );
      return;
    }

    setState(() {
      manualGroceryItems.add(item);
      manualItemController.clear();
      checkedItems[item] = false;
    });

    await saveManualGroceryItems();
    await saveCheckedItemsForWeek();
  }

  Future<void> deleteManualItem(String item) async {
    setState(() {
      manualGroceryItems.removeWhere(
        (manual) => manual.toLowerCase() == item.toLowerCase(),
      );
      checkedItems.remove(item);
    });

    await saveManualGroceryItems();
    await saveCheckedItemsForWeek();
  }

  Future<void> loadCheckedItemsForWeek() async {
    final prefs = await SharedPreferences.getInstance();
    final savedWeek = prefs.getString('groceryWeekKey') ?? '';
    final thisWeek = currentWeekKey();

    if (savedWeek != thisWeek) {
      await prefs.setString('groceryWeekKey', thisWeek);
      await prefs.setStringList('checkedGroceryItems', []);
      checkedItems.clear();
      if (mounted) setState(() {});
      return;
    }

    final savedItems = prefs.getStringList('checkedGroceryItems') ?? [];
    checkedItems.clear();

    for (final item in groceryItems) {
      checkedItems[item] = savedItems.contains(item);
    }

    if (mounted) setState(() {});
  }

  Future<void> saveCheckedItemsForWeek() async {
    final prefs = await SharedPreferences.getInstance();

    final checkedList = checkedItems.entries
        .where((entry) => entry.value == true)
        .map((entry) => entry.key)
        .toList();

    await prefs.setString('groceryWeekKey', currentWeekKey());
    await prefs.setStringList('checkedGroceryItems', checkedList);
  }

  Future<void> resetThisWeekGrocery() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Reset grocery checklist?'),
          content: const Text(
            'This will untick collected items and remove manual grocery items for this week.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      checkedItems.clear();
      manualGroceryItems.clear();
    });

    await saveManualGroceryItems();
    await saveCheckedItemsForWeek();
  }

  List<String> extractIngredientsFromMeal(Map<String, String> meal) {
    final title = meal['title'];
    if (title == null || title.trim().isEmpty) return [];

    final List<String> ingredients = [];

    final savedIngredients = mealIngredients[title] ?? [];
    ingredients.addAll(savedIngredients);

    final possibleKeys = [
      'ingredients',
      'ingredient',
      'items',
      'groceryItems',
      'grocery',
    ];

    for (final key in possibleKeys) {
      final raw = meal[key];
      if (raw == null || raw.trim().isEmpty) continue;

      final splitItems = raw
          .split(RegExp(r'[,;\n]'))
          .map(normaliseItem)
          .where((item) => item.isNotEmpty)
          .toList();

      ingredients.addAll(splitItems);
    }

    return ingredients;
  }

  List<String> get plannedGroceryItems {
    final Set<String> uniqueItems = {};

    for (final day in weeklyPlan.values) {
      for (final meal in day.values) {
        if (meal.isNotEmpty) {
          uniqueItems.addAll(extractIngredientsFromMeal(meal));
        }
      }
    }

    final items =
        uniqueItems
            .map(normaliseItem)
            .where((item) => item.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

    return items;
  }

  List<String> get groceryItems {
    final Set<String> allItems = {};
    allItems.addAll(plannedGroceryItems);
    allItems.addAll(manualGroceryItems.map(normaliseItem));

    final items = allItems.where((item) => item.isNotEmpty).toList()..sort();
    return items;
  }

  bool isManualItem(String item) {
    return manualGroceryItems.any(
      (manual) => manual.toLowerCase() == item.toLowerCase(),
    );
  }

  int get checkedCount {
    return groceryItems.where((item) => checkedItems[item] == true).length;
  }

  int get remainingCount {
    final left = groceryItems.length - checkedCount;
    return left < 0 ? 0 : left;
  }

  double get progress {
    if (groceryItems.isEmpty) return 0;
    return checkedCount / groceryItems.length;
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

  @override
  Widget build(BuildContext context) {
    final items = groceryItems;

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 150),
          children: [
            _screenTitle(
              subtitle:
                  'Generated from weekly planned meals. You can also add extra grocery items manually.',
            ),
            const SizedBox(height: 18),
            _buildManualAddCard(),
            const SizedBox(height: 18),
            if (items.isEmpty)
              _buildEmptyStateCard()
            else ...[
              _buildTopCard(items),
              const SizedBox(height: 18),
              _buildGroceryList(items),
            ],
          ],
        ),
      ),
    );
  }

  Widget _screenTitle({required String subtitle}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Grocery List',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(fontSize: 14, color: secondaryText),
              ),
            ],
          ),
        ),
        if (groceryItems.isNotEmpty || manualGroceryItems.isNotEmpty)
          IconButton(
            onPressed: resetThisWeekGrocery,
            tooltip: 'Reset this week',
            icon: const Icon(Icons.restart_alt_rounded),
            color: secondaryText,
          ),
      ],
    );
  }

  Widget _buildManualAddCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF22C55E).withOpacity(0.15),
                child: const Icon(
                  Icons.add_shopping_cart_rounded,
                  color: Color(0xFF22C55E),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Add Extra Grocery Item',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: manualItemController,
                  textInputAction: TextInputAction.done,
                  style: TextStyle(color: primaryText),
                  decoration: InputDecoration(
                    hintText: 'Example: Milk, rice, eggs, fruit...',
                    hintStyle: TextStyle(color: secondaryText),
                    prefixIcon: Icon(
                      Icons.shopping_basket_rounded,
                      color: secondaryText,
                    ),
                    filled: true,
                    fillColor: softBg,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: Color(0xFF22C55E),
                        width: 1.7,
                      ),
                    ),
                  ),
                  onSubmitted: (_) => addManualItem(),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: addManualItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Icon(Icons.add_rounded),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCard() {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: const Color(0xFF22C55E).withOpacity(isDark ? 0.18 : 0.12),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              size: 42,
              color: isDark ? const Color(0xFF86EFAC) : const Color(0xFF16A34A),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No grocery items yet',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add meals to your planner or manually add groceries above.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: secondaryText,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroceryList(List<String> items) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final checked = checkedItems[item] == true;
          final manual = isManualItem(item);

          return AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: EdgeInsets.only(bottom: index == items.length - 1 ? 0 : 10),
            decoration: BoxDecoration(
              color: checked ? checkedBg : softBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: checked
                    ? const Color(0xFF22C55E).withOpacity(0.65)
                    : borderColor,
              ),
            ),
            child: CheckboxListTile(
              value: checked,
              onChanged: (value) async {
                setState(() {
                  checkedItems[item] = value ?? false;
                });

                await saveCheckedItemsForWeek();
              },
              activeColor: const Color(0xFF22C55E),
              checkColor: Colors.white,
              controlAffinity: ListTileControlAffinity.leading,
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      item,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: checked
                            ? (isDark
                                  ? const Color(0xFF86EFAC)
                                  : const Color(0xFF15803D))
                            : primaryText,
                        decoration: checked
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        decorationColor: checked
                            ? (isDark
                                  ? const Color(0xFF86EFAC)
                                  : const Color(0xFF15803D))
                            : null,
                      ),
                    ),
                  ),
                  if (manual)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(
                          0xFF22C55E,
                        ).withOpacity(isDark ? 0.18 : 0.10),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Manual',
                        style: TextStyle(
                          color: Color(0xFF22C55E),
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
              subtitle: Text(
                checked ? 'Collected this week' : 'Still need to collect',
                style: TextStyle(
                  color: checked
                      ? (isDark
                            ? const Color(0xFFBBF7D0)
                            : const Color(0xFF16A34A))
                      : secondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              secondary: manual
                  ? IconButton(
                      tooltip: 'Remove manual item',
                      onPressed: () => deleteManualItem(item),
                      icon: const Icon(Icons.delete_outline_rounded),
                      color: Colors.red,
                    )
                  : checked
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF22C55E),
                    )
                  : Icon(Icons.shopping_basket_outlined, color: secondaryText),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTopCard(List<String> items) {
    return Container(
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
      child: Column(
        children: [
          Row(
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
                  Icons.shopping_cart_rounded,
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
                      '$checkedCount / ${items.length} collected',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$remainingCount items left this week',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (manualGroceryItems.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${manualGroceryItems.length} manually added item${manualGroceryItems.length == 1 ? '' : 's'}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.13),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
