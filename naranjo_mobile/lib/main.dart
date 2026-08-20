import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeModel(),
      child: const MyApp(),
    ),
  );
}

//=============== App State ===============//

class ThemeModel with ChangeNotifier {
  bool _isDark = false;

  bool get isDark => _isDark;

  void toggleTheme() {
    _isDark = !_isDark;
    notifyListeners();
  }
}

//=============== MyApp ===============//

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeModel = Provider.of<ThemeModel>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: themeModel.isDark
          ? ThemeData.dark()
          : ThemeData.light(),
      home: const EphemeralStateScreen(),
    );
  }
}

//=============== Screen 1 ===============//
// Ephemeral State Example

class EphemeralStateScreen extends StatefulWidget {
  const EphemeralStateScreen({super.key});

  @override
  State<EphemeralStateScreen> createState() =>
      _EphemeralStateScreenState();
}

class _EphemeralStateScreenState
    extends State<EphemeralStateScreen> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ephemeral State"),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "You have pushed the button this many times:",
            ),
            Text(
              "$_counter",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 30),

            ElevatedButton(
              child: const Text("Go to App State Screen"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const AppStateScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        child: const Icon(Icons.add),
      ),
    );
  }
}

//=============== Screen 2 ===============//
// App State Example

class AppStateScreen extends StatelessWidget {
  const AppStateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeModel = Provider.of<ThemeModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("App State"),
        actions: [
          Switch(
            value: themeModel.isDark,
            onChanged: (value) {
              themeModel.toggleTheme();
            },
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            const Text(
              "Use the switch in the AppBar to change the theme.",
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              child: const Text("Go to Ephemeral State Screen"),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}