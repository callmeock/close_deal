import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/app_preferences.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _userName;
  String? _userEmail;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.user;
    
    if (user != null) {
      setState(() {
        _userName = user.displayName ?? 'Kullanıcı';
        _userEmail = user.email ?? '';
        _isLoading = false;
      });
    } else {
      final name = await AppPreferences().getUserName();
      final email = await AppPreferences().getUserEmail();
      setState(() {
        _userName = name ?? 'Kullanıcı';
        _userEmail = email ?? '';
        _isLoading = false;
      });
    }
  }

  /// Sign out (Story 9.4)
  /// 
  /// Logs out user from account (FR4) - Story 9.4
  /// Shows confirmation dialog before logout (Story 9.4)
  /// Clears session tokens (Story 9.4)
  /// Returns to guest mode (Story 9.4)
  /// User can log back in after logout (Story 9.4)
  Future<void> _signOut() async {
    // Shows confirmation dialog before logout (Story 9.4)
    if (!mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Çıkış yapmak istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      // Get authProvider before async gap
      final authProvider = context.read<AuthProvider>();
      
      try {
        // Logs out user from account (FR4) - Story 9.4
        // Clears session tokens (Story 9.4)
        await authProvider.signOut();
        
        // Returns to guest mode (Story 9.4)
        // User can log back in after logout (Story 9.4)
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
          (route) => false,
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Çıkış hatası: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isAuthenticated = authProvider.isAuthenticated;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  // Profile Avatar
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.person,
                      size: 60,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // User Name
                  Text(
                    _userName ?? 'Kullanıcı',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  
                  // User Email
                  if (_userEmail != null && _userEmail!.isNotEmpty)
                    Text(
                      _userEmail!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  const SizedBox(height: 32),
                  
                  // Auth Status Card
                  Card(
                    child: ListTile(
                      leading: Icon(
                        isAuthenticated ? Icons.verified : Icons.info,
                        color: isAuthenticated ? Colors.green : Colors.orange,
                      ),
                      title: Text(
                        isAuthenticated ? 'Google ile Giriş Yapıldı' : 'Misafir Modu',
                      ),
                      subtitle: Text(
                        isAuthenticated
                            ? 'Hesabınıza bağlı'
                            : 'Giriş yaparak daha fazla özellik kullanın',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Settings Section
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.language),
                          title: const Text('Dil'),
                          subtitle: const Text('Türkçe'),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            // Dil seçimi ekranına yönlendirilebilir
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Dil seçimi yakında eklenecek'),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.notifications),
                          title: const Text('Bildirimler'),
                          subtitle: const Text('Aktif'),
                          trailing: Switch(
                            value: true,
                            onChanged: (value) {
                              // Bildirim ayarları
                            },
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.location_on),
                          title: const Text('Konum İzni'),
                          subtitle: const Text('Aktif'),
                          trailing: Switch(
                            value: true,
                            onChanged: (value) {
                              // Konum izni ayarları
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Sign Out Button (Story 9.4)
                  // Logout is available from profile screen (Story 9.4)
                  if (isAuthenticated)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _signOut,
                        icon: const Icon(Icons.logout),
                        label: const Text('Çıkış Yap'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.login),
                        label: const Text('Giriş Yap'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

