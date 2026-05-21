import 'utils/app_colors.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'auth_screen.dart';
import 'cloud_data_service.dart';
import 'dart:ui';
import 'screens/home_screen.dart';
import 'screens/meals_screen.dart';
import 'screens/planner_screen.dart';
import 'screens/grocery_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/add_custom_meal_screen.dart';
import 'screens/add_hydration_screen.dart';
import 'notification_service.dart';
import 'screens/ai_food_scanner_screen.dart';
import 'widgets/liquid_glass_nav_bar.dart' as liquid;

String userPreference = 'All';
List<String> favoriteMeals = [];
bool isDarkMode = false;
ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

int todayHydrationMl = 0;
String hydrationDate = '';
int todayExtraCalories = 0;
String calorieDate = '';
List<Map<String, dynamic>> todayExtraFoods = [];

Future<void> saveFavorites() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList('favorites', favoriteMeals);
}

Future<void> loadFavorites() async {
  final prefs = await SharedPreferences.getInstance();
  final data = prefs.getStringList('favorites');

  if (data != null) {
    favoriteMeals = data;
  }
}

Future<void> loadPreference() async {
  final prefs = await SharedPreferences.getInstance();
  userPreference = prefs.getString('userPreference') ?? 'All';
}

Future<void> savePreference() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('userPreference', userPreference);
}

Future<void> loadDarkMode() async {
  final prefs = await SharedPreferences.getInstance();
  isDarkMode = prefs.getBool('isDarkMode') ?? false;

  themeNotifier.value = isDarkMode ? ThemeMode.dark : ThemeMode.light;
}

Future<void> saveDarkMode() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('isDarkMode', isDarkMode);
}

String todayKey() {
  final now = DateTime.now();
  return '${now.year}-${now.month}-${now.day}';
}

Future<void> loadHydration() async {
  final prefs = await SharedPreferences.getInstance();

  final savedDate = prefs.getString('hydrationDate') ?? '';
  final today = todayKey();

  if (savedDate == today) {
    todayHydrationMl = prefs.getInt('todayHydrationMl') ?? 0;
    hydrationDate = savedDate;
  } else {
    todayHydrationMl = 0;
    hydrationDate = today;
    await saveHydration();
  }
}

Future<void> saveHydration() async {
  final prefs = await SharedPreferences.getInstance();

  hydrationDate = todayKey();

  await prefs.setString('hydrationDate', hydrationDate);
  await prefs.setInt('todayHydrationMl', todayHydrationMl);
}

Future<void> addHydration(int ml) async {
  todayHydrationMl += ml;

  if (todayHydrationMl > 3000) {
    todayHydrationMl = 3000;
  }

  await saveHydration();
}

