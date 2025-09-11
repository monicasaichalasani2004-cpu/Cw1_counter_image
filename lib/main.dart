import 'package:flutter/material.dart';

void main() {
  runApp(const DigitalPetApp());
}

class DigitalPetApp extends StatelessWidget {
  const DigitalPetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Digital Pet App',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const PetHomePage(),
    );
  }
}

class PetHomePage extends StatefulWidget {
  const PetHomePage({super.key});

  @override
  State<PetHomePage> createState() => _PetHomePageState();
}

class _PetHomePageState extends State<PetHomePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String petStatus = "I am your pet. Take care of me!";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void updateStatus(String newStatus) {
    setState(() {
      petStatus = newStatus;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Digital Pet"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.fastfood), text: "Feed"),
            Tab(icon: Icon(Icons.sports_esports), text: "Play"),
            Tab(icon: Icon(Icons.bed), text: "Sleep"),
          ],
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: Center(
              child: Text(
                petStatus,
                style: const TextStyle(fontSize: 20),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                Center(
                  child: ElevatedButton(
                    onPressed: () => updateStatus("Yummy! Thanks for feeding me 🍎"),
                    child: const Text("Feed Pet"),
                  ),
                ),
                Center(
                  child: ElevatedButton(
                    onPressed: () => updateStatus("Yay! That was fun 🎮"),
                    child: const Text("Play with Pet"),
                  ),
                ),
                Center(
                  child: ElevatedButton(
                    onPressed: () => updateStatus("Goodnight... 😴"),
                    child: const Text("Put Pet to Sleep"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}