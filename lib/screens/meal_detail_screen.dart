import 'package:flutter/material.dart';

import '../main.dart';

class MealDetailScreen extends StatefulWidget {
  final String title;
  final String imageUrl;

  const MealDetailScreen({
    super.key,
    required this.title,
    required this.imageUrl,
  });

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  Map<String, dynamic> getMealDetails(String title) {
    final meals = {
      'Greek Lemon Chicken': {
        'description':
            'A light and fresh chicken dish served with potatoes and salad.',
        'time': '25 mins',
        'calories': '420 kcal',
        'ingredients': [
          '2 chicken breasts',
          '2 potatoes',
          '1 lemon',
          '1 cucumber',
          '1 tomato',
          'Olive oil',
          'Salt and pepper',
        ],
        'steps': [
          'Season the chicken with lemon, salt, pepper, and olive oil.',
          'Bake or pan-cook the chicken until fully cooked.',
          'Boil or roast the potatoes.',
          'Prepare a simple salad with cucumber and tomato.',
          'Serve chicken with potatoes and salad.',
        ],
      },
      'Moroccan Chicken': {
        'description':
            'A warm and balanced chicken meal with lentils and vegetables.',
        'time': '30 mins',
        'calories': '450 kcal',
        'ingredients': [
          '2 chicken thighs',
          '1 cup cooked lentils',
          '1 carrot',
          '1 zucchini',
          '1 onion',
          'Moroccan spice mix',
          'Olive oil',
        ],
        'steps': [
          'Season chicken with Moroccan spices.',
          'Cook chicken in a pan until golden and cooked through.',
          'Sauté onion, carrot, and zucchini.',
          'Add cooked lentils and mix well.',
          'Serve the chicken over the lentil and vegetable mix.',
        ],
      },
      'Steamed Fish with Vegetables': {
        'description':
            'A simple high-protein meal with fish and fresh vegetables.',
        'time': '20 mins',
        'calories': '350 kcal',
        'ingredients': [
          '2 fish fillets',
          '1 cup broccoli',
          '1 carrot',
          '1 zucchini',
          'Salt',
          'Pepper',
          'Lemon juice',
        ],
        'steps': [
          'Season the fish with salt, pepper, and lemon juice.',
          'Steam the fish for 8–10 minutes.',
          'Steam broccoli, carrot, and zucchini until tender.',
          'Serve the fish with the vegetables.',
        ],
      },
      'Chicken Thai Green Curry': {
        'description':
            'A mildly spiced curry with chicken, vegetables, and rice.',
        'time': '30 mins',
        'calories': '480 kcal',
        'ingredients': [
          '2 chicken breasts',
          '1 cup cooked rice',
          '1/2 cup coconut milk',
          '1 capsicum',
          '1 cup green beans',
          'Thai green curry paste',
        ],
        'steps': [
          'Cook chicken pieces in a pan.',
          'Add curry paste and stir well.',
          'Add coconut milk and vegetables.',
          'Simmer until vegetables are soft.',
          'Serve with cooked rice.',
        ],
      },
      'Roasted Salmon with Broccolini': {
        'description': 'A nutritious salmon meal served with broccolini.',
        'time': '25 mins',
        'calories': '430 kcal',
        'ingredients': [
          '2 salmon fillets',
          '1 bunch broccolini',
          '1 sweet potato',
          'Olive oil',
          'Salt',
          'Pepper',
          'Lemon',
        ],
        'steps': [
          'Season salmon with olive oil, salt, pepper, and lemon.',
          'Roast salmon in the oven for 15 minutes.',
          'Roast sweet potato separately until soft.',
          'Steam or sauté broccolini.',
          'Serve together.',
        ],
      },
      'Vegetable Pasta': {
        'description':
            'A light pasta dish with fresh vegetables, ideal for a quick dinner.',
        'time': '20 mins',
        'calories': '390 kcal',
        'ingredients': [
          '200g pasta',
          '1 zucchini',
          '1 carrot',
          '1 capsicum',
          '2 garlic cloves',
          'Olive oil',
          'Salt and pepper',
        ],
        'steps': [
          'Cook the pasta and drain it.',
          'Sauté garlic and chopped vegetables.',
          'Add cooked pasta to the pan.',
          'Season and toss well before serving.',
        ],
      },
      'Chicken Meatballs with Pasta': {
        'description':
            'A protein-rich pasta meal with tender chicken meatballs.',
        'time': '35 mins',
        'calories': '510 kcal',
        'ingredients': [
          '300g chicken mince',
          '200g pasta',
          '1 egg',
          '2 tbsp breadcrumbs',
          '1 cup tomato sauce',
          'Salt and pepper',
        ],
        'steps': [
          'Mix chicken mince, egg, breadcrumbs, salt, and pepper.',
          'Shape into meatballs and cook in a pan.',
          'Cook pasta separately.',
          'Add tomato sauce to the meatballs.',
          'Serve over pasta.',
        ],
      },
      'Grilled Chicken with Vegetables': {
        'description':
            'A low-fat grilled chicken dish with colourful vegetables.',
        'time': '25 mins',
        'calories': '400 kcal',
        'ingredients': [
          '2 chicken breasts',
          '1 capsicum',
          '1 zucchini',
          '1 carrot',
          'Olive oil',
          'Salt',
          'Pepper',
        ],
        'steps': [
          'Season the chicken.',
          'Grill or pan-cook until fully cooked.',
          'Sauté or roast the vegetables.',
          'Serve the grilled chicken with vegetables.',
        ],
      },
      'Chickpea Curry with Rice': {
        'description': 'A healthy plant-based curry rich in fibre and protein.',
        'time': '30 mins',
        'calories': '440 kcal',
        'ingredients': [
          '1 can chickpeas',
          '1 onion',
          '1 tomato',
          '1/2 cup coconut milk',
          '1 cup cooked rice',
          'Curry powder',
        ],
        'steps': [
          'Sauté onion and tomato.',
          'Add curry powder and chickpeas.',
          'Pour in coconut milk and simmer.',
          'Serve with rice.',
        ],
      },
      'Dal with Rice and Spinach': {
        'description': 'A comforting lentil meal served with rice and spinach.',
        'time': '30 mins',
        'calories': '410 kcal',
        'ingredients': [
          '1 cup lentils',
          '1 cup cooked rice',
          '1 cup spinach',
          '1 onion',
          '2 garlic cloves',
          'Turmeric',
          'Salt',
        ],
        'steps': [
          'Boil lentils until soft.',
          'Sauté onion and garlic with turmeric.',
          'Add lentils and mix well.',
          'Cook spinach separately or add at the end.',
          'Serve with rice.',
        ],
      },
      'Vegetable Soup with Bread': {
        'description':
            'A light and easy-to-digest meal that is warm and satisfying.',
        'time': '20 mins',
        'calories': '280 kcal',
        'ingredients': [
          '1 carrot',
          '1 potato',
          '1 zucchini',
          '1 onion',
          '2 cups vegetable stock',
          '2 bread slices',
        ],
        'steps': [
          'Chop all vegetables.',
          'Boil them in vegetable stock until soft.',
          'Blend lightly or keep chunky.',
          'Serve hot with bread.',
        ],
      },
      'Roast Chicken with Vegetables': {
        'description': 'A classic roast meal with chicken and vegetables.',
        'time': '40 mins',
        'calories': '470 kcal',
        'ingredients': [
          '2 chicken portions',
          '2 potatoes',
          '1 carrot',
          '1 onion',
          '1 zucchini',
          'Olive oil',
          'Salt and pepper',
        ],
        'steps': [
          'Season chicken and vegetables.',
          'Place on a baking tray.',
          'Roast until chicken is cooked and vegetables are tender.',
          'Serve warm.',
        ],
      },
      'Veg Korma with Rice': {
        'description':
            'A creamy vegetable curry with mild spices served with rice.',
        'time': '30 mins',
        'calories': '430 kcal',
        'ingredients': [
          '1 potato',
          '1 carrot',
          '1/2 cup peas',
          '1/2 cup yogurt or coconut milk',
          '1 onion',
          '1 cup cooked rice',
          'Korma paste',
        ],
        'steps': [
          'Cook onion in a pan.',
          'Add vegetables and korma paste.',
          'Add yogurt or coconut milk.',
          'Simmer until vegetables are soft.',
          'Serve with rice.',
        ],
      },
      'Paneer with Salad': {
        'description':
            'A high-protein vegetarian dish with paneer and a fresh salad.',
        'time': '15 mins',
        'calories': '360 kcal',
        'ingredients': [
          '200g paneer',
          '1 cucumber',
          '1 tomato',
          'Lettuce',
          'Olive oil',
          'Salt',
          'Pepper',
        ],
        'steps': [
          'Pan-fry paneer lightly.',
          'Prepare salad with cucumber, tomato, and lettuce.',
          'Season with olive oil, salt, and pepper.',
          'Serve paneer with fresh salad.',
        ],
      },
    };

    return meals[title] ??
        {
          'description': 'Healthy and easy meal for busy people.',
          'time': '25 mins',
          'calories': '400 kcal',
          'ingredients': ['Fresh ingredients'],
          'steps': ['Cook and enjoy'],
        };
  }