Future<void> loadDailyCalories() async {
  final prefs = await SharedPreferences.getInstance();

  final savedDate = prefs.getString('calorieDate') ?? '';
  final today = todayKey();

  if (savedDate == today) {
    todayExtraCalories = prefs.getInt('todayExtraCalories') ?? 0;

    final foodsString = prefs.getString('todayExtraFoods');
    if (foodsString != null) {
      final List decoded = jsonDecode(foodsString);
      todayExtraFoods = decoded
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
  } else {
    todayExtraCalories = 0;
    todayExtraFoods = [];
    calorieDate = today;
    await saveDailyCalories();
  }
}

Future<void> saveDailyCalories() async {
  final prefs = await SharedPreferences.getInstance();

  calorieDate = todayKey();

  await prefs.setString('calorieDate', calorieDate);
  await prefs.setInt('todayExtraCalories', todayExtraCalories);
  await prefs.setString('todayExtraFoods', jsonEncode(todayExtraFoods));
}

Future<void> addExtraFoodCalories({
  required String foodName,
  required int calories,
}) async {
  todayExtraFoods.add({
    'name': foodName,
    'calories': calories,
    'time': DateTime.now().toIso8601String(),
  });

  todayExtraCalories += calories;

  await saveDailyCalories();
}

final List<Map<String, String>> meals = [
  {
    'title': 'Greek Lemon Chicken',
    'subtitle': 'Light chicken meal with potatoes and salad',
    'image': '',
    'category': 'Non-Veg',
    'time': '25',
  },
  {
    'title': 'Moroccan Chicken',
    'subtitle': 'Balanced meal with lentils and vegetables',
    'image': '',
    'category': 'Non-Veg',
    'time': '30',
  },
  {
    'title': 'Steamed Fish with Vegetables',
    'subtitle': 'Simple high-protein meal with greens',
    'image': '',
    'category': 'Non-Veg',
    'time': '20',
  },
  {
    'title': 'Chicken Thai Green Curry',
    'subtitle': 'Healthy curry with rice and vegetables',
    'image': '',
    'category': 'Non-Veg',
    'time': '30',
  },
  {
    'title': 'Roasted Salmon with Broccolini',
    'subtitle': 'Nutritious salmon with roasted greens',
    'image': '',
    'category': 'Non-Veg',
    'time': '25',
  },
  {
    'title': 'Vegetable Pasta',
    'subtitle': 'Light pasta with fresh vegetables',
    'image': '',
    'category': 'Veg',
    'time': '20',
  },
  {
    'title': 'Chicken Meatballs with Pasta',
    'subtitle': 'Protein-rich meal with balanced carbs',
    'image': '',
    'category': 'Non-Veg',
    'time': '35',
  },
  {
    'title': 'Grilled Chicken with Vegetables',
    'subtitle': 'Low-fat grilled meal with greens',
    'image': '',
    'category': 'Non-Veg',
    'time': '25',
  },
  {
    'title': 'Chickpea Curry with Rice',
    'subtitle': 'Plant-based protein rich meal',
    'image': '',
    'category': 'Veg',
    'time': '30',
  },
  {
    'title': 'Dal with Rice and Spinach',
    'subtitle': 'Simple and nutritious comfort meal',
    'image': '',
    'category': 'Veg',
    'time': '30',
  },
  {
    'title': 'Vegetable Soup with Bread',
    'subtitle': 'Light and easy-to-digest meal',
    'image': '',
    'category': 'Veg',
    'time': '20',
  },
  {
    'title': 'Roast Chicken with Vegetables',
    'subtitle': 'Classic healthy Sunday meal',
    'image': '',
    'category': 'Non-Veg',
    'time': '40',
  },
  {
    'title': 'Veg Korma with Rice',
    'subtitle': 'Creamy vegetable curry with mild spices',
    'image': '',
    'category': 'Veg',
    'time': '30',
  },
  {
    'title': 'Paneer with Salad',
    'subtitle': 'High-protein vegetarian meal',
    'image': '',
    'category': 'Veg',
    'time': '15',
  },
  {
    'title': 'Overnight Oats',
    'subtitle': 'Oats, milk, chia seeds, and fruits',
    'image': '',
    'category': 'Veg',
    'time': '5',
    'type': 'Breakfast',
    'calories': '320',
  },
  {
    'title': 'Avocado Toast + Egg',
    'subtitle': 'Whole grain toast with avocado and egg',
    'image': '',
    'category': 'Non-Veg',
    'time': '10',
    'type': 'Breakfast',
    'calories': '340',
  },
  {
    'title': 'Greek Yogurt Bowl',
    'subtitle': 'Greek yogurt with nuts and fruits',
    'image': '',
    'category': 'Veg',
    'time': '5',
    'type': 'Breakfast',
    'calories': '280',
  },
  {
    'title': 'Smoothie Bowl',
    'subtitle': 'Banana, berries, and milk blended smooth',
    'image': '',
    'category': 'Veg',
    'time': '8',
    'type': 'Breakfast',
    'calories': '300',
  },
  {
    'title': 'Peanut Butter Banana Toast',
    'subtitle': 'Toast topped with peanut butter and banana',
    'image': '',
    'category': 'Veg',
    'time': '5',
    'type': 'Breakfast',
    'calories': '350',
  },
  {
    'title': 'Egg Muffins',
    'subtitle': 'Eggs baked with vegetables',
    'image': '',
    'category': 'Non-Veg',
    'time': '20',
    'type': 'Breakfast',
    'calories': '220',
  },
  {
    'title': 'Chia Pudding',
    'subtitle': 'Chia seeds soaked overnight with milk and honey',
    'image': '',
    'category': 'Veg',
    'time': '5',
    'type': 'Breakfast',
    'calories': '260',
  },
  {
    'title': 'Fruit Salad + Nuts',
    'subtitle': 'Mixed fruits with crunchy almonds',
    'image': '',
    'category': 'Veg',
    'time': '5',
    'type': 'Breakfast',
    'calories': '240',
  },
  {
    'title': 'Protein Smoothie',
    'subtitle': 'Protein powder, milk, and banana',
    'image': '',
    'category': 'Veg',
    'time': '5',
    'type': 'Breakfast',
    'calories': '310',
  },
  {
    'title': 'Boiled Eggs + Toast',
    'subtitle': 'Simple boiled eggs with toast',
    'image': '',
    'category': 'Non-Veg',
    'time': '10',
    'type': 'Breakfast',
    'calories': '270',
  },
  {
    'title': 'Vegetable Omelette',
    'subtitle': 'Egg omelette with mixed vegetables',
    'image': '',
    'category': 'Non-Veg',
    'time': '10',
    'type': 'Breakfast',
    'calories': '250',
  },
  {
    'title': 'Upma',
    'subtitle': 'Semolina breakfast cooked with vegetables',
    'image': '',
    'category': 'Veg',
    'time': '15',
    'type': 'Breakfast',
    'calories': '290',
  },
  {
    'title': 'Poha',
    'subtitle': 'Flattened rice with peanuts and spices',
    'image': '',
    'category': 'Veg',
    'time': '15',
    'type': 'Breakfast',
    'calories': '270',
  },
  {
    'title': 'Idli + Sambar',
    'subtitle': 'Steamed rice cakes with lentil soup',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Breakfast',
    'calories': '230',
  },
  {
    'title': 'Paratha + Yogurt',
    'subtitle': 'Whole wheat paratha served with yogurt',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Breakfast',
    'calories': '360',
  },
  {
    'title': 'Chiura + Yogurt',
    'subtitle': 'Beaten rice mixed with yogurt',
    'image': '',
    'category': 'Veg',
    'time': '5',
    'type': 'Breakfast',
    'calories': '220',
  },
  {
    'title': 'Shakshuka',
    'subtitle': 'Eggs cooked in rich tomato sauce',
    'image': '',
    'category': 'Non-Veg',
    'time': '20',
    'type': 'Breakfast',
    'calories': '280',
  },
  {
    'title': 'Breakfast Burrito',
    'subtitle': 'Eggs, beans, and tortilla wrapped together',
    'image': '',
    'category': 'Non-Veg',
    'time': '15',
    'type': 'Breakfast',
    'calories': '390',
  },
  {
    'title': 'Healthy Pancakes',
    'subtitle': 'Healthy pancakes made with oats and eggs',
    'image': '',
    'category': 'Non-Veg',
    'time': '15',
    'type': 'Breakfast',
    'calories': '330',
  },
  {
    'title': 'Quinoa Bowl',
    'subtitle': 'Cooked quinoa with fruits and toppings',
    'image': '',
    'category': 'Veg',
    'time': '15',
    'type': 'Breakfast',
    'calories': '310',
  },
  {
    'title': 'Tofu Scramble',
    'subtitle': 'Tofu cooked with vegetables and spices',
    'image': '',
    'category': 'Veg',
    'time': '12',
    'type': 'Breakfast',
    'calories': '230',
  },
  {
    'title': 'Granola + Milk',
    'subtitle': 'Crunchy granola served with milk',
    'image': '',
    'category': 'Veg',
    'time': '3',
    'type': 'Breakfast',
    'calories': '300',
  },
  {
    'title': 'Apple Cinnamon Oats',
    'subtitle': 'Warm oats with apple and cinnamon',
    'image': '',
    'category': 'Veg',
    'time': '10',
    'type': 'Breakfast',
    'calories': '290',
  },
  {
    'title': 'Muesli',
    'subtitle': 'Muesli mixed with milk and nuts',
    'image': '',
    'category': 'Veg',
    'time': '3',
    'type': 'Breakfast',
    'calories': '280',
  },
  {
    'title': 'Rice + Egg',
    'subtitle': 'Simple rice breakfast with egg',
    'image': '',
    'category': 'Non-Veg',
    'time': '12',
    'type': 'Breakfast',
    'calories': '320',
  },
  {
    'title': 'Bagel + Cream Cheese',
    'subtitle': 'Quick bagel with cream cheese spread',
    'image': '',
    'category': 'Veg',
    'time': '5',
    'type': 'Breakfast',
    'calories': '340',
  },
  {
    'title': 'Breakfast Wrap',
    'subtitle': 'Egg and vegetables wrapped together',
    'image': '',
    'category': 'Non-Veg',
    'time': '10',
    'type': 'Breakfast',
    'calories': '320',
  },
  {
    'title': 'Cottage Cheese Bowl',
    'subtitle': 'Cottage cheese served with fruits',
    'image': '',
    'category': 'Veg',
    'time': '5',
    'type': 'Breakfast',
    'calories': '250',
  },
  {
    'title': 'Banana Oat Smoothie',
    'subtitle': 'Banana, oats, and milk blended smooth',
    'image': '',
    'category': 'Veg',
    'time': '5',
    'type': 'Breakfast',
    'calories': '290',
  },
  {
    'title': 'Spinach Egg Toast',
    'subtitle': 'Toast topped with spinach and egg',
    'image': '',
    'category': 'Non-Veg',
    'time': '10',
    'type': 'Breakfast',
    'calories': '300',
  },
  // -------- LUNCH --------
  {
    'title': 'Buddha Bowl',
    'subtitle': 'Quinoa, chickpeas, and mixed veggies',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Lunch',
  },
  {
    'title': 'Mediterranean Quinoa Bowl',
    'subtitle': 'Healthy Greek-style quinoa meal',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Lunch',
  },
  {
    'title': 'Falafel Wrap',
    'subtitle': 'Middle Eastern wrap with falafel',
    'image': '',
    'category': 'Veg',
    'time': '15',
    'type': 'Lunch',
  },
  {
    'title': 'Chicken Teriyaki + Brown Rice',
    'subtitle': 'Balanced Japanese meal',
    'image': '',
    'category': 'Non-Veg',
    'time': '25',
    'type': 'Lunch',
  },
  {
    'title': 'Veggie Soba Noodles',
    'subtitle': 'Light Japanese noodle dish',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Lunch',
  },
  {
    'title': 'Vietnamese Spring Rolls',
    'subtitle': 'Fresh and healthy rice paper rolls',
    'image': '',
    'category': 'Veg',
    'time': '15',
    'type': 'Lunch',
  },
  {
    'title': 'Pho (Light Broth)',
    'subtitle': 'Healthy Vietnamese soup',
    'image': '',
    'category': 'Non-Veg',
    'time': '25',
    'type': 'Lunch',
  },
  {
    'title': 'Chickpea Shawarma Wrap',
    'subtitle': 'Middle Eastern plant-based wrap',
    'image': '',
    'category': 'Veg',
    'time': '15',
    'type': 'Lunch',
  },
  {
    'title': 'Tuna Salad Bowl',
    'subtitle': 'High-protein light lunch',
    'image': '',
    'category': 'Non-Veg',
    'time': '10',
    'type': 'Lunch',
  },
  {
    'title': 'Chicken & Veggie Wrap',
    'subtitle': 'Quick protein-rich wrap',
    'image': '',
    'category': 'Non-Veg',
    'time': '15',
    'type': 'Lunch',
  },
  {
    'title': 'Lentil Soup + Bread',
    'subtitle': 'Warm and nutritious meal',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Lunch',
  },
  {
    'title': 'Mason Jar Salad',
    'subtitle': 'Meal prep healthy salad',
    'image': '',
    'category': 'Veg',
    'time': '10',
    'type': 'Lunch',
  },
  {
    'title': 'Peanut Noodles',
    'subtitle': 'Plant-based protein noodles',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Lunch',
  },
  {
    'title': 'Tofu Stir Fry',
    'subtitle': 'Chinese-style healthy tofu meal',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Lunch',
  },
  {
    'title': 'Black Bean Burrito Bowl',
    'subtitle': 'Mexican plant-based bowl',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Lunch',
  },
  {
    'title': 'Dal + Brown Rice + Spinach',
    'subtitle': 'Healthy Nepali meal',
    'image': '',
    'category': 'Veg',
    'time': '25',
    'type': 'Lunch',
  },
  {
    'title': 'Chana Masala + Roti',
    'subtitle': 'Protein-rich Indian meal',
    'image': '',
    'category': 'Veg',
    'time': '25',
    'type': 'Lunch',
  },
  {
    'title': 'Vegetable Chowmein',
    'subtitle': 'Healthy Nepali-style noodles',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Lunch',
  },

  // -------- DINNER --------
  {
    'title': 'Grilled Salmon + Veggies',
    'subtitle': 'Healthy omega-3 rich dinner',
    'image': '',
    'category': 'Non-Veg',
    'time': '25',
    'type': 'Dinner',
  },
  {
    'title': 'Mediterranean Chicken + Salad',
    'subtitle': 'Light grilled chicken meal',
    'image': '',
    'category': 'Non-Veg',
    'time': '20',
    'type': 'Dinner',
  },
  {
    'title': 'Vegetable Stir Fry + Tofu',
    'subtitle': 'Light Chinese-style dinner',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Dinner',
  },
  {
    'title': 'Thai Green Curry',
    'subtitle': 'Light coconut curry meal',
    'image': '',
    'category': 'Non-Veg',
    'time': '25',
    'type': 'Dinner',
  },
  {
    'title': 'Whole Wheat Pasta',
    'subtitle': 'Italian healthy pasta',
    'image': '',
    'category': 'Veg',
    'time': '20',
    'type': 'Dinner',
  },
  {
    'title': 'Greek Salad + Fish',
    'subtitle': 'Light Mediterranean dinner',
    'image': '',
    'category': 'Non-Veg',
    'time': '20',
    'type': 'Dinner',
  },
  {
    'title': 'Bibimbap',
    'subtitle': 'Balanced Korean bowl meal',
    'image': '',
    'category': 'Non-Veg',
    'time': '25',
    'type': 'Dinner',
  },
  {
    'title': 'Vegetable Paella',
    'subtitle': 'Spanish healthy rice dish',
    'image': '',
    'category': 'Veg',
    'time': '30',
    'type': 'Dinner',
  },
  {
    'title': 'Zucchini Noodles + Pesto',
    'subtitle': 'Low-calorie dinner option',
    'image': '',
    'category': 'Veg',
    'time': '15',
    'type': 'Dinner',
  },
  {
    'title': 'Cauliflower Rice + Chicken',
    'subtitle': 'Low-carb high protein meal',
    'image': '',
    'category': 'Non-Veg',
    'time': '20',
    'type': 'Dinner',
  },
  {
    'title': 'Vegetable Soup',
    'subtitle': 'Light and easy digestion meal',
    'image': '',
    'category': 'Veg',
    'time': '15',
    'type': 'Dinner',
  },
  {
    'title': 'Egg White Omelette',
    'subtitle': 'High protein low calorie',
    'image': '',
    'category': 'Non-Veg',
    'time': '10',
    'type': 'Dinner',
  },
  {
    'title': 'Chickpea Curry + Brown Rice',
    'subtitle': 'Plant-based dinner meal',
    'image': '',
    'category': 'Veg',
    'time': '25',
    'type': 'Dinner',
  },
  {
    'title': 'Grilled Paneer + Salad',
    'subtitle': 'Protein-rich vegetarian dinner',
    'image': '',
    'category': 'Veg',
    'time': '15',
    'type': 'Dinner',
  },
  {
    'title': 'Vegetable Khichdi',
    'subtitle': 'Light comfort dinner',
    'image': '',
    'category': 'Veg',
    'time': '25',
    'type': 'Dinner',
  },
  {
    'title': 'Light Chicken Curry + Rice',
    'subtitle': 'Balanced South Asian meal',
    'image': '',
    'category': 'Non-Veg',
    'time': '30',
    'type': 'Dinner',
  },
  {
    'title': 'Grilled Tandoori Chicken',
    'subtitle': 'Healthy Indian grilled dish',
    'image': '',
    'category': 'Non-Veg',
    'time': '25',
    'type': 'Dinner',
  },
  {
    'title': 'Fish Curry (Low Oil)',
    'subtitle': 'Light Nepali-style fish curry',
    'image': '',
    'category': 'Non-Veg',
    'time': '30',
    'type': 'Dinner',
  },
  {
    'title': 'One-pot Vegetable Soup',
    'subtitle': 'Quick busy-day dinner',
    'image': '',
    'category': 'Veg',
    'time': '15',
    'type': 'Dinner',
  },
  {
    'title': 'Quinoa + Egg + Avocado Bowl',
    'subtitle': 'Balanced protein-rich dinner',
    'image': '',
    'category': 'Non-Veg',
    'time': '15',
    'type': 'Dinner',
  },
];
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await loadMeals();
  await loadWeeklyPlan();
  await loadFavorites();
  await loadPreference();
  await loadDarkMode();
  await saveMeals();
  await savePreference();
  await saveFavorites();
  await saveWeeklyPlan();
  await loadHydration();
  await loadDailyCalories();
  runApp(const QuickBitesApp());
}

