import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HealthProfileScreen extends StatefulWidget {
  const HealthProfileScreen({super.key});

  @override
  State<HealthProfileScreen> createState() => _HealthProfileScreenState();
}

class _HealthProfileScreenState extends State<HealthProfileScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  String gender = 'Male';
  String dietaryPreference = 'No specific requirement';
  String foodType = 'All';
  String fitnessGoal = 'Balanced health';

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
    loadHealthProfile();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  Future<void> loadHealthProfile() async {
    final prefs = await SharedPreferences.getInstance();

    nameController.text = prefs.getString('healthProfileName') ?? '';
    emailController.text = prefs.getString('healthProfileEmail') ?? '';
    phoneController.text = prefs.getString('healthProfilePhone') ?? '';
    ageController.text = prefs.getString('healthProfileAge') ?? '';
    heightController.text = prefs.getString('healthProfileHeight') ?? '';
    weightController.text = prefs.getString('healthProfileWeight') ?? '';

    gender = prefs.getString('healthProfileGender') ?? 'Male';
    dietaryPreference =
        prefs.getString('healthProfileDietaryPreference') ??
        'No specific requirement';
    foodType = prefs.getString('healthProfileFoodType') ?? 'All';
    fitnessGoal =
        prefs.getString('healthProfileFitnessGoal') ?? 'Balanced health';

    if (mounted) setState(() {});
  }

  Future<void> saveHealthProfile() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('healthProfileName', nameController.text.trim());
    await prefs.setString('healthProfileEmail', emailController.text.trim());
    await prefs.setString('healthProfilePhone', phoneController.text.trim());
    await prefs.setString('healthProfileAge', ageController.text.trim());
    await prefs.setString('healthProfileHeight', heightController.text.trim());
    await prefs.setString('healthProfileWeight', weightController.text.trim());

    await prefs.setString('healthProfileGender', gender);
    await prefs.setString('healthProfileDietaryPreference', dietaryPreference);
    await prefs.setString('healthProfileFoodType', foodType);
    await prefs.setString('healthProfileFitnessGoal', fitnessGoal);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Health profile saved successfully')),
    );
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
    required IconData icon,
    required Color color,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: secondaryText),
      hintStyle: TextStyle(color: secondaryText.withOpacity(0.7)),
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

  Widget profileField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required Color color,
    TextInputType keyboardType = TextInputType.text,
    String? hint,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: primaryText),
      decoration: inputDecoration(
        label: label,
        icon: icon,
        color: color,
        hint: hint,
      ),
    );
  }

  Widget dropdownField({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required Color color,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: cardBg,
      style: TextStyle(color: primaryText, fontWeight: FontWeight.w700),
      decoration: inputDecoration(label: label, icon: icon, color: color),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('Health Profile'),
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
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.person_rounded, color: Colors.white, size: 48),
                SizedBox(height: 12),
                Text(
                  'Personal Health Details',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'These details will be printed in your weekly health report and used for personalised insights.',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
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
                  'User Details',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                profileField(
                  controller: nameController,
                  label: 'Full name',
                  icon: Icons.badge_rounded,
                  color: const Color(0xFF22C55E),
                  hint: 'Example: Bipin Kharel',
                ),
                const SizedBox(height: 12),
                profileField(
                  controller: emailController,
                  label: 'Email',
                  icon: Icons.email_rounded,
                  color: const Color(0xFF3B82F6),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                profileField(
                  controller: phoneController,
                  label: 'Phone number',
                  icon: Icons.phone_rounded,
                  color: const Color(0xFF8B5CF6),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: profileField(
                        controller: ageController,
                        label: 'Age',
                        icon: Icons.cake_rounded,
                        color: const Color(0xFFF97316),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: dropdownField(
                        label: 'Gender',
                        value: gender,
                        items: const [
                          'Male',
                          'Female',
                          'Other',
                          'Prefer not to say',
                        ],
                        icon: Icons.wc_rounded,
                        color: const Color(0xFF06B6D4),
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => gender = value);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: profileField(
                        controller: heightController,
                        label: 'Height (cm)',
                        icon: Icons.height_rounded,
                        color: const Color(0xFF22C55E),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: profileField(
                        controller: weightController,
                        label: 'Weight (kg)',
                        icon: Icons.monitor_weight_rounded,
                        color: const Color(0xFFF97316),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                dropdownField(
                  label: 'Dietary preference',
                  value: dietaryPreference,
                  items: const [
                    'No specific requirement',
                    'Gluten free',
                    'Dairy free',
                    'Nut allergy',
                    'Mushroom allergy',
                    'Bean allergy',
                    'Low carb',
                    'High protein',
                    'Low fat',
                  ],
                  icon: Icons.restaurant_menu_rounded,
                  color: const Color(0xFF22C55E),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => dietaryPreference = value);
                  },
                ),
                const SizedBox(height: 12),
                dropdownField(
                  label: 'Food type',
                  value: foodType,
                  items: const ['All', 'Vegetarian', 'Non-vegetarian', 'Vegan'],
                  icon: Icons.eco_rounded,
                  color: const Color(0xFF3B82F6),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => foodType = value);
                  },
                ),
                const SizedBox(height: 12),
                dropdownField(
                  label: 'Fitness goal',
                  value: fitnessGoal,
                  items: const [
                    'Balanced health',
                    'Weight loss',
                    'Muscle gain',
                    'Improve hydration',
                    'Improve sleep',
                    'Improve activity',
                    'Maintain weight',
                  ],
                  icon: Icons.flag_rounded,
                  color: const Color(0xFF8B5CF6),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => fitnessGoal = value);
                  },
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: saveHealthProfile,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Save Health Profile'),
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
        ],
      ),
    );
  }
}
