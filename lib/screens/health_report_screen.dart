import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../main.dart';
import '../user_profile_service.dart';
import 'health_profile_screen.dart';

class HealthReportScreen extends StatefulWidget {
  const HealthReportScreen({super.key});

  @override
  State<HealthReportScreen> createState() => _HealthReportScreenState();
}

class _HealthReportScreenState extends State<HealthReportScreen> {
  int selectedTab = 0;

  Map<String, dynamic> progressHistory = {};

  int calorieGoal = 2200;
  int waterGoalMl = 3000;
  int stepGoal = 8000;
  double sleepGoal = 8.0;

  String profileName = 'Not provided';
  String profileEmail = 'Not provided';
  String profilePhone = 'Not provided';
  String profileAge = 'Not provided';
  String profileGender = 'Not provided';
  String profileHeight = 'Not provided';
  String profileWeight = 'Not provided';
  String profileDietaryPreference = 'Not provided';
  String profileFoodType = 'Not provided';
  String profileFitnessGoal = 'Not provided';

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
    loadReportData();
  }

  String dateKey(DateTime date) {
    return '${date.year}-${date.month}-${date.day}';
  }

  String safeText(dynamic value, {String fallback = 'Not provided'}) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? fallback : text;
  }

  String addUnit(dynamic value, String unit) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return 'Not provided';
    if (text.toLowerCase().contains(unit.toLowerCase())) return text;
    return '$text $unit';
  }

  Future<void> loadProfileFromLocal(SharedPreferences prefs) async {
    await loadProfileFromFirestoreThenCache(prefs);
  }

  Future<void> loadProfileFromFirestoreThenCache(
    SharedPreferences prefs,
  ) async {
    final firestoreProfile = await UserProfileService().getCurrentUserProfile();

    if (firestoreProfile == null) {
      await loadProfileFromLocal(prefs);
      return;
    }

    profileName = safeText(firestoreProfile['fullName']);
    profileEmail = safeText(firestoreProfile['email']);
    profilePhone = safeText(
      firestoreProfile['phoneNumber'] ?? firestoreProfile['phone'],
    );
    profileAge = safeText(firestoreProfile['age']);
    profileGender = safeText(firestoreProfile['gender']);
    profileHeight = addUnit(
      firestoreProfile['heightCm'] ?? firestoreProfile['height'],
      'cm',
    );
    profileWeight = addUnit(
      firestoreProfile['weightKg'] ?? firestoreProfile['weight'],
      'kg',
    );
    profileDietaryPreference = safeText(firestoreProfile['dietaryPreference']);
    profileFoodType = safeText(
      firestoreProfile['foodType'] ?? firestoreProfile['mealPreference'],
    );
    profileFitnessGoal = safeText(firestoreProfile['fitnessGoal']);

    await prefs.setString(
      'healthProfileName',
      profileName == 'Not provided' ? '' : profileName,
    );
    await prefs.setString(
      'healthProfileEmail',
      profileEmail == 'Not provided' ? '' : profileEmail,
    );
    await prefs.setString(
      'healthProfilePhone',
      profilePhone == 'Not provided' ? '' : profilePhone,
    );
    await prefs.setString(
      'healthProfileAge',
      profileAge == 'Not provided' ? '' : profileAge,
    );
    await prefs.setString(
      'healthProfileHeight',
      profileHeight == 'Not provided'
          ? ''
          : profileHeight.replaceAll(' cm', ''),
    );
    await prefs.setString(
      'healthProfileWeight',
      profileWeight == 'Not provided'
          ? ''
          : profileWeight.replaceAll(' kg', ''),
    );
    await prefs.setString(
      'healthProfileGender',
      profileGender == 'Not provided' ? '' : profileGender,
    );
    await prefs.setString(
      'healthProfileDietaryPreference',
      profileDietaryPreference == 'Not provided'
          ? ''
          : profileDietaryPreference,
    );
    await prefs.setString(
      'healthProfileFoodType',
      profileFoodType == 'Not provided' ? '' : profileFoodType,
    );
    await prefs.setString(
      'healthProfileFitnessGoal',
      profileFitnessGoal == 'Not provided' ? '' : profileFitnessGoal,
    );
  }

  Future<void> loadReportData() async {
    final prefs = await SharedPreferences.getInstance();

    calorieGoal = prefs.getInt('goalCalories') ?? 2200;
    waterGoalMl = prefs.getInt('goalWaterMl') ?? 3000;
    stepGoal = prefs.getInt('goalSteps') ?? 8000;
    sleepGoal = prefs.getDouble('goalSleepHours') ?? 8.0;

    await loadProfileFromFirestoreThenCache(prefs);

    final raw = prefs.getString('smartProgressHistory');
    if (raw != null && raw.isNotEmpty) {
      progressHistory = Map<String, dynamic>.from(jsonDecode(raw));
    }

    if (mounted) setState(() {});
  }

  int historyInt(String key, String field) {
    final item = progressHistory[key];
    if (item is! Map) return 0;
    return int.tryParse(item[field]?.toString() ?? '') ?? 0;
  }

  double historyDouble(String key, String field) {
    final item = progressHistory[key];
    if (item is! Map) return 0;
    return double.tryParse(item[field]?.toString() ?? '') ?? 0;
  }

  List<String> weekKeys() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    return List.generate(
      7,
      (index) => dateKey(monday.add(Duration(days: index))),
    );
  }

  List<String> monthKeys() {
    final now = DateTime.now();
    return List.generate(
      30,
      (index) => dateKey(now.subtract(Duration(days: 29 - index))),
    );
  }

  List<String> activeKeys() {
    return weekKeys();
  }

  int totalInt(String field) {
    int total = 0;
    for (final key in activeKeys()) {
      total += historyInt(key, field);
    }
    return total;
  }

  double averageDouble(String field) {
    double total = 0;
    int days = 0;

    for (final key in activeKeys()) {
      final value = historyDouble(key, field);
      if (value > 0) {
        total += value;
        days++;
      }
    }

    if (days == 0) return 0;
    return total / days;
  }

  double averageInt(String field) {
    double total = 0;
    int days = 0;

    for (final key in activeKeys()) {
      final value = historyInt(key, field);
      if (value > 0) {
        total += value;
        days++;
      }
    }

    if (days == 0) return 0;
    return total / days;
  }

  double progress(num value, num goal) {
    if (goal <= 0) return 0;
    return (value / goal).clamp(0.0, 1.0).toDouble();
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

  String aiReportSummary() {
    final avgWater = averageInt('hydrationMl');
    final avgSteps = averageInt('steps');
    final avgSleep = averageDouble('sleepHours');
    final totalBurned = totalInt('caloriesBurned');

    if (progressHistory.isEmpty) {
      return 'Start adding daily progress data to generate your weekly and monthly health report.';
    }

    if (avgWater < waterGoalMl * 0.6) {
      return 'Your hydration is below target. Try adding regular water reminders throughout the day.';
    }

    if (avgSleep > 0 && avgSleep < sleepGoal) {
      return 'Your sleep average is below your goal. Better sleep can improve energy and food choices.';
    }

    if (avgSteps < stepGoal * 0.5) {
      return 'Your walking activity is low. A short daily walk can improve your weekly progress.';
    }

    if (totalBurned > 2000) {
      return 'Great activity level. You are building strong weekly movement habits.';
    }

    return 'Your report looks balanced. Keep tracking meals, hydration, activity and sleep consistently.';
  }

  double weeklyAverageInt(String field) {
    double total = 0;
    int days = 0;

    for (final key in weekKeys()) {
      final value = historyInt(key, field);
      if (value > 0) {
        total += value;
        days++;
      }
    }

    if (days == 0) return 0;
    return total / days;
  }

  int weeklyHealthScore() {
    final avgCalories = weeklyAverageInt('caloriesIn');
    final avgHydration = weeklyAverageInt('hydrationMl');
    final avgSteps = weeklyAverageInt('steps');
    final avgSleep = averageDouble('sleepHours');
    final avgBurned = weeklyAverageInt('caloriesBurned');

    final hydrationScore = progress(avgHydration, waterGoalMl) * 25;
    final stepsScore = progress(avgSteps, stepGoal) * 20;
    final sleepScore = progress(avgSleep, sleepGoal) * 20;
    final activityScore = progress(avgBurned, 400) * 15;

    double calorieScore = 20;
    if (avgCalories > 0) {
      final diff = (avgCalories - calorieGoal).abs();
      calorieScore = (1 - progress(diff, calorieGoal)).clamp(0.0, 1.0) * 20;
    } else {
      calorieScore = 0;
    }

    return (hydrationScore +
            stepsScore +
            sleepScore +
            activityScore +
            calorieScore)
        .clamp(0, 100)
        .round();
  }

  String finalWeeklyConclusion() {
    final score = weeklyHealthScore();
    final avgHydration = weeklyAverageInt('hydrationMl');
    final avgSteps = weeklyAverageInt('steps');
    final avgSleep = averageDouble('sleepHours');
    final avgBurned = weeklyAverageInt('caloriesBurned');

    final name = profileName == 'Not provided' ? 'The user' : profileName;

    final List<String> points = [];

    if (avgHydration >= waterGoalMl * 0.85) {
      points.add(
        '$name maintained strong hydration consistency during the week.',
      );
    } else {
      points.add(
        '$name needs to improve hydration consistency to meet the daily water goal.',
      );
    }

    if (avgSleep > 0 && avgSleep < sleepGoal) {
      points.add(
        'Average sleep remained below the target of ${sleepGoal.toStringAsFixed(1)} hours.',
      );
    } else if (avgSleep >= sleepGoal) {
      points.add(
        'Sleep performance was healthy and close to the weekly target.',
      );
    } else {
      points.add(
        'Sleep data was not fully recorded, so sleep analysis is limited.',
      );
    }

    if (avgSteps >= stepGoal * 0.8) {
      points.add(
        'Walking activity was strong and close to the weekly step target.',
      );
    } else {
      points.add(
        'Walking activity can be improved by adding short daily walks.',
      );
    }

    if (avgBurned >= 300) {
      points.add(
        'Calories burned data shows positive activity effort across the week.',
      );
    } else {
      points.add(
        'Activity data is low or incomplete; recording exercise will improve future reports.',
      );
    }

    points.add('Overall weekly health consistency score: $score%.');

    return points.join('\n');
  }

  List<int> weeklyFieldValues(String field) {
    return weekKeys().map((key) => historyInt(key, field)).toList();
  }

  List<double> weeklySleepValues() {
    return weekKeys().map((key) => historyDouble(key, 'sleepHours')).toList();
  }

  pw.Widget _pdfBarChart({
    required String title,
    required List<num> values,
    required num goal,
    required PdfColor color,
    required String unit,
  }) {
    final labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400),
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: List.generate(values.length, (index) {
              final raw = values[index];
              final height = (progress(raw, goal) * 80).clamp(6.0, 80.0);

              return pw.Expanded(
                child: pw.Column(
                  mainAxisAlignment: pw.MainAxisAlignment.end,
                  children: [
                    pw.Container(
                      height: height,
                      width: 18,
                      decoration: pw.BoxDecoration(
                        color: color,
                        borderRadius: pw.BorderRadius.circular(4),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      labels[index],
                      style: const pw.TextStyle(fontSize: 8),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      raw == 0
                          ? '-'
                          : raw is double
                          ? '${raw.toStringAsFixed(1)}$unit'
                          : '$raw$unit',
                      style: const pw.TextStyle(fontSize: 7),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  pw.Widget _pdfScoreCircle(int score) {
    PdfColor color = PdfColors.red;
    if (score >= 80) {
      color = PdfColors.green;
    } else if (score >= 60) {
      color = PdfColors.orange;
    }

    return pw.Container(
      width: 100,
      height: 100,
      decoration: pw.BoxDecoration(
        shape: pw.BoxShape.circle,
        border: pw.Border.all(color: color, width: 8),
      ),
      child: pw.Center(
        child: pw.Column(
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            pw.Text(
              '$score%',
              style: pw.TextStyle(
                fontSize: 24,
                fontWeight: pw.FontWeight.bold,
                color: color,
              ),
            ),
            pw.Text('Health Score', style: const pw.TextStyle(fontSize: 8)),
          ],
        ),
      ),
    );
  }

  Future<void> exportHealthReportPdf() async {
    const period = 'Weekly';

    final totalCaloriesIn = totalInt('caloriesIn');
    final totalBurned = totalInt('caloriesBurned');
    final totalHydration = totalInt('hydrationMl');
    final totalSteps = totalInt('steps');
    final avgSleep = averageDouble('sleepHours');
    final score = weeklyHealthScore();

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(26),
        build: (context) {
          return [
            pw.Container(
              padding: const pw.EdgeInsets.all(18),
              decoration: pw.BoxDecoration(
                color: PdfColors.green700,
                borderRadius: pw.BorderRadius.circular(14),
              ),
              child: pw.Row(
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'QuickBites Weekly Health Report',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          'Professional summary of calories, hydration, activity, steps and sleep.',
                          style: const pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _pdfScoreCircle(score),
                ],
              ),
            ),

            pw.SizedBox(height: 18),

            pw.Text(
              'Report Owner',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400),
              children: [
                _pdfRow('Full Name', profileName, 'Report owner'),
                _pdfRow('Email', profileEmail, 'Contact detail'),
                _pdfRow('Phone', profilePhone, 'Contact detail'),
                _pdfRow(
                  'Age / Gender',
                  '$profileAge / $profileGender',
                  'Personal detail',
                ),
                _pdfRow(
                  'Height / Weight',
                  '$profileHeight / $profileWeight',
                  'Body profile',
                ),
                _pdfRow(
                  'Dietary Preference',
                  profileDietaryPreference,
                  'Food requirement',
                ),
                _pdfRow(
                  'Food Type',
                  profileFoodType,
                  'Veg / Non-veg preference',
                ),
                _pdfRow('Fitness Goal', profileFitnessGoal, 'Primary goal'),
              ],
            ),

            pw.SizedBox(height: 18),

            pw.Text(
              'Weekly Matrix Summary',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400),
              children: [
                _pdfRow(
                  'Metric',
                  'Weekly Value',
                  'Goal / Reading',
                  isHeader: true,
                ),
                _pdfRow(
                  'Calories Intake',
                  '$totalCaloriesIn kcal',
                  'Weekly goal: ${calorieGoal * 7} kcal',
                ),
                _pdfRow(
                  'Calories Burned',
                  '$totalBurned kcal',
                  'Activity effort recorded',
                ),
                _pdfRow(
                  'Hydration',
                  '${(totalHydration / 1000).toStringAsFixed(1)} L',
                  'Weekly goal: ${(waterGoalMl * 7 / 1000).toStringAsFixed(1)} L',
                ),
                _pdfRow(
                  'Steps',
                  '$totalSteps steps',
                  'Weekly goal: ${stepGoal * 7} steps',
                ),
                _pdfRow(
                  'Average Sleep',
                  '${avgSleep.toStringAsFixed(1)} hours',
                  'Goal: ${sleepGoal.toStringAsFixed(1)} hours/day',
                ),
                _pdfRow(
                  'Overall Score',
                  '$score%',
                  score >= 80
                      ? 'Excellent consistency'
                      : score >= 60
                      ? 'Good, but can improve'
                      : 'Needs more consistency',
                ),
              ],
            ),

            pw.SizedBox(height: 18),

            pw.Text(
              'Visual Weekly Trends',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            _pdfBarChart(
              title: 'Weekly Calorie Intake',
              values: weeklyFieldValues('caloriesIn'),
              goal: calorieGoal,
              color: PdfColors.orange,
              unit: '',
            ),
            pw.SizedBox(height: 12),
            _pdfBarChart(
              title: 'Hydration Trend',
              values: weeklyFieldValues('hydrationMl'),
              goal: waterGoalMl,
              color: PdfColors.blue,
              unit: 'ml',
            ),
            pw.SizedBox(height: 12),
            _pdfBarChart(
              title: 'Steps Trend',
              values: weeklyFieldValues('steps'),
              goal: stepGoal,
              color: PdfColors.green,
              unit: '',
            ),
            pw.SizedBox(height: 12),
            _pdfBarChart(
              title: 'Sleep Trend',
              values: weeklySleepValues(),
              goal: sleepGoal,
              color: PdfColors.cyan,
              unit: 'h',
            ),

            pw.SizedBox(height: 18),

            pw.Text(
              'AI Weekly Conclusion',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Container(
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: pw.BorderRadius.circular(10),
              ),
              child: pw.Text(
                finalWeeklyConclusion(),
                style: const pw.TextStyle(fontSize: 12, lineSpacing: 5),
              ),
            ),

            pw.SizedBox(height: 18),

            pw.Text(
              'Professional Notes',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Bullet(
              text:
                  'This weekly report is generated from saved QuickBites progress data.',
            ),
            pw.Bullet(
              text:
                  'User profile details are included to identify whose health report this is.',
            ),
            pw.Bullet(
              text:
                  'Charts show daily performance against the user’s personalised goals.',
            ),
            pw.Bullet(
              text:
                  'Manual entries improve the accuracy of calories burned, steps and sleep reporting.',
            ),

            pw.SizedBox(height: 24),

            pw.Align(
              alignment: pw.Alignment.center,
              child: pw.Text(
                'Generated by QuickBites • Weekly Report',
                style: const pw.TextStyle(
                  color: PdfColors.grey600,
                  fontSize: 11,
                ),
              ),
            ),
          ];
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'quickbites_weekly_health_report.pdf',
    );
  }

  pw.TableRow _pdfRow(
    String left,
    String middle,
    String right, {
    bool isHeader = false,
  }) {
    return pw.TableRow(
      decoration: isHeader
          ? const pw.BoxDecoration(color: PdfColors.green100)
          : null,
      children: [
        _pdfCell(left, isHeader: isHeader),
        _pdfCell(middle, isHeader: isHeader),
        _pdfCell(right, isHeader: isHeader),
      ],
    );
  }

  pw.Widget _pdfCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 11,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const period = 'Weekly';
    final totalCaloriesIn = totalInt('caloriesIn');
    final totalBurned = totalInt('caloriesBurned');
    final totalHydration = totalInt('hydrationMl');
    final totalSteps = totalInt('steps');
    final avgSleep = averageDouble('sleepHours');

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        title: const Text('Health Report'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Health Profile',
            icon: const Icon(Icons.person_rounded),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HealthProfileScreen()),
              );
              await loadReportData();
            },
          ),
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf_rounded),
            onPressed: exportHealthReportPdf,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadReportData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          children: [
            _heroCard(period),
            const SizedBox(height: 16),
            _healthScoreCard(),
            const SizedBox(height: 16),
            _userProfileCard(),
            const SizedBox(height: 16),
            _aiSummaryCard(),
            const SizedBox(height: 12),
            _finalConclusionCard(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: exportHealthReportPdf,
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: const Text('Export PDF Report'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF22C55E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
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
            const SizedBox(height: 16),
            Row(
              children: [
                _reportStatCard(
                  icon: Icons.local_fire_department_rounded,
                  title: 'Calories In',
                  value: '$totalCaloriesIn',
                  subtitle: 'kcal $period',
                  color: const Color(0xFFF97316),
                ),
                const SizedBox(width: 12),
                _reportStatCard(
                  icon: Icons.directions_run_rounded,
                  title: 'Calories Burned',
                  value: '$totalBurned',
                  subtitle: 'kcal $period',
                  color: const Color(0xFF8B5CF6),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _reportStatCard(
                  icon: Icons.water_drop_rounded,
                  title: 'Hydration',
                  value: '${(totalHydration / 1000).toStringAsFixed(1)}L',
                  subtitle: 'total water',
                  color: const Color(0xFF3B82F6),
                ),
                const SizedBox(width: 12),
                _reportStatCard(
                  icon: Icons.directions_walk_rounded,
                  title: 'Steps',
                  value: '$totalSteps',
                  subtitle: 'total steps',
                  color: const Color(0xFF22C55E),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _wideProgressCard(
              icon: Icons.bedtime_rounded,
              title: 'Average Sleep',
              value: '${avgSleep.toStringAsFixed(1)}h',
              subtitle: 'Goal: ${sleepGoal.toStringAsFixed(1)}h',
              progressValue: progress(avgSleep, sleepGoal),
              color: const Color(0xFF06B6D4),
            ),
            const SizedBox(height: 16),
            _miniChartCard(
              title: '$period Steps Trend',
              field: 'steps',
              goal: stepGoal,
              color: const Color(0xFF22C55E),
            ),
            const SizedBox(height: 16),
            _miniChartCard(
              title: '$period Hydration Trend',
              field: 'hydrationMl',
              goal: waterGoalMl,
              color: const Color(0xFF3B82F6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroCard(String period) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF020617), Color(0xFF1E293B), Color(0xFF22C55E)],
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.analytics_rounded, color: Colors.white, size: 46),
          const SizedBox(height: 12),
          Text(
            '$period Health Report',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Review your calories, activity, hydration, steps and sleep progress.',
            style: TextStyle(
              color: Colors.white70,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    final tabs = ['Weekly', 'Monthly'];

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = selectedTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedTab = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
                        )
                      : null,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  tabs[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.white : secondaryText,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _healthScoreCard() {
    final score = weeklyHealthScore();

    Color scoreColor = const Color(0xFFEF4444);
    String label = 'Needs improvement';

    if (score >= 80) {
      scoreColor = const Color(0xFF22C55E);
      label = 'Excellent consistency';
    } else if (score >= 60) {
      scoreColor = const Color(0xFFF97316);
      label = 'Good progress';
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Row(
        children: [
          SizedBox(
            width: 94,
            height: 94,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 86,
                  height: 86,
                  child: CircularProgressIndicator(
                    value: progress(score, 100),
                    strokeWidth: 9,
                    backgroundColor: isDark
                        ? const Color(0xFF334155)
                        : const Color(0xFFE5E7EB),
                    valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                  ),
                ),
                Text(
                  '$score%',
                  style: TextStyle(
                    color: primaryText,
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly Health Score',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: scoreColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Based on hydration, calories, sleep, steps and activity.',
                  style: TextStyle(
                    color: secondaryText,
                    height: 1.35,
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

  Widget _userProfileCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFEAFBF0),
                child: Icon(Icons.person_rounded, color: Color(0xFF22C55E)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Report Owner',
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 19,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HealthProfileScreen(),
                    ),
                  );
                  await loadReportData();
                },
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text('Edit'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _profileLine('Name', profileName),
          _profileLine('Email', profileEmail),
          _profileLine('Phone', profilePhone),
          _profileLine('Age / Gender', '$profileAge / $profileGender'),
          _profileLine('Height / Weight', '$profileHeight / $profileWeight'),
          _profileLine('Diet', '$profileDietaryPreference • $profileFoodType'),
          _profileLine('Goal', profileFitnessGoal),
        ],
      ),
    );
  }

  Widget _profileLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: TextStyle(
                color: secondaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: primaryText, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _finalConclusionCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFEAFBF0),
            child: Icon(Icons.fact_check_rounded, color: Color(0xFF22C55E)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              finalWeeklyConclusion(),
              style: TextStyle(
                color: primaryText,
                height: 1.45,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aiSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFEAFBF0),
            child: Icon(Icons.auto_awesome_rounded, color: Color(0xFF22C55E)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              aiReportSummary(),
              style: TextStyle(
                color: primaryText,
                height: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportStatCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        height: 150,
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(isDark ? 0.18 : 0.12),
              child: Icon(icon, color: color),
            ),
            const Spacer(),
            Text(
              value,
              style: TextStyle(
                color: primaryText,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              title,
              style: TextStyle(color: primaryText, fontWeight: FontWeight.w800),
            ),
            Text(
              subtitle,
              style: TextStyle(
                color: secondaryText,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wideProgressCard({
    required IconData icon,
    required String title,
    required String value,
    required String subtitle,
    required double progressValue,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(isDark ? 0.18 : 0.12),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  color: primaryText,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(color: secondaryText, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 12,
              backgroundColor: isDark
                  ? const Color(0xFF334155)
                  : const Color(0xFFE5E7EB),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniChartCard({
    required String title,
    required String field,
    required int goal,
    required Color color,
  }) {
    final keys = activeKeys();
    final labels = selectedTab == 0
        ? ['M', 'T', 'W', 'T', 'F', 'S', 'S']
        : ['1', '5', '10', '15', '20', '25', '30'];

    final values = keys
        .map((key) => progress(historyInt(key, field), goal))
        .toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: cardDecoration(),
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
          const SizedBox(height: 16),
          SizedBox(
            height: 135,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(values.length, (index) {
                if (selectedTab == 1 &&
                    index % 5 != 0 &&
                    index != values.length - 1) {
                  return Expanded(child: Container());
                }

                final barHeight = (values[index].clamp(0.05, 1.0)) * 105;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 450),
                          height: barHeight,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          selectedTab == 0
                              ? labels[index]
                              : (index % 5 == 0 ? labels[index ~/ 5] : ''),
                          style: TextStyle(
                            color: secondaryText,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