List<Map<String, dynamic>> plannedMeals = [];
Future<void> saveMeals() async {
  final prefs = await SharedPreferences.getInstance();
  final String encodedData = jsonEncode(plannedMeals);
  await prefs.setString('plannedMeals', encodedData);
}

Future<void> saveWeeklyPlan() async {
  final prefs = await SharedPreferences.getInstance();
  final String encodedData = jsonEncode(weeklyPlan);
  await prefs.setString('weeklyPlan', encodedData);
}

Future<void> loadMeals() async {
  final prefs = await SharedPreferences.getInstance();
  final String? data = prefs.getString('plannedMeals');

  if (data != null) {
    final List decoded = jsonDecode(data);
    plannedMeals = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
  }
}

Future<void> loadWeeklyPlan() async {
  final prefs = await SharedPreferences.getInstance();
  final String? data = prefs.getString('weeklyPlan');

  if (data != null) {
    final decoded = jsonDecode(data) as Map<String, dynamic>;

    weeklyPlan = decoded.map((day, mealsByType) {
      final typedMeals = (mealsByType as Map<String, dynamic>).map(
        (mealType, mealData) =>
            MapEntry(mealType, Map<String, String>.from(mealData as Map)),
      );

      return MapEntry(day, typedMeals);
    });
  }
}

