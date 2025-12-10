import 'package:flutter/material.dart';
import '../services/app_preferences.dart';
import 'location_permission_screen.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});

  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String? _selectedLanguage;
  String? _selectedCountry;

  final List<LanguageOption> _languages = [
    LanguageOption(
      code: 'tr',
      name: 'Türkçe',
      flag: '🇹🇷',
    ),
    LanguageOption(
      code: 'en',
      name: 'English',
      flag: '🇬🇧',
    ),
  ];

  final List<CountryOption> _countries = [
    CountryOption(code: 'TR', name: 'Türkiye', flag: '🇹🇷'),
    CountryOption(code: 'US', name: 'United States', flag: '🇺🇸'),
    CountryOption(code: 'GB', name: 'United Kingdom', flag: '🇬🇧'),
    CountryOption(code: 'DE', name: 'Germany', flag: '🇩🇪'),
    CountryOption(code: 'FR', name: 'France', flag: '🇫🇷'),
    CountryOption(code: 'IT', name: 'Italy', flag: '🇮🇹'),
    CountryOption(code: 'ES', name: 'Spain', flag: '🇪🇸'),
    CountryOption(code: 'NL', name: 'Netherlands', flag: '🇳🇱'),
    CountryOption(code: 'BE', name: 'Belgium', flag: '🇧🇪'),
    CountryOption(code: 'CH', name: 'Switzerland', flag: '🇨🇭'),
    CountryOption(code: 'AT', name: 'Austria', flag: '🇦🇹'),
    CountryOption(code: 'SE', name: 'Sweden', flag: '🇸🇪'),
    CountryOption(code: 'NO', name: 'Norway', flag: '🇳🇴'),
    CountryOption(code: 'DK', name: 'Denmark', flag: '🇩🇰'),
    CountryOption(code: 'PL', name: 'Poland', flag: '🇵🇱'),
    CountryOption(code: 'CA', name: 'Canada', flag: '🇨🇦'),
    CountryOption(code: 'AU', name: 'Australia', flag: '🇦🇺'),
    CountryOption(code: 'JP', name: 'Japan', flag: '🇯🇵'),
    CountryOption(code: 'KR', name: 'South Korea', flag: '🇰🇷'),
    CountryOption(code: 'CN', name: 'China', flag: '🇨🇳'),
    CountryOption(code: 'IN', name: 'India', flag: '🇮🇳'),
    CountryOption(code: 'BR', name: 'Brazil', flag: '🇧🇷'),
    CountryOption(code: 'MX', name: 'Mexico', flag: '🇲🇽'),
    CountryOption(code: 'AR', name: 'Argentina', flag: '🇦🇷'),
    CountryOption(code: 'AE', name: 'United Arab Emirates', flag: '🇦🇪'),
    CountryOption(code: 'SA', name: 'Saudi Arabia', flag: '🇸🇦'),
  ];

  @override
  void initState() {
    super.initState();
    _loadSavedPreferences();
  }

  Future<void> _loadSavedPreferences() async {
    final savedLanguage = await AppPreferences().getLanguage();
    final savedCountry = await AppPreferences().getCountry();
    
    // Default language is Turkish if no selection made
      setState(() {
      _selectedLanguage = savedLanguage ?? 'tr'; // Default to Turkish
      _selectedCountry = savedCountry; // No default country - user must select
      });
    
    // If no language was saved, save Turkish as default
    if (savedLanguage == null) {
      await AppPreferences().setLanguage('tr');
    }
  }

  Future<void> _selectLanguage(String languageCode) async {
    setState(() {
      _selectedLanguage = languageCode;
    });
    await AppPreferences().setLanguage(languageCode);
  }

  Future<void> _selectCountry(String countryCode) async {
    setState(() {
      _selectedCountry = countryCode;
    });
    await AppPreferences().setCountry(countryCode);
  }

  Future<void> _continue() async {
    // Ensure both language and country are selected
    if (_selectedLanguage == null || _selectedCountry == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _selectedLanguage == null
                ? 'Lütfen bir dil seçin'
                : 'Lütfen bir ülke seçin',
          ),
        ),
      );
      return;
    }

    // Ensure preferences are saved
    await AppPreferences().setLanguage(_selectedLanguage!);
    await AppPreferences().setCountry(_selectedCountry!);
    
    // Navigate to location permission screen (Story 2.3)
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const LocationPermissionScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dil ve Ülke Seçimi'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Icon(
                      Icons.language,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Dil ve Ülke Seçimi',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Uygulama dilini ve kampanyaları görmek istediğiniz ülkeyi seçin',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 48),
                    // Language Selection Section
                    Text(
                      'Dil Seçimi',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    ..._languages.map<Widget>((language) {
                      final isSelected = _selectedLanguage == language.code;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          elevation: isSelected ? 4 : 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: isSelected
                                ? BorderSide(
                                    color: Theme.of(context).colorScheme.primary,
                                    width: 2,
                                  )
                                : BorderSide.none,
                          ),
                          child: ListTile(
                            leading: Text(
                              language.flag,
                              style: const TextStyle(fontSize: 32),
                            ),
                            title: Text(
                              language.name,
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_circle,
                                    color: Theme.of(context).colorScheme.primary,
                                  )
                                : null,
                            onTap: () => _selectLanguage(language.code),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 32),
                    // Country Selection Section
                    Text(
                      'Ülke Seçimi',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kampanyaları görmek istediğiniz ülkeyi seçin',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ..._countries.map<Widget>((country) {
                      final isSelected = _selectedCountry == country.code;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          elevation: isSelected ? 4 : 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: isSelected
                                ? BorderSide(
                                    color: Theme.of(context).colorScheme.secondary,
                                    width: 2,
                                  )
                                : BorderSide.none,
                          ),
                          child: ListTile(
                            dense: true,
                            leading: Text(
                              country.flag,
                              style: const TextStyle(fontSize: 24),
                            ),
                            title: Text(
                              country.name,
                              style: TextStyle(
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                fontSize: 14,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(
                                    Icons.check_circle,
                                    color: Theme.of(context).colorScheme.secondary,
                                    size: 20,
                                  )
                                : null,
                            onTap: () => _selectCountry(country.code),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _continue,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    // Disable button if language or country not selected
                    backgroundColor: (_selectedLanguage != null && _selectedCountry != null)
                        ? null
                        : Colors.grey,
                  ),
                  child: const Text(
                    'Devam Et',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LanguageOption {
  final String code;
  final String name;
  final String flag;

  LanguageOption({
    required this.code,
    required this.name,
    required this.flag,
  });
}

class CountryOption {
  final String code;
  final String name;
  final String flag;

  CountryOption({
    required this.code,
    required this.name,
    required this.flag,
  });
}

