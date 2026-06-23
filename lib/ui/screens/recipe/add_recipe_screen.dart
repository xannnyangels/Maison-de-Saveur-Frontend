import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../data/models/recipe.dart';
import '../../../data/services/api_service.dart';
import '../recipe/recipe_detail_screen.dart';

class AddRecipeScreen extends StatefulWidget {
  final Recipe? recipeToEdit;
  const AddRecipeScreen({super.key, this.recipeToEdit});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();
  
  late List<TextEditingController> _ingredients;
  late List<TextEditingController> _steps;
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final recipe = widget.recipeToEdit;
    _titleController = TextEditingController(text: recipe?.title ?? '');
    _descController = TextEditingController(text: recipe?.description ?? '');
    
    if (recipe != null) {
      _ingredients = recipe.ingredients.map((i) => TextEditingController(text: i)).toList();
      _steps = recipe.steps.map((s) => TextEditingController(text: s)).toList();
    } else {
      _ingredients = [TextEditingController()];
      _steps = [TextEditingController()];
    }
  }

  bool get _isFormValid => (_imageFile != null || widget.recipeToEdit?.imageUrl != null) && _titleController.text.trim().isNotEmpty;

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery, 
      imageQuality: 70, 
      maxWidth: 1080,
    );
    if (picked != null) {
      setState(() => _imageFile = picked);
    }
  }

  void _addIngredient() => setState(() => _ingredients.add(TextEditingController()));

  void _addStep() => setState(() => _steps.add(TextEditingController()));

  Future<void> _uploadRecipe() async {
    if (!_isFormValid) return;
    
    setState(() => _isLoading = true);
    
    try {
      final apiService = Provider.of<ApiService>(context, listen: false);
      
      final cleanIngredients = _ingredients.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
      final cleanSteps = _steps.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();

      if (widget.recipeToEdit != null) {
        final updatedRecipe = widget.recipeToEdit!.copyWith(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          ingredients: cleanIngredients,
          steps: cleanSteps,
        );
        await apiService.editRecipe(updatedRecipe, newImageFile: _imageFile);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Resep berhasil diperbarui!')));
          Navigator.pop(context); // Go back to Profile
        }
      } else {
        if (_imageFile == null) return; // Harus ada gambar untuk resep baru
        final newRecipe = Recipe(
          id: '', // Diabaikan oleh backend
          userId: '',
          username: '',
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          imageUrl: '',
          ingredients: cleanIngredients,
          steps: cleanSteps,
          createdAt: DateTime.now(),
        );
        await apiService.addRecipe(newRecipe, _imageFile!);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Resep berhasil diupload!')));
          Navigator.pop(context); // Kembali ke feed atau profil
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    for (var c in _ingredients) { c.dispose(); }
    for (var c in _steps) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipeToEdit != null ? 'Edit Resep' : 'Tambah Resep'),
        centerTitle: true,
      ),
      body: AbsorbPointer(
        absorbing: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Picker
              GestureDetector(
                onTap: _pickImage,
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: _imageFile != null || widget.recipeToEdit?.imageUrl != null
                        ? Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: _imageFile != null 
                                    ? (kIsWeb 
                                        ? Image.network(_imageFile!.path, fit: BoxFit.cover) 
                                        : Image.file(File(_imageFile!.path), fit: BoxFit.cover))
                                    : Image.network(widget.recipeToEdit!.imageUrl, fit: BoxFit.cover),
                              ),
                              const Positioned(
                                top: 8,
                                right: 8,
                                child: CircleAvatar(
                                  backgroundColor: Colors.white70,
                                  radius: 16,
                                  child: Icon(Icons.edit, size: 16, color: Colors.black87),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt_outlined, size: 48, color: Theme.of(context).colorScheme.primary),
                              const SizedBox(height: 12),
                              Text(
                                'Tap untuk pilih foto masakan',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // Text Fields
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'JUDUL RESEP'),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _descController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'DESKRIPSI SINGKAT',
                  alignLabelWithHint: true,
                ),
              ),
              
              const SizedBox(height: 48),
              Text('Bahan-Bahan', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              
              // Ingredients List (Reorderable)
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex -= 1;
                    final item = _ingredients.removeAt(oldIndex);
                    _ingredients.insert(newIndex, item);
                  });
                },
                children: _ingredients.asMap().entries.map((entry) {
                  final index = entry.key;
                  final controller = entry.value;
                  return Row(
                    key: ValueKey(controller),
                    children: [
                      ReorderableDragStartListener(
                        index: index,
                        child: const Padding(
                          padding: EdgeInsets.fromLTRB(0, 16, 8, 16),
                          child: Icon(Icons.drag_indicator, color: Colors.grey),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: TextFormField(
                            controller: controller,
                            decoration: const InputDecoration(
                              hintText: 'Contoh: 1 Ekor Ayam Kampung',
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.grey),
                        onPressed: () {
                          if (_ingredients.length > 1) {
                            setState(() {
                              _ingredients.remove(controller);
                            });
                          } else {
                            controller.clear();
                          }
                        },
                      ),
                    ],
                  );
                }).toList(),
              ),
              
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addIngredient,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Bahan'),
                ),
              ),
              
              const SizedBox(height: 48),
              Text('Langkah Memasak', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              
              // Steps List (Reorderable)
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorder: (oldIndex, newIndex) {
                  setState(() {
                    if (newIndex > oldIndex) newIndex -= 1;
                    final item = _steps.removeAt(oldIndex);
                    _steps.insert(newIndex, item);
                  });
                },
                children: _steps.asMap().entries.map((entry) {
                  final index = entry.key;
                  final controller = entry.value;
                  return Row(
                    key: ValueKey(controller),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ReorderableDragStartListener(
                        index: index,
                        child: const Padding(
                          padding: EdgeInsets.fromLTRB(0, 24, 8, 16),
                          child: Icon(Icons.drag_indicator, color: Colors.grey),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 18, right: 8),
                        child: Text('${index + 1}.', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: TextFormField(
                            controller: controller,
                            maxLines: null,
                            minLines: 2,
                            decoration: const InputDecoration(
                              hintText: 'Tuliskan instruksi...',
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Colors.grey),
                          onPressed: () {
                            if (_steps.length > 1) {
                              setState(() {
                                _steps.remove(controller);
                              });
                            } else {
                              controller.clear();
                            }
                          },
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
              
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _addStep,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Langkah'),
                ),
              ),
              
              const SizedBox(height: 64),
              ElevatedButton(
                onPressed: _isFormValid ? _uploadRecipe : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading 
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(widget.recipeToEdit != null ? 'SIMPAN PERUBAHAN' : 'UPLOAD RESEP'),
              ),
              const SizedBox(height: 32), // Safe bottom margin
            ],
          ),
        ),
      ),
    );
  }
}
