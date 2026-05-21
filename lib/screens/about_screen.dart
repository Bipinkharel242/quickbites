import 'package:flutter/material.dart';
import 'dart:async';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final PageController _foodController = PageController(viewportFraction: 0.82);
  int _foodIndex = 0;
  late final Timer _foodTimer;

  @override
  void initState() {
    super.initState();

    _foodTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_foodController.hasClients) return;

      _foodIndex = (_foodIndex + 1) % mealGallery.length;

      _foodController.animateToPage(
        _foodIndex,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _foodTimer.cancel();
    _foodController.dispose();
    super.dispose();
  }

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  Color _pageBg(BuildContext context) =>
      _isDark(context) ? const Color(0xFF0F172A) : const Color(0xFFF4F7FB);

  Color _cardBg(BuildContext context) =>
      _isDark(context) ? const Color(0xFF1E293B) : Colors.white;

  Color _softBg(BuildContext context) =>
      _isDark(context) ? const Color(0xFF111827) : const Color(0xFFF8FAFC);

  Color _primaryText(BuildContext context) =>
      _isDark(context) ? const Color(0xFFF8FAFC) : const Color(0xFF111827);

  Color _secondaryText(BuildContext context) =>
      _isDark(context) ? const Color(0xFFCBD5E1) : const Color(0xFF6B7280);

  Color _borderColor(BuildContext context) =>
      _isDark(context) ? const Color(0xFF334155) : const Color(0xFFE5E7EB);

  BoxDecoration _cardDecoration(BuildContext context, {double radius = 26}) {
    return BoxDecoration(
      color: _cardBg(context),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _borderColor(context).withOpacity(0.75)),
      boxShadow: [
        BoxShadow(
          color: _isDark(context)
              ? const Color(0x66000000)
              : const Color(0x12000000),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  final List<Map<String, String>> chefs = const [
    {
      'image': 'assets/images/Chef_Avi.jpeg',
      'name': 'Chef Avinash Thapa',
      'position': 'Head Chef',
      'experience': '18 years experience',
      'workplace': 'Pathways Cronulla Pines',
      'speciality': 'Healthy Menu Planning',
      'detail':
          'Leads the menu planning vision with strong experience in practical, nutritious and balanced meals for everyday users.',
      'quote':
          'QuickBites makes healthy meal planning simple for busy people without making food boring.',
    },
    {
      'image': 'assets/images/Chef_Rup.jpeg',
      'name': 'Chef Rupesh Shrestha',
      'position': 'Sous Chef',
      'experience': '9 years experience',
      'workplace': 'Pathways Cronulla Pines',
      'speciality': 'Home-style Balanced Meals',
      'detail':
          'Contributed cooking methods, ingredient ideas and realistic home-style meal suggestions for the app.',
      'quote':
          'Good food should be easy to prepare, balanced and enjoyable every day.',
    },
    {
      'image': 'assets/images/rxn.jpeg',
      'name': 'Chef Raxon Maharjan',
      'position': 'Chef',
      'experience': '17 years experience',
      'workplace': 'Pathways Cronulla Pines',
      'speciality': 'Cooking Methods',
      'detail':
          'Supported dish development with strong kitchen experience, practical preparation methods and flavour balance.',
      'quote':
          'A meal plan works best when it is realistic, tasty and easy to follow.',
    },
    {
      'image': 'assets/images/Anj.jpeg',
      'name': 'Chef Angelica',
      'position': 'Chef',
      'experience': '11 years experience',
      'workplace': 'Pathways Cronulla Pines',
      'speciality': 'Nutrition-focused Recipes',
      'detail':
          'Helped shape the menu with balanced recipe ideas, ingredient selection and nutrition-focused cooking methods.',
      'quote': 'Healthy food should still look beautiful and feel satisfying.',
    },
    {
      'image': 'assets/images/Bip.jpeg',
      'name': 'Chef Bipin Kharel',
      'position': 'Chef / App Creator',
      'experience': '4 years experience',
      'workplace': 'Pathways Cronulla Pines',
      'speciality': 'App Design + Menu Planning',
      'detail':
          'Worked with the chef team to transform practical kitchen knowledge into a useful healthy meal planning app.',
      'quote':
          'QuickBites is designed from real kitchen teamwork and real busy-life needs.',
    },
    {
      'image': 'assets/images/Shr.jpeg',
      'name': 'Chef Shree Dahal',
      'position': 'Chef',
      'experience': '3 years experience in 5-star level dining service',
      'workplace': 'Pathways Cronulla Pines',
      'speciality': '5-Star Presentation',
      'detail':
          'Contributed presentation ideas, menu quality feedback and fine dining service perspective to the meal plan.',
      'quote':
          'Simple meals can still have professional quality, balance and presentation.',
    },
  ];

  final List<Map<String, String>> mealGallery = const [
    {
      'image': 'assets/images/CPIMG_1572.jpg',
      'title': 'Balanced protein plate',
      'subtitle': 'Protein, vegetables and roasted sides',
    },
    {
      'image': 'assets/images/dining-1.jpg',
      'title': 'Chef-style chicken plate',
      'subtitle': 'Professional plating inspiration',
    },
    {
      'image': 'assets/images/dining-3.jpg',
      'title': 'Fresh pasta dish',
      'subtitle': 'Simple ingredients with premium presentation',
    },
    {
      'image': 'assets/images/11.jpeg',
      'title': 'Kitchen-prepared pasta bowls',
      'subtitle': 'Fresh meals prepared for service',
    },
    {
      'image': 'assets/images/12.jpeg',
      'title': 'Chicken curry with rice',
      'subtitle': 'Balanced protein and carbohydrate meal',
    },
    {
      'image': 'assets/images/13.jpeg',
      'title': 'Comfort-style plated meal',
      'subtitle': 'Real kitchen plating and portion balance',
    },
    {
      'image': 'assets/images/14.jpeg',
      'title': 'Fresh salad bowls',
      'subtitle': 'Colourful and nutritious meal preparation',
    },
    {
      'image': 'assets/images/15.jpeg',
      'title': 'Fish with vegetables',
      'subtitle': 'Light protein meal with vegetables',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBg(context),
      appBar: AppBar(
        title: const Text('About QuickBites'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        children: [
          _heroSection(context),
          const SizedBox(height: 18),
          _aboutAppCard(context),
          const SizedBox(height: 18),
          _statsSection(context),
          const SizedBox(height: 22),
          _sectionTitle(
            context,
            title: 'Menu Designed by Chefs',
            subtitle:
                'A professional team from Pathways Cronulla Pines contributed menu ideas, cooking methods and ingredient planning.',
          ),
          const SizedBox(height: 14),
          ...chefs.map((chef) => _chefCard(context, chef)),
          const SizedBox(height: 14),
          _sectionTitle(
            context,
            title: 'Meal Inspiration Gallery',
            subtitle:
                'Professional food presentation and healthy meal ideas used as visual inspiration for QuickBites.',
          ),
          const SizedBox(height: 14),
          _mealGallery(context),
          const SizedBox(height: 20),
          _footer(context),
        ],
      ),
    );
  }

  Widget _heroSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF020617), Color(0xFF1E293B), Color(0xFF22C55E)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.13),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.14)),
            ),
            child: const Icon(
              Icons.restaurant_menu_rounded,
              color: Colors.white,
              size: 42,
            ),
          ),
          Image.asset('assets/images/logo.png', height: 110),
          const SizedBox(height: 8),
          const Text(
            'Healthy Meal Planner App for Busy People',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              _HeroTag(icon: Icons.health_and_safety_rounded, text: 'Healthy'),
              _HeroTag(icon: Icons.timer_rounded, text: 'Quick Meals'),
              _HeroTag(icon: Icons.groups_rounded, text: 'Chef Designed'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _aboutAppCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            context,
            icon: Icons.info_outline_rounded,
            title: 'About the App',
            color: const Color(0xFF22C55E),
          ),
          const SizedBox(height: 14),
          Text(
            'QuickBites helps users plan healthy meals, track calories, save favourite recipes, manage groceries and stay consistent with healthy eating. The app is designed for students, workers and busy people who want simple, balanced and realistic food choices.',
            style: TextStyle(
              color: _secondaryText(context),
              fontSize: 15,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'The menu plan was built with chef input from Pathways Cronulla Pines, focusing on practical ingredients, cooking methods, nutrition balance and everyday usability.',
            style: TextStyle(
              color: _secondaryText(context),
              fontSize: 15,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsSection(BuildContext context) {
    return Row(
      children: [
        _statBox(context, '6', 'Chef Contributors', Icons.groups_rounded),
        const SizedBox(width: 10),
        _statBox(context, '60+', 'Years Experience', Icons.workspace_premium),
        const SizedBox(width: 10),
        _statBox(context, '1', 'Shared Menu Vision', Icons.restaurant),
      ],
    );
  }

  Widget _statBox(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: _cardDecoration(context, radius: 22),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF22C55E), size: 26),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                color: _primaryText(context),
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _secondaryText(context),
                fontSize: 11,
                height: 1.2,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: _primaryText(context),
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: TextStyle(
            color: _secondaryText(context),
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _chefCard(BuildContext context, Map<String, String> chef) {
    final image = chef['image'] ?? '';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cardBg(context),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.35)),
        boxShadow: [
          BoxShadow(
            color: const Color(
              0xFF22C55E,
            ).withOpacity(_isDark(context) ? 0.18 : 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _chefAvatar(context, image),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      chef['name'] ?? '',
                      style: TextStyle(
                        color: _primaryText(context),
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      chef['position'] ?? '',
                      style: const TextStyle(
                        color: Color(0xFF22C55E),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      chef['workplace'] ?? '',
                      style: TextStyle(
                        color: _secondaryText(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _pill(
                context,
                icon: Icons.workspace_premium_rounded,
                text: chef['experience'] ?? '',
                color: Colors.orange,
              ),

              _pill(
                context,
                icon: Icons.restaurant_rounded,
                text: 'Menu Contributor',
                color: const Color(0xFF22C55E),
              ),
              _pill(
                context,
                icon: Icons.star_rounded,
                text: chef['speciality'] ?? '',
                color: Colors.blue,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            chef['detail'] ?? '',
            style: TextStyle(
              color: _secondaryText(context),
              fontSize: 14,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _isDark(context)
                    ? [const Color(0xFF111827), const Color(0xFF1E293B)]
                    : [const Color(0xFFF8FAFC), const Color(0xFFEFF6FF)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF22C55E).withOpacity(0.25),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(
                    0xFF22C55E,
                  ).withOpacity(_isDark(context) ? 0.12 : 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.format_quote_rounded,
                  color: Color(0xFF22C55E),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    chef['quote'] ?? '',
                    style: TextStyle(
                      color: _primaryText(context),
                      height: 1.4,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w600,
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

  Widget _chefAvatar(BuildContext context, String image) {
    if (image.isEmpty) {
      return Container(
        width: 110,
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
            colors: [Color(0xFF22C55E), Color(0xFF16A34A)],
          ),
        ),
        child: const Icon(Icons.person_rounded, color: Colors.white, size: 54),
      );
    }

    return Container(
      width: 110,
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF22C55E), width: 3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF22C55E).withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
        image: DecorationImage(image: AssetImage(image), fit: BoxFit.cover),
      ),
    );
  }

  Widget _pill(
    BuildContext context, {
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(_isDark(context) ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.25)),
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

  Widget _mealGallery(BuildContext context) {
    return SizedBox(
      height: 260,
      child: PageView.builder(
        controller: _foodController,
        itemCount: mealGallery.length,
        onPageChanged: (index) {
          setState(() {
            _foodIndex = index;
          });
        },
        itemBuilder: (context, index) {
          final item = mealGallery[index];

          return AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: _cardDecoration(context, radius: 28),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      item['image'] ?? '',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) {
                        return Container(
                          color: _softBg(context),
                          child: Icon(
                            Icons.restaurant_menu_rounded,
                            color: _secondaryText(context),
                            size: 54,
                          ),
                        );
                      },
                    ),
                  ),

                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.78),
                          ],
                        ),
                      ),
                    ),
                  ),

                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['title'] ?? '',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item['subtitle'] ?? '',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            height: 1.3,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _cardHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color.withOpacity(_isDark(context) ? 0.18 : 0.10),
          child: Icon(icon, color: color, size: 19),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            color: _primaryText(context),
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  Widget _footer(BuildContext context) {
    return Center(
      child: Text(
        'QuickBites Version 1.0.0 •',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: _secondaryText(context),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeroTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.13),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