Future<void> saveAllUserDataToCloud() async {
  await cloudDataService.saveUserAppData(
    plannedMeals: plannedMeals,
    favoriteMeals: favoriteMeals,
    weeklyPlan: weeklyPlan,
    userPreference: userPreference,
  );
}

Future<void> loadAllUserDataFromCloud() async {
  final data = await cloudDataService.loadUserAppData();

  if (data == null) return;

  plannedMeals = List<Map<String, dynamic>>.from(
    (data['plannedMeals'] ?? []).map((e) => Map<String, dynamic>.from(e)),
  );

  favoriteMeals = List<String>.from(data['favoriteMeals'] ?? []);

  userPreference = data['userPreference'] ?? 'All';

  final weeklyData = data['weeklyPlan'];
  if (weeklyData != null) {
    weeklyPlan = Map<String, Map<String, Map<String, String>>>.from(
      (weeklyData as Map).map(
        (day, mealsByType) => MapEntry(
          day.toString(),
          Map<String, Map<String, String>>.from(
            (mealsByType as Map).map(
              (mealType, mealData) => MapEntry(
                mealType.toString(),
                Map<String, String>.from(mealData as Map),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void resetAppData() {
  plannedMeals = [];
  favoriteMeals = [];
  userPreference = 'All';

  weeklyPlan = {
    'Monday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
    'Tuesday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
    'Wednesday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
    'Thursday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
    'Friday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
    'Saturday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
    'Sunday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
  };
}

final CloudDataService cloudDataService = CloudDataService();
Map<String, Map<String, Map<String, String>>> weeklyPlan = {
  'Monday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
  'Tuesday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
  'Wednesday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
  'Thursday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
  'Friday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
  'Saturday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
  'Sunday': {'Breakfast': {}, 'Lunch': {}, 'Dinner': {}},
};
Map<String, List<String>> mealIngredients = {
  'Greek Lemon Chicken': [
    'Chicken breasts',
    'Potatoes',
    'Lemon',
    'Cucumber',
    'Tomato',
    'Olive oil',
    'Salt',
    'Pepper',
  ],
  'Moroccan Chicken': [
    'Chicken thighs',
    'Lentils',
    'Carrot',
    'Zucchini',
    'Onion',
    'Moroccan spice mix',
    'Olive oil',
  ],
  'Steamed Fish with Vegetables': [
    'Fish fillets',
    'Broccoli',
    'Carrot',
    'Zucchini',
    'Salt',
    'Pepper',
    'Lemon juice',
  ],
  'Chicken Thai Green Curry': [
    'Chicken breasts',
    'Rice',
    'Coconut milk',
    'Capsicum',
    'Green beans',
    'Thai green curry paste',
  ],
  'Roasted Salmon with Broccolini': [
    'Salmon fillets',
    'Broccolini',
    'Sweet potato',
    'Olive oil',
    'Salt',
    'Pepper',
    'Lemon',
  ],
  'Vegetable Pasta': [
    'Pasta',
    'Zucchini',
    'Carrot',
    'Capsicum',
    'Garlic',
    'Olive oil',
    'Salt',
    'Pepper',
  ],
  'Chicken Meatballs with Pasta': [
    'Chicken mince',
    'Pasta',
    'Egg',
    'Breadcrumbs',
    'Tomato sauce',
    'Salt',
    'Pepper',
  ],
  'Grilled Chicken with Vegetables': [
    'Chicken breasts',
    'Capsicum',
    'Zucchini',
    'Carrot',
    'Olive oil',
    'Salt',
    'Pepper',
  ],
  'Chickpea Curry with Rice': [
    'Chickpeas',
    'Onion',
    'Tomato',
    'Coconut milk',
    'Rice',
    'Curry powder',
  ],
  'Dal with Rice and Spinach': [
    'Lentils',
    'Rice',
    'Spinach',
    'Onion',
    'Garlic',
    'Turmeric',
    'Salt',
  ],
  'Vegetable Soup with Bread': [
    'Carrot',
    'Potato',
    'Zucchini',
    'Onion',
    'Vegetable stock',
    'Bread',
  ],
  'Roast Chicken with Vegetables': [
    'Chicken portions',
    'Potatoes',
    'Carrot',
    'Onion',
    'Zucchini',
    'Olive oil',
    'Salt',
    'Pepper',
  ],
  'Veg Korma with Rice': [
    'Potato',
    'Carrot',
    'Peas',
    'Yogurt or coconut milk',
    'Onion',
    'Rice',
    'Korma paste',
  ],
  'Paneer with Salad': [
    'Paneer',
    'Cucumber',
    'Tomato',
    'Lettuce',
    'Olive oil',
    'Salt',
    'Pepper',
  ],
};
Map<String, String> mealCategories = {
  'Greek Lemon Chicken': 'Non-Veg',
  'Moroccan Chicken': 'Non-Veg',
  'Steamed Fish with Vegetables': 'Non-Veg',
  'Chicken Thai Green Curry': 'Non-Veg',
  'Roasted Salmon with Broccolini': 'Non-Veg',
  'Vegetable Pasta': 'Veg',
  'Chicken Meatballs with Pasta': 'Non-Veg',
  'Grilled Chicken with Vegetables': 'Non-Veg',
  'Chickpea Curry with Rice': 'Veg',
  'Dal with Rice and Spinach': 'Veg',
  'Vegetable Soup with Bread': 'Veg',
  'Roast Chicken with Vegetables': 'Non-Veg',
  'Veg Korma with Rice': 'Veg',
  'Paneer with Salad': 'Veg',
};

BoxDecoration glassCardDecoration() {
  return BoxDecoration(
    color: Colors.white.withOpacity(0.72),
    borderRadius: BorderRadius.circular(24),
    border: Border.all(color: Colors.white.withOpacity(0.35)),
    boxShadow: const [
      BoxShadow(
        color: Color(0x14000000),
        blurRadius: 18,
        offset: Offset(0, 10),
      ),
    ],
  );
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.70),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withOpacity(0.35)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 18,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class AppLoadingLogo extends StatelessWidget {
  const AppLoadingLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF020617), Color(0xFF1E293B), Color(0xFF22C55E)],
          ),
        ),
        child: Center(
          child: Image.asset(
            'assets/images/logo.png',
            height: 170,
            errorBuilder: (_, __, ___) {
              return const CircularProgressIndicator(color: Colors.white);
            },
          ),
        ),
      ),
    );
  }
}

class AppSplashScreen extends StatefulWidget {
  final Widget nextScreen;

  const AppSplashScreen({super.key, required this.nextScreen});

  @override
  State<AppSplashScreen> createState() => _AppSplashScreenState();
}

class _AppSplashScreenState extends State<AppSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.86,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted) return;

      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => widget.nextScreen));
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF020617), Color(0xFF1E293B), Color(0xFF22C55E)],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Image.asset(
                'assets/images/logo.png',
                height: 190,
                errorBuilder: (_, __, ___) {
                  return const Icon(
                    Icons.restaurant_menu_rounded,
                    color: Colors.white,
                    size: 96,
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class QuickBitesApp extends StatelessWidget {
  const QuickBitesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentThemeMode, child) {
        return MaterialApp(
          title: 'QuickBites',
          debugShowCheckedModeBanner: false,

          theme: ThemeData(
            useMaterial3: true,
            fontFamily: 'sans',
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: AppColors.softBackground,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              centerTitle: false,
              surfaceTintColor: Colors.transparent,
            ),
          ),

          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            cardColor: const Color(0xFF1E293B),
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              brightness: Brightness.dark,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.transparent,
              elevation: 0,
              centerTitle: false,
              surfaceTintColor: Colors.transparent,
            ),
          ),

          themeMode: currentThemeMode,

          home: StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const AppLoadingLogo();
              }

              if (snapshot.hasData) {
                return FutureBuilder(
                  future: loadAllUserDataFromCloud(),
                  builder: (context, cloudSnapshot) {
                    if (cloudSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const AppLoadingLogo();
                    }

                    return const MainNavigationScreen();
                  },
                );
              }

              resetAppData();
              return AuthScreen();
            },
          ),
        );
      },
    );
  }
}

