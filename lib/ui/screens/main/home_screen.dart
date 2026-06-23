import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/services/api_service.dart';
import '../../../core/utils/auth_guard.dart';
import '../recipe/add_recipe_screen.dart';
import 'feed_tab.dart';
import 'profile_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  
  // Main tab screens
  final List<Widget> _screens = [
    const FeedTab(), 
    const Center(child: Text('Add Recipe')), // Placeholder
    const ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _currentIndex == 0 
        ? AppBar(
            title: Text(
              'Maison de Saveur',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
            centerTitle: true,
            actions: [
              Consumer<ApiService>(
                builder: (context, apiService, child) {
                  if (apiService.isLoggedIn) {
                    return const SizedBox.shrink(); // Foto profil sudah ada di FeedTab biasanya, atau biarkan kosong.
                  }
                  return Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_outline, size: 16, color: Colors.grey[700]),
                            const SizedBox(width: 4),
                            Text(
                              'Guest',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          )
        : null, // ProfileTab memiliki SliverAppBar sendiri
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex == 1 ? 0 : _currentIndex, // Prevent glitch on Add tab
        onTap: (index) {
          if (index == 1) {
            AuthGuard.execute(context, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddRecipeScreen()),
              );
            });
          } else {
            setState(() => _currentIndex = index);
          }
        },
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey[400],
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_filled),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.add_circle, 
              color: _currentIndex == 1 ? Theme.of(context).primaryColor : Theme.of(context).colorScheme.secondary,
              size: 32, // Menjadikan ikon tambah lebih menonjol
            ),
            label: 'Tambah',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
