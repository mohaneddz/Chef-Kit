import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/lively.dart';
import 'package:chefkit/views/screens/authentication/singup_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const SingupPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final slides = [
      (
        food: const ['tomato', 'eggs', 'carrot'],
        title: l10n.onboardingPantryTitle,
        description: l10n.onboardingPantryMessage,
      ),
      (
        food: const ['chicken_breast', 'rice', 'garlic'],
        title: l10n.onboardingMatchTitle,
        description: l10n.onboardingMatchMessage,
      ),
      (
        food: const ['lemon', 'basil', 'avocado'],
        title: l10n.onboardingCookTitle,
        description: l10n.onboardingCookMessage,
      ),
    ];

    return Scaffold(
      body: BrandBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: TextButton(
                  onPressed: _completeOnboarding,
                  style: TextButton.styleFrom(
                    foregroundColor: context.mutedText,
                    minimumSize: const Size(64, 48),
                  ),
                  child: Text(l10n.skip, style: const TextStyle(fontSize: 16)),
                ),
              ),

              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: slides.length,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) => _Slide(
                    food: slides[index].food,
                    title: slides[index].title,
                    message: slides[index].description,
                  ),
                ),
              ),

              // Bottom controls
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                child: Column(
                  children: [
                    // Page indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        slides.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == index ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? AppColors.red600
                                : Colors.grey[300],
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Button
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_currentPage < slides.length - 1) {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            _completeOnboarding();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandDeep,
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        child: Text(
                          _currentPage == slides.length - 1
                              ? l10n.getStarted
                              : l10n.next,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One introduction page: food on a plate above what it is for.
class _Slide extends StatelessWidget {
  final List<String> food;
  final String title;
  final String message;

  const _Slide({
    required this.food,
    required this.title,
    required this.message,
  });

  static const _spots = [
    Alignment(0, -0.65),
    Alignment(-0.7, 0.45),
    Alignment(0.7, 0.45),
  ];

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            ExcludeSemantics(
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.orange.withValues(alpha: 0.3),
                      AppColors.red600.withValues(alpha: 0.1),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    for (final (index, name) in food.indexed)
                      Align(
                        alignment: _spots[index],
                        child: Floating(
                          phase: index * 0.33,
                          child: Image.asset(
                            'assets/images/ingredients/$name.webp',
                            width: 112,
                            height: 112,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            AccentTitle(title, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: context.mutedText),
            ),
          ],
        ),
      ),
    );
  }
}
