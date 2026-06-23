import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/recipe.dart';

class MockApiService extends ChangeNotifier {
  User? _currentUser;
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  List<Recipe> _recipes = [];
  List<Recipe> get recipes => _recipes;

  List<Recipe> get myRecipes => _recipes.where((r) => r.userId == _currentUser?.id).toList();

  MockApiService() {
    _initMockData();
    _checkLoginSession();
  }

  void _initMockData() {
    _recipes = [
      Recipe(
        id: 'r1',
        userId: 'u1',
        username: 'Chef Pierre',
        title: 'Coq au Vin Classique de Bourgogne',
        description: 'Resep klasik hidangan ikonik Prancis yang dimasak lambat dengan wine burgundy.',
        imageUrl: 'https://images.unsplash.com/photo-1600891964092-4316c288032e?q=80&w=800',
        ingredients: ['1 Ekor Ayam Kampung', '750ml Red Wine (Burgundy)', '250g Jamur Kancing', '200g Beef Bacon', '10 Bawang Merah Kecil'],
        steps: ['Potong ayam menjadi 8 bagian.', 'Tumis bacon hingga renyah.', 'Masukkan ayam dan masak hingga kecoklatan.', 'Tuangkan wine, masak dengan api kecil selama 2 jam.'],
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Recipe(
        id: 'r2',
        userId: 'u2',
        username: 'Marie Dubois',
        title: 'Bouillabaisse Marseillaise',
        description: 'Sup ikan khas Marseille dengan saffron dan rempah provence.',
        imageUrl: 'https://images.unsplash.com/photo-1555126634-118b6ec1f705?q=80&w=800',
        ingredients: ['1kg Ikan Laut Campur', 'Mussels', 'Saffron', 'Bawang Putih', 'Tomat'],
        steps: ['Buat kaldu ikan terlebih dahulu.', 'Tumis bawang dan tomat.', 'Masukkan kaldu dan ikan, rebus perlahan.'],
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }

  Future<void> _checkLoginSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');
    final username = prefs.getString('username');
    final email = prefs.getString('email');
    if (userId != null && username != null && email != null) {
      _currentUser = User(id: userId, username: username, email: email);
      notifyListeners();
    }
  }

  Future<void> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (password.length < 6) throw Exception('Password minimal 6 karakter');
    
    _currentUser = User(id: 'u_demo', username: email.split('@')[0], email: email);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', _currentUser!.id);
    await prefs.setString('username', _currentUser!.username);
    await prefs.setString('email', _currentUser!.email);
    
    notifyListeners();
  }

  Future<void> register(String username, String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (username.length < 3) throw Exception('Username minimal 3 karakter');
    if (password.length < 6) throw Exception('Password minimal 6 karakter');
    
    _currentUser = User(id: 'u_${DateTime.now().millisecondsSinceEpoch}', username: username, email: email);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', _currentUser!.id);
    await prefs.setString('username', _currentUser!.username);
    await prefs.setString('email', _currentUser!.email);
    
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  Future<void> addRecipe(Recipe recipe) async {
    await Future.delayed(const Duration(seconds: 1));
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  Future<void> editRecipe(Recipe updatedRecipe) async {
    await Future.delayed(const Duration(seconds: 1));
    final index = _recipes.indexWhere((r) => r.id == updatedRecipe.id);
    if (index != -1) {
      _recipes[index] = updatedRecipe;
      notifyListeners();
    }
  }

  Future<void> deleteRecipe(String recipeId) async {
    await Future.delayed(const Duration(seconds: 1));
    _recipes.removeWhere((r) => r.id == recipeId);
    notifyListeners();
  }

  Future<void> updateProfile(String username, String? bio, String? photoUrl) async {
    await Future.delayed(const Duration(seconds: 1));
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(username: username, bio: bio, photoUrl: photoUrl);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('username', username);
      
      for (var i = 0; i < _recipes.length; i++) {
        if (_recipes[i].userId == _currentUser!.id) {
          _recipes[i] = _recipes[i].copyWith(username: username);
        }
      }
      
      notifyListeners();
    }
  }
}
