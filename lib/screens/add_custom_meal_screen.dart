import 'package:flutter/material.dart';

import '../main.dart';

class AddCustomMealScreen extends StatefulWidget {
  const AddCustomMealScreen({super.key});

  @override
  State<AddCustomMealScreen> createState() => _AddCustomMealScreenState();
}

class _AddCustomMealScreenState extends State<AddCustomMealScreen> {
  final nameController = TextEditingController();
  final caloriesController = TextEditingController();
  final notesController = TextEditingController();

  String selectedType = 'Breakfast';
  String selectedCategory = 'Veg';

  @override
  void dispose() {
    nameController.dispose();
    caloriesController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> saveCustomMeal() async {
    final name = nameController.text.trim();
    final calories = caloriesController.text.trim();

    if (name.isEmpty || calories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter meal name and calories')),
      );
      return;
    }

    plannedMeals.add({
      'title': name,
      'subtitle': notesController.text.trim().isEmpty
          ? 'Custom meal added by user'
          : notesController.text.trim(),
      'image': '',
      'category': selectedCategory,
      'type': selectedType,
      'time': '10',
      'calories': calories,
    });

    await saveMeals();
    await saveAllUserDataToCloud();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Custom meal added successfully')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(
        title: const Text('Add Custom Meal'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0F172A),
                  Color(0xFF1E293B),
                  Color(0xFF22C55E),
                ],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22000000),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.restaurant_menu_rounded,
                  color: Colors.white,
                  size: 42,
                ),
                SizedBox(height: 14),
                Text(
                  'Create your own meal',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Add meals that are not already included in QuickBites.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          _formCard(
            child: Column(
              children: [
                _inputField(
                  controller: nameController,
                  label: 'Meal Name',
                  icon: Icons.restaurant_menu,
                ),
                const SizedBox(height: 14),
                _inputField(
                  controller: caloriesController,
                  label: 'Calories',
                  icon: Icons.local_fire_department,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: selectedType,
                  decoration: _inputDecoration(
                    label: 'Meal Type',
                    icon: Icons.schedule_rounded,
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Breakfast',
                      child: Text('Breakfast'),
                    ),
                    DropdownMenuItem(value: 'Lunch', child: Text('Lunch')),
                    DropdownMenuItem(value: 'Dinner', child: Text('Dinner')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => selectedType = value);
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: _inputDecoration(
                    label: 'Category',
                    icon: Icons.eco_rounded,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Veg', child: Text('Veg')),
                    DropdownMenuItem(value: 'Non-Veg', child: Text('Non-Veg')),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => selectedCategory = value);
                  },
                ),
                const SizedBox(height: 14),
                _inputField(
                  controller: notesController,
                  label: 'Notes / Ingredients',
                  icon: Icons.notes_rounded,
                  maxLines: 3,
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: saveCustomMeal,
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Save Meal'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                elevation: 8,
                shadowColor: const Color(0xFF22C55E).withOpacity(0.35),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _formCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: _inputDecoration(label: label, icon: icon),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFF22C55E), width: 2),
      ),
    );
  }
}