  @override
  Widget build(BuildContext context) {
    final details = getMealDetails(widget.title);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Colors.grey[300],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: widget.imageUrl.isNotEmpty
                    ? Image.network(
                        widget.imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: 200,
                      )
                    : Container(
                        height: 200,
                        width: double.infinity,
                        color: Colors.grey[300],
                        child: const Icon(
                          Icons.fastfood,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              details['description'],
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                infoCard(Icons.timer, 'Cook Time', details['time']),
                const SizedBox(width: 12),
                infoCard(
                  Icons.local_fire_department,
                  'Calories',
                  details['calories'],
                ),
              ],
            ),
            const SizedBox(height: 25),
            const Text(
              'Ingredients',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(
                    favoriteMeals.contains(widget.title)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: Colors.red,
                  ),
                  onPressed: () async {
                    if (favoriteMeals.contains(widget.title)) {
                      favoriteMeals.remove(widget.title);
                    } else {
                      favoriteMeals.add(widget.title);
                    }

                    await saveFavorites();
                    (context as Element).markNeedsBuild();
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...List.generate(
              (details['ingredients'] as List).length,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('• ${details['ingredients'][index]}'),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Recipe Steps',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...List.generate(
              (details['steps'] as List).length,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('${index + 1}. ${details['steps'][index]}'),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(
                    favoriteMeals.contains(widget.title)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: Colors.red,
                  ),
                  onPressed: () async {
                    setState(() {
                      if (favoriteMeals.contains(widget.title)) {
                        favoriteMeals.remove(widget.title);
                      } else {
                        favoriteMeals.add(widget.title);
                      }
                    });

                    await saveFavorites();
                  },
                ),
              ],
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onPressed: () async {
                  final alreadyAdded = plannedMeals.any(
                    (meal) => meal['title'] == widget.title,
                  );

                  if (!alreadyAdded) {
                    plannedMeals.add({
                      'title': widget.title,
                      'image': widget.imageUrl,
                      'ingredients': mealIngredients[widget.title] ?? [],
                    });

                    await saveMeals();
                    await saveAllUserDataToCloud();

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$widget.title added to Meal Plan'),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '$widget.title is already in your Meal Plan',
                        ),
                      ),
                    );
                  }
                },
                child: const Text(
                  'Add to Meal Plan',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget infoCard(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF2E7D32)),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
