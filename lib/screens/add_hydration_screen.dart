import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../notification_service.dart';

import '../main.dart';

class AddHydrationScreen extends StatefulWidget {
  const AddHydrationScreen({super.key});

  @override
  State<AddHydrationScreen> createState() => _AddHydrationScreenState();
}

class _AddHydrationScreenState extends State<AddHydrationScreen>
    with SingleTickerProviderStateMixin {
  final int goalMl = 3000;
  final customAmountController = TextEditingController();

  late AnimationController splashController;
  late Animation<double> splashAnimation;

  @override
  void initState() {
    super.initState();

    splashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    splashAnimation = CurvedAnimation(
      parent: splashController,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    customAmountController.dispose();
    splashController.dispose();
    super.dispose();
  }

  String todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  Future<void> saveHydrationHistory() async {
    final prefs = await SharedPreferences.getInstance();

    final raw = prefs.getString('hydrationHistory');
    Map<String, dynamic> history = {};

    if (raw != null && raw.isNotEmpty) {
      history = Map<String, dynamic>.from(jsonDecode(raw));
    }

    history[todayKey()] = {
      'hydrationMl': todayHydrationMl,
      'goalMl': goalMl,
      'savedAt': DateTime.now().toIso8601String(),
    };

    await prefs.setString('hydrationHistory', jsonEncode(history));
    await prefs.setInt('todayHydrationForProgress', todayHydrationMl);
  }

  Future<void> addWater(int ml) async {
    await addHydration(ml);
    await saveHydrationHistory();
    if (todayHydrationMl >= 3000) {
      await NotificationService.stopHydrationReminder();
    } else {
      await NotificationService.startHourlyHydrationReminder();
    }

    if (!mounted) return;

    splashController.forward(from: 0);

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${ml}ml water added 💧'),
        backgroundColor: const Color(0xFF2563EB),
      ),
    );
  }

  Future<void> showCustomAmountDialog() async {
    customAmountController.clear();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Custom Water'),
          content: TextField(
            controller: customAmountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount in ml',
              hintText: 'Example: 350',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.water_drop_rounded),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = int.tryParse(customAmountController.text.trim());

                if (amount == null || amount <= 0) return;

                Navigator.pop(context);
                addWater(amount);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = (todayHydrationMl / goalMl).clamp(0.0, 1.0);
    final remaining = goalMl - todayHydrationMl;
    final completed = todayHydrationMl >= goalMl;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
      appBar: AppBar(title: const Text('Hydration Tracker')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2563EB), Color(0xFF06B6D4)],
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x22000000),
                      blurRadius: 20,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ScaleTransition(
                      scale: Tween<double>(begin: 0.9, end: 1.12).animate(
                        CurvedAnimation(
                          parent: splashController,
                          curve: Curves.elasticOut,
                        ),
                      ),
                      child: const Icon(
                        Icons.water_drop_rounded,
                        color: Colors.white,
                        size: 62,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      '${(todayHydrationMl / 1000).toStringAsFixed(1)}L / 3.0L',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      completed
                          ? 'Goal completed for today 🎉'
                          : '${remaining}ml remaining today',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 18),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 14,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Add Water',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF111827),
                ),
              ),

              const SizedBox(height: 14),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 2.2,
                children: [
                  waterButton(250, Icons.local_drink_rounded),
                  waterButton(500, Icons.water_drop_rounded),
                  waterButton(750, Icons.opacity_rounded),
                  waterButton(1000, Icons.water_rounded),
                ],
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: showCustomAmountDialog,
                  icon: const Icon(Icons.edit_rounded),
                  label: const Text('Add Custom Amount'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2563EB),
                    side: const BorderSide(color: Color(0xFF2563EB)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      completed
                          ? Icons.check_circle
                          : Icons.notifications_active,
                      color: completed ? Colors.green : Colors.orange,
                      size: 34,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        completed
                            ? 'Great job! You reached your 3L hydration goal today.'
                            : 'Keep drinking water regularly until you reach 3L today.',
                        style: const TextStyle(
                          fontSize: 15,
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

          IgnorePointer(
            child: Center(
              child: ScaleTransition(
                scale: splashAnimation,
                child: FadeTransition(
                  opacity: ReverseAnimation(splashAnimation),
                  child: const Icon(
                    Icons.water_drop_rounded,
                    color: Color(0x882563EB),
                    size: 180,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget waterButton(int ml, IconData icon) {
    return ElevatedButton(
      onPressed: () => addWater(ml),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2563EB),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon),
          const SizedBox(width: 8),
          Text(
            '+ ${ml}ml',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
