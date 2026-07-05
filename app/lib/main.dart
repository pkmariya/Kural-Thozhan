import 'package:flutter/material.dart';
import 'services/kural_repository.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KuralThozhanApp());
}

// Warm palette inspired by palm-leaf manuscripts.
const kCream = Color(0xFFFBF6EC);
const kCard = Color(0xFFFFFDF8);
const kSaffron = Color(0xFFCC7A29);
const kMaroon = Color(0xFF7A3B1E);
const kInk = Color(0xFF2E2A24);
const kMuted = Color(0xFF7C7264);

class KuralThozhanApp extends StatelessWidget {
  const KuralThozhanApp({super.key});

  @override
  Widget build(BuildContext context) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: kSaffron,
        primary: kSaffron,
        surface: kCream,
      ),
      scaffoldBackgroundColor: kCream,
    );
    return MaterialApp(
      title: 'குறள் காட்டும் வழி',
      debugShowCheckedModeBanner: false,
      theme: base.copyWith(
        textTheme: base.textTheme.apply(
          bodyColor: kInk,
          displayColor: kInk,
        ),
      ),
      home: const _Loader(),
    );
  }
}

/// Loads the dataset once, then shows the home screen.
class _Loader extends StatefulWidget {
  const _Loader();
  @override
  State<_Loader> createState() => _LoaderState();
}

class _LoaderState extends State<_Loader> {
  late final Future<void> _future = KuralRepository.instance.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: kSaffron)),
          );
        }
        if (snap.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Could not load Thirukkural data.\n${snap.error}',
                    textAlign: TextAlign.center),
              ),
            ),
          );
        }
        return const HomeScreen();
      },
    );
  }
}
