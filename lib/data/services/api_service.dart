import 'dart:convert';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:image_picker/image_picker.dart'; // For XFile
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/recipe.dart';

class ApiService extends ChangeNotifier {
  // Base URL: Railway production URL
  final String baseUrl = 'https://maison-de-saveur-backend-production.up.railway.app';
  User? _currentUser;
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  String? _token;

  List<Recipe> _recipes = [];
  List<Recipe> get recipes => _recipes;

  List<Recipe> _myRecipes = [];
  List<Recipe> get myRecipes => _myRecipes;

  ApiService() {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    if (_token != null) {
      await fetchMe();
    }
    await fetchRecipes(); // Selalu load resep, baik guest maupun user login
    notifyListeners();
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // 1. AUTHENTICATION
  Future<void> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _token = data['token'];
      _currentUser = User(
        id: data['user']['id'],
        username: data['user']['username'],
        email: data['user']['email'],
        photoUrl: data['user']['profile_photo_url'],
        bio: data['user']['bio'],
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      
      notifyListeners();
      await fetchRecipes();
    } else {
      final error = jsonDecode(response.body)['error'] ?? 'Login gagal';
      throw Exception(error);
    }
  }

  Future<void> register(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'email': email, 'password': password}),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      _token = data['token'];
      _currentUser = User(
        id: data['user']['id'],
        username: data['user']['username'],
        email: data['user']['email'],
      );

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
      
      notifyListeners();
      await fetchRecipes();
    } else {
      final error = jsonDecode(response.body)['error'] ?? 'Registrasi gagal';
      throw Exception(error);
    }
  }

  Future<void> logout() async {
    _token = null;
    _currentUser = null;
    _recipes = [];
    _myRecipes = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }

  // 2. USERS
  Future<void> fetchMe() async {
    if (_token == null) return;
    try {
      final response = await http.get(Uri.parse('$baseUrl/users/me'), headers: _headers);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _currentUser = User(
          id: data['id'],
          username: data['username'],
          email: data['email'],
          photoUrl: data['profile_photo_url'],
          bio: data['bio'],
        );
        notifyListeners();
      } else {
        await logout(); // Token mungkin kedaluwarsa
      }
    } catch (e) {
      print('Error fetching profile: $e');
    }
  }

  Future<void> updateProfile(String username, String? bio, {XFile? photoFile}) async {
    // 1. Update text fields first
    final response = await http.put(
      Uri.parse('$baseUrl/users/me'),
      headers: _headers,
      body: jsonEncode({'username': username, 'bio': bio}),
    );

    if (response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['error'] ?? 'Gagal update profil');
    }

    // 2. Upload photo if exists
    if (photoFile != null) {
      var request = http.MultipartRequest('PUT', Uri.parse('$baseUrl/users/me/photo'));
      request.headers.addAll({'Authorization': 'Bearer $_token'});
      
      final bytes = await photoFile.readAsBytes();
      request.files.add(http.MultipartFile.fromBytes('photo', bytes, filename: photoFile.name));
      
      var streamedResponse = await request.send();
      var resp = await http.Response.fromStream(streamedResponse);
      
      if (resp.statusCode != 200) {
        throw Exception(jsonDecode(resp.body)['error'] ?? 'Gagal upload foto');
      }
    }

    await fetchMe();
  }

  Future<void> fetchMyRecipes() async {
    if (_token == null) return;
    final response = await http.get(Uri.parse('$baseUrl/users/me/recipes'), headers: _headers);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _myRecipes = (data['recipes'] as List).map((json) => _parseRecipe(json)).toList();
      notifyListeners();
    }
  }

  // 3. RECIPES
  Future<void> fetchRecipes() async {
    final response = await http.get(Uri.parse('$baseUrl/recipes'), headers: _headers);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _recipes = (data['recipes'] as List).map((json) => _parseRecipe(json)).toList();
      notifyListeners();
      if (_token != null) {
        await fetchMyRecipes(); // Refresh my recipes as well
      }
    }
  }

  Future<Recipe> getRecipe(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/recipes/$id'), headers: _headers);
    if (response.statusCode == 200) {
      return _parseRecipe(jsonDecode(response.body));
    } else {
      throw Exception('Gagal mengambil detail resep');
    }
  }

  Future<void> addRecipe(Recipe recipe, XFile imageFile) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/recipes'));
    request.headers.addAll({'Authorization': 'Bearer $_token'});
    
    request.fields['title'] = recipe.title;
    request.fields['description'] = recipe.description ?? '';
    request.fields['ingredients'] = jsonEncode(recipe.ingredients);
    request.fields['steps'] = jsonEncode(recipe.steps);
    
    final bytes = await imageFile.readAsBytes();
    request.files.add(http.MultipartFile.fromBytes('photo', bytes, filename: imageFile.name));
    
    var streamedResponse = await request.send();
    var resp = await http.Response.fromStream(streamedResponse);
    
    if (resp.statusCode != 201) {
      throw Exception(jsonDecode(resp.body)['error'] ?? 'Gagal upload resep');
    }
    
    await fetchRecipes();
  }

  Future<void> editRecipe(Recipe recipe, {XFile? newImageFile}) async {
    var request = http.MultipartRequest('PUT', Uri.parse('$baseUrl/recipes/${recipe.id}'));
    request.headers.addAll({'Authorization': 'Bearer $_token'});
    
    request.fields['title'] = recipe.title;
    request.fields['description'] = recipe.description ?? '';
    request.fields['ingredients'] = jsonEncode(recipe.ingredients);
    request.fields['steps'] = jsonEncode(recipe.steps);
    
    if (newImageFile != null) {
      final bytes = await newImageFile.readAsBytes();
      request.files.add(http.MultipartFile.fromBytes('photo', bytes, filename: newImageFile.name));
    }
    
    var streamedResponse = await request.send();
    var resp = await http.Response.fromStream(streamedResponse);
    
    if (resp.statusCode != 200) {
      throw Exception(jsonDecode(resp.body)['error'] ?? 'Gagal update resep');
    }
    
    await fetchRecipes();
  }

  Future<void> deleteRecipe(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/recipes/$id'), headers: _headers);
    if (response.statusCode != 200) {
      throw Exception(jsonDecode(response.body)['error'] ?? 'Gagal menghapus resep');
    }
    await fetchRecipes();
  }

  // Helper method to parse JSON into Recipe object
  Recipe _parseRecipe(Map<String, dynamic> json) {
    // In get all recipes, uploader info is nested. In my recipes, it might not be.
    String username = '';
    if (json['uploader'] != null) {
      username = json['uploader']['username'] ?? '';
    } else if (_currentUser != null && json['user_id'] == _currentUser!.id) {
      username = _currentUser!.username;
    }

    return Recipe(
      id: json['id'],
      userId: json['user_id'] ?? '',
      username: username,
      title: json['title'],
      description: json['description'],
      imageUrl: json['photo_url'],
      // detail view may have arrays of objects, feed view doesn't have them
      ingredients: json['ingredients'] != null 
          ? (json['ingredients'] as List).map((i) => i['name'] as String).toList() 
          : [],
      steps: json['steps'] != null 
          ? (json['steps'] as List).map((s) => s['instruction'] as String).toList() 
          : [],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now(),
    );
  }
}
