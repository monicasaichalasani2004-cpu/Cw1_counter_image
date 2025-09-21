// lib/main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const CW1App());
}

class CW1App extends StatefulWidget {
  const CW1App({Key? key}) : super(key: key);

  @override
  State<CW1App> createState() => _CW1AppState();
}

class _CW1AppState extends State<CW1App> with SingleTickerProviderStateMixin {
  int _counter = 0;
  bool _isFirstImage = true;
  bool _isDark = false;

  late final AnimationController _controller;
  late final Animation<double> _animation;

  // Keys for SharedPreferences
  static const String _kCounterKey = 'counter';
  static const String _kIsFirstImageKey = 'isFirstImage';
  static const String _kIsDarkKey = 'isDark';

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    // load saved state
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _counter = prefs.getInt(_kCounterKey) ?? 0;
      _isFirstImage = prefs.getBool(_kIsFirstImageKey) ?? true;
      _isDark = prefs.getBool(_kIsDarkKey) ?? false;
    });
    // ensure image is shown with no flicker
    _controller.value = 1.0;
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kCounterKey, _counter);
    await prefs.setBool(_kIsFirstImageKey, _isFirstImage);
    await prefs.setBool(_kIsDarkKey, _isDark);
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
    _saveState();
  }

  void _toggleImage() {
    setState(() {
      _isFirstImage = !_isFirstImage;
    });
    // start fade animation
    _controller.forward(from: 0.0);
    _saveState();
  }

  void _toggleTheme() {
    setState(() {
      _isDark = !_isDark;
    });
    _saveState();
  }

  Future<void> _confirmAndReset() async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Reset'),
        content: const Text(
            'This will clear saved data and reset the app to initial state. Are you sure?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reset')),
        ],
      ),
    );

    if (shouldReset ?? false) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_kCounterKey);
      await prefs.remove(_kIsFirstImageKey);
      await prefs.remove(_kIsDarkKey);

      setState(() {
        _counter = 0;
        _isFirstImage = true;
        _isDark = false;
      });

      // animate image in after reset
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildButtons(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: WrapAlignment.center,
      children: [
        ElevatedButton(
          onPressed: _incrementCounter,
          child: const Text('Increment'),
        ),
        ElevatedButton(
          onPressed: _toggleImage,
          child: const Text('Toggle Image'),
        ),
        ElevatedButton(
          onPressed: _toggleTheme,
          child: Text(_isDark ? 'Switch to Light' : 'Switch to Dark'),
        ),
        // Distinct style for Reset (danger)
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
          onPressed: _confirmAndReset,
          child: const Text('Reset'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CW1 - Counter & Image Toggle',
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Counter + Image Toggle'),
          centerTitle: true,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Counter', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('$_counter', style: Theme.of(context).textTheme.displayMedium),
                const SizedBox(height: 18),
                _buildButtons(context),
                const SizedBox(height: 24),
                // Animated image with fade transition
                FadeTransition(
                  opacity: _animation,
                  // child rebuilds the AssetImage when toggled
                  child: Image.asset(
                    _isFirstImage ? 'assets/images/image1.png' : 'assets/images/image2.png',
                    width: 220,
                    height: 220,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Tap Toggle Image to switch between the two images.\nTheme and counter are saved automatically.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}