import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MiLempiraApp());
}

class MiLempiraApp extends StatelessWidget {
  const MiLempiraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MiLempira',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF065F46),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MiLempira'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.account_balance_wallet,
              size: 90,
              color: Color(0xFF065F46),
            ),
            const SizedBox(height: 20),
            Text(
              'MiLempira',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 10),
            const Text(
              'Tu dinero, bajo tu control.',
            ),
          ],
        ),
      ),
    );
  }
}