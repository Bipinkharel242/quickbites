import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth_service.dart';
import '../main.dart';
import 'about_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool isLoading = true;
  Map<String, dynamic> userData = {};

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
    loadProfile();
  }

  String cleanValue(dynamic value, {String fallback = 'Not added'}) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  String withUnit(dynamic value, String unit) {
    final text = cleanValue(value);
    if (text == 'Not added') return text;
    if (text.toLowerCase().contains(unit.toLowerCase())) return text;
    return '$text $unit';
  }

  Future<void> loadProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      setState(() => isLoading = false);
      return;
    }

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      userData = doc.exists ? (doc.data() ?? {}) : {};

      userData['email'] = userData['email'] ?? user.email ?? '';
      userData['fullName'] =
          userData['fullName'] ??
          user.displayName ??
          user.email?.split('@').first ??
          'User';

      userPreference = cleanValue(
        userData['foodType'] ?? userData['mealPreference'] ?? userPreference,
        fallback: 'All',
      );

      await cacheProfileLocally(userData);
    } catch (_) {
      userData['email'] = user.email ?? '';
      userData['fullName'] =
          user.displayName ?? user.email?.split('@').first ?? 'User';
    }

    if (mounted) setState(() => isLoading = false);
  }

  Future<void> cacheProfileLocally(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'healthProfileName',
      cleanValue(data['fullName'], fallback: ''),
    );
    await prefs.setString(
      'healthProfileEmail',
      cleanValue(data['email'], fallback: ''),
    );
    await prefs.setString(
      'healthProfilePhone',
      cleanValue(data['phoneNumber'] ?? data['phone'], fallback: ''),
    );
    await prefs.setString(
      'healthProfileAge',
      cleanValue(data['age'], fallback: ''),
    );
    await prefs.setString(
      'healthProfileHeight',
      cleanValue(data['heightCm'] ?? data['height'], fallback: ''),
    );
    await prefs.setString(
      'healthProfileWeight',
      cleanValue(data['weightKg'] ?? data['weight'], fallback: ''),
    );
    await prefs.setString(
      'healthProfileGender',
      cleanValue(data['gender'], fallback: ''),
    );
    await prefs.setString(
      'healthProfileDietaryPreference',
      cleanValue(data['dietaryPreference'], fallback: ''),
    );
    await prefs.setString(
      'healthProfileFoodType',
      cleanValue(data['foodType'] ?? data['mealPreference'], fallback: ''),
    );
    await prefs.setString(
      'healthProfileFitnessGoal',
      cleanValue(data['fitnessGoal'], fallback: ''),
    );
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
    required IconData icon,
    Color color = const Color(0xFF22C55E),
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: secondaryText),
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
        borderSide: BorderSide(color: color, width: 1.7),
      ),
    );
  }

  Future<void> _editProfileDialog() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final nameController = TextEditingController(
      text: cleanValue(userData['fullName'], fallback: ''),
    );
    final phoneController = TextEditingController(
      text: cleanValue(
        userData['phoneNumber'] ?? userData['phone'],
        fallback: '',
      ),
    );
    final ageController = TextEditingController(
      text: cleanValue(userData['age'], fallback: ''),
    );
    final heightController = TextEditingController(
      text: cleanValue(
        userData['heightCm'] ?? userData['height'],
        fallback: '',
      ),
    );
    final weightController = TextEditingController(
      text: cleanValue(
        userData['weightKg'] ?? userData['weight'],
        fallback: '',
      ),
    );

    String gender = cleanValue(userData['gender'], fallback: 'Male');
    String dietaryPreference = cleanValue(
      userData['dietaryPreference'],
      fallback: 'No specific requirement',
    );
    String foodType = cleanValue(
      userData['foodType'] ?? userData['mealPreference'],
      fallback: 'All',
    );
    String fitnessGoal = cleanValue(
      userData['fitnessGoal'],
      fallback: 'Balanced health',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardBg,
              title: Text(
                'Edit Profile Details',
                style: TextStyle(
                  color: primaryText,
                  fontWeight: FontWeight.w900,
                ),
              ),
              content: SizedBox(
                width: 650,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      TextField(
                        controller: nameController,
                        style: TextStyle(color: primaryText),
                        decoration: _inputDecoration(
                          label: 'Full name',
                          icon: Icons.person_rounded,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: phoneController,
                        keyboardType: TextInputType.phone,
                        style: TextStyle(color: primaryText),
                        decoration: _inputDecoration(
                          label: 'Phone number',
                          icon: Icons.phone_rounded,
                          color: const Color(0xFF8B5CF6),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: ageController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: primaryText),
                              decoration: _inputDecoration(
                                label: 'Age',
                                icon: Icons.cake_rounded,
                                color: const Color(0xFFF97316),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: gender,
                              dropdownColor: cardBg,
                              style: TextStyle(color: primaryText),
                              decoration: _inputDecoration(
                                label: 'Gender',
                                icon: Icons.wc_rounded,
                                color: const Color(0xFF06B6D4),
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'Male',
                                  child: Text('Male'),
                                ),
                                DropdownMenuItem(
                                  value: 'Female',
                                  child: Text('Female'),
                                ),
                                DropdownMenuItem(
                                  value: 'Other',
                                  child: Text('Other'),
                                ),
                                DropdownMenuItem(
                                  value: 'Prefer not to say',
                                  child: Text('Prefer not to say'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value == null) return;
                                setDialogState(() => gender = value);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: heightController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: primaryText),
                              decoration: _inputDecoration(
                                label: 'Height (cm)',
                                icon: Icons.height_rounded,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: weightController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: primaryText),
                              decoration: _inputDecoration(
                                label: 'Weight (kg)',
                                icon: Icons.monitor_weight_rounded,
                                color: const Color(0xFFF97316),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: dietaryPreference,
                        dropdownColor: cardBg,
                        style: TextStyle(color: primaryText),
                        decoration: _inputDecoration(
                          label: 'Dietary requirement',
                          icon: Icons.health_and_safety_rounded,
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'No specific requirement',
                            child: Text('No specific requirement'),
                          ),
                          DropdownMenuItem(
                            value: 'Gluten free',
                            child: Text('Gluten free'),
                          ),
                          DropdownMenuItem(
                            value: 'Dairy free',
                            child: Text('Dairy free'),
                          ),
                          DropdownMenuItem(
                            value: 'Nut allergy',
                            child: Text('Nut allergy'),
                          ),
                          DropdownMenuItem(
                            value: 'Mushroom allergy',
                            child: Text('Mushroom allergy'),
                          ),
                          DropdownMenuItem(
                            value: 'Bean allergy',
                            child: Text('Bean allergy'),
                          ),
                          DropdownMenuItem(
                            value: 'Low carb',
                            child: Text('Low carb'),
                          ),
                          DropdownMenuItem(
                            value: 'High protein',
                            child: Text('High protein'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setDialogState(() => dietaryPreference = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: foodType,
                        dropdownColor: cardBg,
                        style: TextStyle(color: primaryText),
                        decoration: _inputDecoration(
                          label: 'Food type',
                          icon: Icons.restaurant_menu_rounded,
                          color: const Color(0xFF3B82F6),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'All', child: Text('All')),
                          DropdownMenuItem(
                            value: 'Vegetarian',
                            child: Text('Vegetarian'),
                          ),
                          DropdownMenuItem(
                            value: 'Non-vegetarian',
                            child: Text('Non-vegetarian'),
                          ),
                          DropdownMenuItem(
                            value: 'Vegan',
                            child: Text('Vegan'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setDialogState(() => foodType = value);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: fitnessGoal,
                        dropdownColor: cardBg,
                        style: TextStyle(color: primaryText),
                        decoration: _inputDecoration(
                          label: 'Fitness goal',
                          icon: Icons.flag_rounded,
                          color: const Color(0xFF8B5CF6),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Balanced health',
                            child: Text('Balanced health'),
                          ),
                          DropdownMenuItem(
                            value: 'Weight loss',
                            child: Text('Weight loss'),
                          ),
                          DropdownMenuItem(
                            value: 'Muscle gain',
                            child: Text('Muscle gain'),
                          ),
                          DropdownMenuItem(
                            value: 'Improve hydration',
                            child: Text('Improve hydration'),
                          ),
                          DropdownMenuItem(
                            value: 'Improve sleep',
                            child: Text('Improve sleep'),
                          ),
                          DropdownMenuItem(
                            value: 'Improve activity',
                            child: Text('Improve activity'),
                          ),
                          DropdownMenuItem(
                            value: 'Maintain weight',
                            child: Text('Maintain weight'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setDialogState(() => fitnessGoal = value);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    final updatedData = {
                      'uid': user.uid,
                      'fullName': nameController.text.trim(),
                      'email': user.email ?? userData['email'] ?? '',
                      'phoneNumber': phoneController.text.trim(),
                      'age': ageController.text.trim(),
                      'gender': gender,
                      'heightCm': heightController.text.trim(),
                      'weightKg': weightController.text.trim(),
                      'dietaryPreference': dietaryPreference,
                      'mealPreference': foodType,
                      'foodType': foodType,
                      'fitnessGoal': fitnessGoal,
                      'updatedAt': DateTime.now().toIso8601String(),
                    };

                    await user.updateDisplayName(nameController.text.trim());
                    await _firestore
                        .collection('users')
                        .doc(user.uid)
                        .set(updatedData, SetOptions(merge: true));
                    await cacheProfileLocally(updatedData);

                    userPreference = foodType;
                    await savePreference();

                    if (dialogContext.mounted)
                      Navigator.pop(dialogContext, true);
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    phoneController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();

    if (saved == true) {
      await loadProfile();
      if (!mounted) return;
      ScaffoldMessenger.of(this.context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  Future<void> _changePasswordDialog() async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) return;

    final oldPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    bool obscureOld = true;
    bool obscureNew = true;
    bool obscureConfirm = true;
    bool loading = false;

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submitChange() async {
              final oldPassword = oldPasswordController.text.trim();
              final newPassword = newPasswordController.text.trim();
              final confirmPassword = confirmPasswordController.text.trim();

              if (oldPassword.isEmpty ||
                  newPassword.isEmpty ||
                  confirmPassword.isEmpty) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Please fill all password fields'),
                  ),
                );
                return;
              }

              if (newPassword.length < 6) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('New password must be at least 6 characters'),
                  ),
                );
                return;
              }

              if (newPassword != confirmPassword) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'New password and confirm password do not match',
                    ),
                  ),
                );
                return;
              }

              try {
                setDialogState(() => loading = true);
                final credential = EmailAuthProvider.credential(
                  email: email,
                  password: oldPassword,
                );
                await user.reauthenticateWithCredential(credential);
                await user.updatePassword(newPassword);

                Navigator.of(dialogContext).pop();
                if (!mounted) return;
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Password changed successfully'),
                  ),
                );
              } on FirebaseAuthException catch (e) {
                setDialogState(() => loading = false);
                String message = 'Could not change password';
                if (e.code == 'wrong-password' ||
                    e.code == 'invalid-credential') {
                  message = 'Old password is incorrect';
                } else if (e.message != null) {
                  message = e.message!;
                }
                if (!mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(message)));
              }
            }

            return AlertDialog(
              backgroundColor: cardBg,
              title: Text(
                'Change Password',
                style: TextStyle(
                  color: primaryText,
                  fontWeight: FontWeight.w900,
                ),
              ),
              content: SizedBox(
                width: 520,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _passwordField(
                      controller: oldPasswordController,
                      label: 'Current password',
                      obscure: obscureOld,
                      onToggle: () =>
                          setDialogState(() => obscureOld = !obscureOld),
                    ),
                    const SizedBox(height: 12),
                    _passwordField(
                      controller: newPasswordController,
                      label: 'New password',
                      obscure: obscureNew,
                      onToggle: () =>
                          setDialogState(() => obscureNew = !obscureNew),
                    ),
                    const SizedBox(height: 12),
                    _passwordField(
                      controller: confirmPasswordController,
                      label: 'Confirm new password',
                      obscure: obscureConfirm,
                      onToggle: () => setDialogState(
                        () => obscureConfirm = !obscureConfirm,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: loading
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  onPressed: loading ? null : submitChange,
                  icon: loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.lock_reset_rounded),
                  label: Text(loading ? 'Updating...' : 'Update Password'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool obscure,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(color: primaryText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: secondaryText),
        prefixIcon: const Icon(Icons.lock_rounded, color: Color(0xFF22C55E)),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            obscure ? Icons.visibility_off_rounded : Icons.visibility_rounded,
            color: secondaryText,
          ),
        ),
        filled: true,
        fillColor: softBg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor),
        ),
      ),
    );
  }

  Future<void> _deleteProfile() async {
    final currentUser = _auth.currentUser;
    final email = currentUser?.email;
    if (currentUser == null || email == null) return;

    final passwordController = TextEditingController();
    bool loading = false;
    bool obscure = true;

    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submitDelete() async {
              final password = passwordController.text.trim();

              if (password.isEmpty) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text('Enter current password to delete profile'),
                  ),
                );
                return;
              }

              try {
                setDialogState(() => loading = true);
                final credential = EmailAuthProvider.credential(
                  email: email,
                  password: password,
                );
                await currentUser.reauthenticateWithCredential(credential);
                await _firestore
                    .collection('users')
                    .doc(currentUser.uid)
                    .delete();

                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();

                await currentUser.delete();

                if (dialogContext.mounted) Navigator.pop(dialogContext, true);
              } on FirebaseAuthException catch (e) {
                setDialogState(() => loading = false);
                String message = 'Could not delete profile';
                if (e.code == 'wrong-password' ||
                    e.code == 'invalid-credential') {
                  message = 'Current password is incorrect';
                } else if (e.message != null) {
                  message = e.message!;
                }
                if (!mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(message)));
              }
            }

            return AlertDialog(
              backgroundColor: cardBg,
              title: const Text(
                'Delete Profile?',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w900,
                ),
              ),
              content: SizedBox(
                width: 520,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'This will permanently delete your account and profile data. Enter your current password to continue.',
                      style: TextStyle(color: secondaryText, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: passwordController,
                      obscureText: obscure,
                      style: TextStyle(color: primaryText),
                      decoration: InputDecoration(
                        labelText: 'Current password',
                        labelStyle: TextStyle(color: secondaryText),
                        prefixIcon: const Icon(
                          Icons.lock_rounded,
                          color: Colors.red,
                        ),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setDialogState(() => obscure = !obscure),
                          icon: Icon(
                            obscure
                                ? Icons.visibility_off_rounded
                                : Icons.visibility_rounded,
                            color: secondaryText,
                          ),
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
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: loading
                      ? null
                      : () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton.icon(
                  onPressed: loading ? null : submitDelete,
                  icon: loading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.delete_forever_rounded),
                  label: Text(loading ? 'Deleting...' : 'Delete Permanently'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    passwordController.dispose();

    if (deleted == true && mounted) {
      ScaffoldMessenger.of(this.context).showSnackBar(
        const SnackBar(content: Text('Profile deleted successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final currentUser = _auth.currentUser;

    if (isLoading) {
      return Scaffold(
        backgroundColor: pageBg,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final fullName = cleanValue(
      userData['fullName'] ??
          currentUser?.displayName ??
          currentUser?.email?.split('@').first,
      fallback: 'User',
    );
    final email = cleanValue(
      userData['email'] ?? currentUser?.email,
      fallback: 'No email',
    );
    final phone = cleanValue(userData['phoneNumber'] ?? userData['phone']);
    final preference = cleanValue(
      userData['foodType'] ?? userData['mealPreference'] ?? userPreference,
    );
    final height = withUnit(userData['heightCm'] ?? userData['height'], 'cm');
    final weight = withUnit(userData['weightKg'] ?? userData['weight'], 'kg');
    final age = cleanValue(userData['age']);
    final gender = cleanValue(userData['gender']);
    final dietaryPreference = cleanValue(userData['dietaryPreference']);
    final fitnessGoal = cleanValue(userData['fitnessGoal']);
    final photoUrl = cleanValue(userData['photoUrl'], fallback: '');

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: loadProfile,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 150),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: primaryText,
                      ),
                    ),
                  ),
                  _themeMiniButton(),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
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
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 52,
                      backgroundColor: const Color(0xFF22C55E),
                      backgroundImage: photoUrl.isNotEmpty
                          ? NetworkImage(photoUrl)
                          : null,
                      child: photoUrl.isEmpty
                          ? const Icon(
                              Icons.person_rounded,
                              color: Colors.white,
                              size: 50,
                            )
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      fullName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      email,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _editProfileDialog,
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Edit Profile'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFF111827),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _sectionCard(
                title: 'Personal Information',
                icon: Icons.badge_rounded,
                children: [
                  _infoRow(Icons.phone_rounded, 'Phone', phone),
                  _infoRow(Icons.cake_rounded, 'Age', age),
                  _infoRow(Icons.wc_rounded, 'Gender', gender),
                  _infoRow(Icons.height_rounded, 'Height', height),
                  _infoRow(Icons.monitor_weight_rounded, 'Weight', weight),
                  _infoRow(
                    Icons.restaurant_menu_rounded,
                    'Food Type',
                    preference,
                  ),
                  _infoRow(
                    Icons.health_and_safety_rounded,
                    'Dietary Requirement',
                    dietaryPreference,
                  ),
                  _infoRow(Icons.flag_rounded, 'Fitness Goal', fitnessGoal),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                title: 'Security',
                icon: Icons.security_rounded,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _changePasswordDialog,
                      icon: const Icon(Icons.lock_reset_rounded),
                      label: const Text('Change Password'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF22C55E),
                        side: const BorderSide(color: Color(0xFF22C55E)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _sectionCard(
                title: 'App Settings',
                icon: Icons.settings_rounded,
                children: [
                  DropdownButtonFormField<String>(
                    value: userPreference,
                    dropdownColor: cardBg,
                    decoration: InputDecoration(
                      labelText: 'Meal Preference',
                      labelStyle: TextStyle(color: secondaryText),
                      filled: true,
                      fillColor: softBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(color: borderColor),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'All', child: Text('All')),
                      DropdownMenuItem(
                        value: 'Vegetarian',
                        child: Text('Vegetarian'),
                      ),
                      DropdownMenuItem(
                        value: 'Non-vegetarian',
                        child: Text('Non-vegetarian'),
                      ),
                      DropdownMenuItem(value: 'Vegan', child: Text('Vegan')),
                    ],
                    onChanged: (value) async {
                      if (value == null) return;
                      setState(() {
                        userPreference = value;
                        userData['foodType'] = value;
                        userData['mealPreference'] = value;
                      });
                      await savePreference();

                      final user = _auth.currentUser;
                      if (user != null) {
                        await _firestore.collection('users').doc(user.uid).set({
                          'foodType': value,
                          'mealPreference': value,
                        }, SetOptions(merge: true));
                      }

                      await cacheProfileLocally(userData);
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AboutScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.info_outline_rounded),
                      label: const Text('About QuickBites'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF22C55E),
                        side: const BorderSide(color: Color(0xFF22C55E)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () async => authService.logout(),
                      icon: const Icon(Icons.logout_rounded),
                      label: const Text('Logout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _deleteProfile,
                      icon: const Icon(Icons.delete_forever_rounded),
                      label: const Text('Delete Profile'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _themeMiniButton() {
    return GestureDetector(
      onTap: () async {
        setState(() => isDarkMode = !isDarkMode);
        themeNotifier.value = isDarkMode ? ThemeMode.dark : ThemeMode.light;
        await saveDarkMode();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 54,
        height: 34,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF334155) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: isDark ? const Color(0x55000000) : const Color(0x12000000),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 250),
          alignment: isDarkMode ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDarkMode ? const Color(0xFF22C55E) : Colors.orange,
            ),
            child: Icon(
              isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              size: 16,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: const Color(
                  0xFF22C55E,
                ).withOpacity(isDark ? 0.18 : 0.10),
                child: Icon(icon, color: const Color(0xFF22C55E), size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        children: [
          Icon(icon, color: secondaryText, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(color: primaryText, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