class QuickActionsSheet extends StatelessWidget {
  const QuickActionsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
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
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const Text(
              'Quick Add',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),

            const SizedBox(height: 12),

            buildActionTile(
              icon: Icons.restaurant_rounded,
              color: Colors.orange,
              title: 'Add Custom Meal',
              subtitle: 'Add your own food or meal',
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddCustomMealScreen(),
                  ),
                );
              },
            ),

            buildActionTile(
              icon: Icons.water_drop_rounded,
              color: Colors.blue,
              title: 'Add Hydration',
              subtitle: 'Track water you drink',
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddHydrationScreen()),
                );
              },
            ),

            buildActionTile(
              icon: Icons.camera_alt_rounded,
              color: Colors.green,
              title: 'Scan Food with AI',
              subtitle: 'Estimate calories and nutrition',
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AiFoodScannerScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget buildActionTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int selectedIndex = 0;

  final List<Widget> screens = const [
    HomeScreen(),
    MealsScreen(),
    PlannerScreen(),
    GroceryScreen(),
    FavoritesScreen(),
    ProfileScreen(),
  ];

  final List<IconData> icons = const [
    Icons.home_rounded,
    Icons.restaurant_menu_rounded,
    Icons.calendar_month_rounded,
    Icons.shopping_bag_rounded,
    Icons.favorite_rounded,
    Icons.person_rounded,
  ];

  final List<String> labels = const [
    'Home',
    'Meals',
    'Planner',
    'Grocery',
    'Favorites',
    'Profile',
  ];
  Widget _navItem(int index) {
    final isSelected = selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedIndex = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: isSelected
                ? const LinearGradient(
                    colors: [Color(0xFF9BFF8A), Color(0xFF47D16C)],
                  )
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icons[index],
                color: isSelected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(height: 4),
              Text(
                labels[index],
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: screens[selectedIndex],
      bottomNavigationBar: liquid.LiquidGlassNavBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        onCenterTap: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            builder: (_) => const QuickActionsSheet(),
          );
        },
        items: const [
          liquid.LiquidGlassNavItem(icon: Icons.home_rounded, label: 'Home'),
          liquid.LiquidGlassNavItem(
            icon: Icons.restaurant_menu_rounded,
            label: 'Meals',
          ),
          liquid.LiquidGlassNavItem(
            icon: Icons.calendar_month_rounded,
            label: 'Planner',
          ),
          liquid.LiquidGlassNavItem(
            icon: Icons.shopping_bag_rounded,
            label: 'Grocery',
          ),
          liquid.LiquidGlassNavItem(
            icon: Icons.favorite_rounded,
            label: 'Favorites',
          ),
          liquid.LiquidGlassNavItem(
            icon: Icons.person_rounded,
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

Widget infoPill(IconData icon, String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: color.withOpacity(0.10),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    ),
  );
}
