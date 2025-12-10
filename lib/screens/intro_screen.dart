import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../services/app_preferences.dart';
import 'language_selection_screen.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  List<IntroPageData> _getPages(BuildContext context) {
    final theme = Theme.of(context);
    return [
      // Welcome screen with logo and tagline
      IntroPageData(
        icon: Icons.local_offer,
        title: 'Close Deal',
        description: 'Yakınındaki fırsatları keşfet',
        color: theme.colorScheme.primary,
        isWelcomeScreen: true,
      ),
      // Value proposition screens
    IntroPageData(
      icon: Icons.location_on,
        title: 'Pasif Keşif',
        description: 'Yakınındaki fırsatları otomatik olarak keşfet. Aktif arama yapmana gerek yok, uygulama senin için çalışır.',
        color: theme.colorScheme.primary,
        isWelcomeScreen: false,
    ),
    IntroPageData(
        icon: Icons.favorite,
        title: 'Marka Bazlı Kişiselleştirme',
        description: 'İlgilendiğin markaları seç ve sadece onların kampanyalarından haberdar ol. Kişisel deneyimini oluştur.',
        color: theme.colorScheme.secondary,
        isWelcomeScreen: false,
    ),
    IntroPageData(
        icon: Icons.notifications_active,
        title: 'Yakınlık Bildirimleri',
        description: 'Seçtiğin markaların mağazalarının yanından geçtiğinde otomatik bildirim al. Hiçbir fırsatı kaçırma.',
        color: theme.colorScheme.primary,
        isWelcomeScreen: false,
    ),
  ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  Future<void> _completeIntro() async {
    await AppPreferences().setOnboardingCompleted(true);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LanguageSelectionScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = _getPages(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextButton(
                  onPressed: _completeIntro,
                  child: const Text('Atla'),
                ),
              ),
            ),
            // Page view
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: pages.length,
                itemBuilder: (context, index) {
                  return _buildPage(context, pages[index]);
                },
              ),
            ),
            // Page indicator
            SmoothPageIndicator(
              controller: _pageController,
              count: pages.length,
              effect: WormEffect(
                dotColor: Colors.grey[300]!,
                activeDotColor: Theme.of(context).colorScheme.primary,
                dotHeight: 8,
                dotWidth: 8,
                spacing: 8,
              ),
            ),
            const SizedBox(height: 32),
            // Navigation buttons
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentPage > 0)
                    TextButton(
                      onPressed: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: const Text('Geri'),
                    )
                  else
                    const SizedBox.shrink(),
                  ElevatedButton(
                    onPressed: _currentPage == pages.length - 1
                        ? _completeIntro
                        : () {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                    child: const Text('Devam Et'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context, IntroPageData data) {
    if (data.isWelcomeScreen) {
      // Welcome screen with logo and tagline
      return Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo placeholder (can be replaced with actual logo asset)
            Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: data.color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                data.icon,
                size: 80,
                color: data.color,
              ),
            ),
            const SizedBox(height: 48),
            Text(
              data.title,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: data.color,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Text(
              data.description,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w500,
                    height: 1.5,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    } else {
      // Value proposition screens
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              data.icon,
              size: 100,
              color: data.color,
            ),
          ),
          const SizedBox(height: 48),
          Text(
            data.title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: data.color,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          Text(
            data.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  height: 1.5,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
    }
  }
}

class IntroPageData {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final bool isWelcomeScreen;

  IntroPageData({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    this.isWelcomeScreen = false,
  });
}

