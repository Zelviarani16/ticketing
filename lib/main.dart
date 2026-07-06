import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/core/theme/app_theme.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/splash/presentation/pages/splash_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/pages/reset_password_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/auth/presentation/pages/login_page.dart';
import 'package:ticketing_434241018_zelvia_b2_uts/features/ticket/presentation/providers/ticket_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // INIT SUPABASE
  await Supabase.initialize(
    url: 'https://xhvfyknfhsrnbgwnchsp.supabase.co',
    publishableKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InhodmZ5a25maHNybmJnd25jaHNwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODAxNTA1ODcsImV4cCI6MjA5NTcyNjU4N30.meS1IrE4BxVEjTGCxrPFTFbPQesJwPHXwI_EpTmr0-4',
  );

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  bool _isInitialized = false;
  bool _isPasswordRecovery = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // Setup auth listener SEBELUM app mount
    _setupAuthListener();

    // Wait for Supabase to process any pending auth (like deep link tokens)
    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted) {
      setState(() => _isInitialized = true);
    }
  }

  void _setupAuthListener() {
    // Listen for auth state changes
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final event = data.event;
      debugPrint('[Auth] Event: ${event.name}');

      // Handle password recovery from email link
      if (event == AuthChangeEvent.passwordRecovery) {
        debugPrint('[Auth] PASSWORD RECOVERY DETECTED!');
        if (mounted) {
          setState(() {
            _isPasswordRecovery = true;
            _isInitialized = true;
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // If password recovery mode, show ResetPasswordPage directly
    if (_isPasswordRecovery) {
      return MaterialApp(
        navigatorKey: _navigatorKey,
        title: 'Reset Password - E-Ticketing',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const ResetPasswordPage(),
      );
    }

    // Normal app flow
    if (!_isInitialized) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFF8B6914),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.confirmation_number_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                const CircularProgressIndicator(color: Colors.white),
                const SizedBox(height: 16),
                const Text(
                  'Loading...',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: 'E-Ticketing Helpdesk',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ref.watch(themeModeProvider) ? ThemeMode.dark : ThemeMode.light,
      home: const SplashPage(),
      routes: {
        '/login': (_) => const LoginPage(),
        '/forgot-password': (_) => const ForgotPasswordPage(),
        '/reset-password': (_) => const ResetPasswordPage(),
      },
    );
  }
}
