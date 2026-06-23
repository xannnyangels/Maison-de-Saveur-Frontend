import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../data/services/api_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<ApiService>(context, listen: false).currentUser;
    _usernameController = TextEditingController(text: user?.username ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  bool get _hasChanges {
    final user = Provider.of<ApiService>(context, listen: false).currentUser;
    return _imageFile != null || 
           _usernameController.text.trim() != user?.username || 
           _bioController.text.trim() != (user?.bio ?? '');
  }

  bool get _isFormValid => _usernameController.text.trim().isNotEmpty;

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 800,
    );
    if (picked != null) {
      setState(() => _imageFile = picked);
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      await apiService.updateProfile(
        _usernameController.text.trim(), 
        _bioController.text.trim(), 
        photoFile: _imageFile,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil berhasil diperbarui')));
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<ApiService>(context, listen: false).currentUser;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil'),
        centerTitle: true,
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal', style: TextStyle(color: Colors.grey)),
        ),
        leadingWidth: 80,
      ),
      body: AbsorbPointer(
        absorbing: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Avatar with Edit Button
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 64,
                        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                        backgroundImage: _imageFile != null 
                            ? (kIsWeb 
                                ? NetworkImage(_imageFile!.path) 
                                : FileImage(File(_imageFile!.path)) as ImageProvider)
                            : (user?.photoUrl != null ? NetworkImage(user!.photoUrl!) : null),
                        child: (_imageFile == null && user?.photoUrl == null) 
                            ? const Icon(Icons.person, size: 64, color: Colors.grey)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              Text(
                'Info Publik',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '─── ✦ ───',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.secondary.withOpacity(0.6),
                      letterSpacing: 4,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 48),
              
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'USERNAME'),
                onChanged: (_) => setState(() {}),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Username tidak boleh kosong';
                  return null;
                },
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
              const SizedBox(height: 24),
              
              TextFormField(
                controller: _bioController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'BIO SINGKAT',
                  alignLabelWithHint: true,
                  hintText: 'Ceritakan sedikit tentang dirimu...',
                ),
                onChanged: (_) => setState(() {}),
              ),
              
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: (_isFormValid && _hasChanges && !_isLoading) ? _saveProfile : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('SIMPAN PERUBAHAN'),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Theme.of(context).dividerColor),
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                ),
                child: const Text('BATAL'),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}
