import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screens/home_screen.dart';
import 'screens/cook_screen.dart';
import 'screens/saved_screen.dart';

void main() {
  runApp(const CookSmartApp());
}

class CookSmartApp extends StatelessWidget {           
  const CookSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CookSmart',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF131313),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFB77D),
          surface: Color(0xFF131313),
          onSurface: Color(0xFFE5E2E1),
          secondaryContainer: Color(0xFF454747),
        ),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme.apply(
                bodyColor: const Color(0xFFE5E2E1),
                displayColor: const Color(0xFFE5E2E1),
              ),
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CookScreen(),
    const SavedScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.soup_kitchen, color: Color(0xFFFF8C00), size: 28),
            const SizedBox(width: 8),
            const Text('CookSmart', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF8C00))),
          ],
        ),
        backgroundColor: const Color(0xFF131313),
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.white),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: const Color(0xFF1C1B1B),
        selectedItemColor: const Color(0xFFFF8C00),
        unselectedItemColor: const Color(0xFFB4B5B5),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.outdoor_grill), label: 'Cook'),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Saved'),
        ],
      ),
    );
  }
}
