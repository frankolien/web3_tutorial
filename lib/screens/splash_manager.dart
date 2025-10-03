import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'splash_screen.dart';
import 'auth_screen.dart';
import 'main_navigation_screen.dart';
import '../firebase_options.dart';
import '../providers/auth_provider.dart';

class SplashManager extends ConsumerStatefulWidget {
  const SplashManager({super.key});

  @override
  ConsumerState<SplashManager> createState() => _SplashManagerState();
}

class _SplashManagerState extends ConsumerState<SplashManager> {
  bool _splashCompleted = false;

  @override
  void initState() {
    super.initState();
    _initializeFirebase();
  }

  Future<void> _initializeFirebase() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      
      if (mounted) {
        // Wait for splash screens to complete (8 seconds total)
        await Future.delayed(const Duration(seconds: 8));
        
        if (mounted) {
          setState(() {
            _splashCompleted = true;
          });
        }
      }
    } catch (e) {
      print('Firebase initialization error: $e');
      // Still complete splash even if Firebase fails
      if (mounted) {
        setState(() {
          _splashCompleted = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show splash screen until initialization is complete
    if (!_splashCompleted) {
      return const SplashScreen();
    }

    // After splash, listen to auth state and navigate accordingly
    final authState = ref.watch(authStateProvider);
    
    return authState.when(
      data: (user) {
        // Navigate based on authentication status
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
                if (user != null) {
                  // User is authenticated, navigate to main navigation screen
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const MainNavigationScreen(),
                    ),
                  );
                } else {
              // User is not authenticated, navigate to auth screen
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const AuthScreen(),
                ),
              );
            }
          }
        });
        
        // Return loading indicator while navigating
        return const Scaffold(
          backgroundColor: Color(0xFF0F0F0F),
          body: Center(
            child: CircularProgressIndicator(
              color: Color(0xFF1D4ED8),
            ),
          ),
        );
      },
      loading: () {
        // Still loading auth state, show loading
        return const Scaffold(
          backgroundColor: Color(0xFF0F0F0F),
          body: Center(
            child: CircularProgressIndicator(
              color: Color(0xFF1D4ED8),
            ),
          ),
        );
      },
      error: (error, stack) {
        // Error occurred, navigate to auth screen
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const AuthScreen(),
              ),
            );
          }
        });
        
        return const Scaffold(
          backgroundColor: Color(0xFF0F0F0F),
          body: Center(
            child: CircularProgressIndicator(
              color: Color(0xFF1D4ED8),
            ),
          ),
        );
      },
    );
  }
}

// Placeholder for main app - will be replaced with actual app screens
class MainAppPlaceholder extends ConsumerWidget {
  const MainAppPlaceholder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userModel = ref.watch(userModelProvider);
    
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/splash_logo.png',
              width: 80,
              height: 80,
              color: Colors.white,
            ),
            const SizedBox(height: 24),
            const Text(
              'Welcome to Slean!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            userModel.when(
              data: (user) => Text(
                'Welcome back, ${user?.displayName ?? 'Cadet'}!\nLevel ${user?.level ?? 1} • ${user?.xp ?? 0} XP',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              loading: () => const Text(
                'Loading user data...',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              error: (_, __) => const Text(
                'Error loading user data',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.red,
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to main learning interface
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ready for main app implementation!'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D4ED8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Start Learning',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () async {
                final authService = ref.read(authServiceProvider);
                await authService.signOut();
              },
              child: const Text(
                'Sign Out',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder for authentication screen
class AuthScreenPlaceholder extends ConsumerWidget {
  const AuthScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/splash_logo.png',
              width: 80,
              height: 80,
              color: Colors.white,
            ),
            const SizedBox(height: 24),
            const Text(
              'Welcome to Slean',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Learn Solana. Build the Future.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                try {
                  final authService = ref.read(authServiceProvider);
                  await authService.signInWithGoogle();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Sign in failed: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D4ED8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Sign in with Google',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // TODO: Navigate to email sign in screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Email sign in coming soon!'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white24),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Sign in with Email',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
