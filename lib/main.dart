import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'app_state.dart';
import 'theme.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/customer_main_shell.dart';
import 'screens/menu_screen.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/confirmation_screen.dart';
import 'screens/owner_main_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(create: (_) => AppState(), child: const MainApp()),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BreadHub',
      theme: BreadHubTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const LandingScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/customer/explore': (context) => const CustomerMainShell(),
        '/customer/menu': (context) => const MenuScreen(),
        '/customer/cart': (context) => const CartScreen(),
        '/customer/checkout': (context) => const CheckoutScreen(),
        '/customer/confirmation': (context) => const ConfirmationScreen(),
        '/owner/dashboard': (context) => const OwnerMainShell(),
      },
    );
  }
}

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _init();
    });
  }

  Future<void> _init() async {
    try {
      final state = context.read<AppState>();
      await state.initialize();

      // Check Location Permissions & GPS
      final hasGps = await _checkAndRequestLocationPermission(state);

      if (!hasGps && mounted) {
        // Show GPS / Location error dialog
        await _showLocationErrorDialog(state);
      }

      if (mounted) {
        _navigateToNextScreen(state);
      }
    } catch (e) {
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  Future<bool> _checkAndRequestLocationPermission(AppState state) async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return false;
      }

      // Permission granted and service enabled -> fetch current position
      await state.fetchUserLocation();
      return true;
    } catch (e) {
      debugPrint('Location check error: $e');
      return false;
    }
  }

  Future<void> _showLocationErrorDialog(AppState state) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                Icons.location_off_outlined,
                color: Colors.amber.shade800,
                size: 28,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Location Access Required',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ],
          ),
          content: const Text(
            'BreadHub uses GPS location to calculate accurate delivery costs and find bakeries near you. Please grant location access or enable GPS.',
            style: TextStyle(height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
              },
              child: const Text(
                'Use Default Location',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: BreadHubTheme.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                Navigator.of(ctx).pop();
                await Geolocator.openLocationSettings();
                final success = await _checkAndRequestLocationPermission(state);
                if (!success && mounted) {
                  await _showLocationErrorDialog(state);
                }
              },
              child: const Text(
                'Enable GPS / Access',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  void _navigateToNextScreen(AppState state) {
    if (state.currentUser != null) {
      if (state.currentUser!.role == 'owner') {
        Navigator.pushReplacementNamed(context, '/owner/dashboard');
      } else {
        Navigator.pushReplacementNamed(context, '/customer/explore');
      }
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: BreadHubTheme.surfaceColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: BreadHubTheme.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'assets/breadhub_icon.png',
                  width: 120,
                  height: 120,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'BreadHub',
                style: textTheme.headlineLarge?.copyWith(
                  color: BreadHubTheme.primaryColor,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Votre boulangerie, partout avec vous.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: BreadHubTheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 40),
              const CircularProgressIndicator(
                color: BreadHubTheme.primaryColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
