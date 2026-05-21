import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  String selectedDiet = 'All';
  bool isSaving = false;

  final List<String> allergyOptions = const [
    'Gluten Free',
    'Dairy Free',
    'Mushroom Allergy',
    'Beans Allergy',
    'Nuts Allergy',
    'Egg Allergy',
    'Seafood Allergy',
    'Soy Allergy',
  ];

  final Set<String> selectedAllergies = {};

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
    final currentUser = FirebaseAuth.instance.currentUser;
    final fullName =
        widget.userData['fullName'] ?? currentUser?.displayName ?? '';
    final parts = fullName.toString().trim().split(' ');

    firstNameController.text =
        widget.userData['firstName'] ?? (parts.isNotEmpty ? parts.first : '');
    lastNameController.text =
        widget.userData['lastName'] ??
        (parts.length > 1 ? parts.sublist(1).join(' ') : '');
    emailController.text = widget.userData['email'] ?? currentUser?.email ?? '';
    phoneController.text = widget.userData['phone'] ?? '';
    heightController.text = widget.userData['height']?.toString() ?? '';
    weightController.text = widget.userData['weight']?.toString() ?? '';
    selectedDiet = widget.userData['mealPreference'] ?? 'All';
    selectedAllergies.addAll(
      List<String>.from(widget.userData['allergies'] ?? []),
    );
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  Future<void> saveProfile() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;

    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final email = emailController.text.trim();

    if (firstName.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('First name and email are required')),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final fullName = '$firstName $lastName'.trim();
      await currentUser.updateDisplayName(fullName);

      if (email != currentUser.email) {
        await currentUser.verifyBeforeUpdateEmail(email);
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .set({
            'firstName': firstName,
            'lastName': lastName,
            'fullName': fullName,
            'email': email,
            'phone': phoneController.text.trim(),
            'height': heightController.text.trim(),
            'weight': weightController.text.trim(),
            'mealPreference': selectedDiet,
            'allergies': selectedAllergies.toList(),
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            email != currentUser.email
                ? 'Profile saved. Please check your email to confirm the new address.'
                : 'Profile updated successfully',
          ),
        ),
      );
      Navigator.pop(context, true);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final message = e.code == 'requires-recent-login'
          ? 'Please logout and login again before changing your email.'
          : 'Could not update profile: ${e.message}';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update profile: $e')));
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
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
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: TextStyle(color: primaryText),
        decoration: _inputDecoration(label: label, icon: icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(title: const Text('Edit Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF020617),
                  Color(0xFF1E293B),
                  Color(0xFF22C55E),
                ],
              ),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.manage_accounts_rounded,
                  color: Colors.white,
                  size: 42,
                ),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'Update your personal health profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _section(
            title: 'Basic Details',
            children: [
              _field(
                controller: firstNameController,
                label: 'First Name',
                icon: Icons.person_rounded,
              ),
              _field(
                controller: lastNameController,
                label: 'Last Name',
                icon: Icons.person_outline_rounded,
              ),
              _field(
                controller: emailController,
                label: 'Email',
                icon: Icons.email_rounded,
                keyboardType: TextInputType.emailAddress,
              ),
              _field(
                controller: phoneController,
                label: 'Phone Number',
                icon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _section(
            title: 'Body Information',
            children: [
              _field(
                controller: heightController,
                label: 'Height e.g. 162 cm',
                icon: Icons.height_rounded,
                keyboardType: TextInputType.number,
              ),
              _field(
                controller: weightController,
                label: 'Weight e.g. 81 kg',
                icon: Icons.monitor_weight_rounded,
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          const SizedBox(height: 14),
          _section(
            title: 'Dietary Requirement',
            children: [
              DropdownButtonFormField<String>(
                value: selectedDiet,
                dropdownColor: cardBg,
                decoration: _inputDecoration(
                  label: 'Dietary Preference',
                  icon: Icons.restaurant_menu_rounded,
                ),
                items: const [
                  DropdownMenuItem(value: 'All', child: Text('All')),
                  DropdownMenuItem(value: 'Veg', child: Text('Vegetarian')),
                  DropdownMenuItem(
                    value: 'Non-Veg',
                    child: Text('Non-Vegetarian'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => selectedDiet = value);
                },
              ),
              const SizedBox(height: 14),
              Text(
                'Allergies / Restrictions',
                style: TextStyle(
                  color: primaryText,
                  fontWeight: FontWeight.w900,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: allergyOptions.map((item) {
                  final selected = selectedAllergies.contains(item);
                  return FilterChip(
                    selected: selected,
                    label: Text(item),
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                    selectedColor: const Color(0xFF22C55E),
                    backgroundColor: softBg,
                    checkmarkColor: Colors.white,
                    side: BorderSide(
                      color: selected ? Colors.transparent : borderColor,
                    ),
                    onSelected: (value) {
                      setState(() {
                        if (value) {
                          selectedAllergies.add(item);
                        } else {
                          selectedAllergies.remove(item);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : saveProfile,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_rounded),
              label: Text(isSaving ? 'Saving...' : 'Save Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF22C55E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section({required String title, required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor.withOpacity(0.75)),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x66000000) : const Color(0x12000000),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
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
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
