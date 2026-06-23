import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/recipe.dart';
import '../../../data/services/api_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe; // Ini resep awal (summary dari feed)
  
  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Future<Recipe> _recipeFuture;

  @override
  void initState() {
    super.initState();
    // Fetch full recipe details on load
    _recipeFuture = Provider.of<ApiService>(context, listen: false).getRecipe(widget.recipe.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Content Scroll
          FutureBuilder<Recipe>(
            future: _recipeFuture,
            builder: (context, snapshot) {
              // Sementara loading, tampilkan resep summary
              final displayRecipe = snapshot.hasData ? snapshot.data! : widget.recipe;

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Full-bleed Photo with Hero
                    Hero(
                      tag: 'recipe_image_${displayRecipe.id}',
                      child: AspectRatio(
                        aspectRatio: 4 / 3,
                        child: Image.network(
                          displayRecipe.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: Colors.grey[300]),
                        ),
                      ),
                    ),
                    
                    // Details
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Hero(
                            tag: 'recipe_title_${displayRecipe.id}',
                            child: Material(
                              color: Colors.transparent,
                              child: Text(
                                displayRecipe.title, 
                                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  height: 1.1,
                                )
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Uploader row
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 14,
                                backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                child: Icon(
                                  Icons.person,
                                  size: 18,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                displayRecipe.username,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                          
                          if (displayRecipe.description != null && displayRecipe.description!.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            Text(
                              displayRecipe.description!, 
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.85),
                                height: 1.6,
                              )
                            ),
                          ],
                          
                          const SizedBox(height: 40),
                          const Divider(),
                          const SizedBox(height: 40),

                          if (snapshot.connectionState == ConnectionState.waiting)
                            const Center(child: Padding(
                              padding: EdgeInsets.all(32.0),
                              child: CircularProgressIndicator(),
                            ))
                          else if (snapshot.hasError)
                            Center(child: Text('Gagal memuat resep: ${snapshot.error}'))
                          else ...[
                            // Ingredients
                            Text('Bahan-Bahan', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 24),
                            ...displayRecipe.ingredients.map((ingredient) => Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6.0),
                                    child: Icon(Icons.circle, size: 6, color: Theme.of(context).colorScheme.primary),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(ingredient, style: Theme.of(context).textTheme.bodyLarge)),
                                ],
                              ),
                            )),
                            
                            const SizedBox(height: 40),
                            const Divider(),
                            const SizedBox(height: 40),
                            
                            // Steps
                            Text('Langkah Memasak', style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 24),
                            ...displayRecipe.steps.asMap().entries.map((entry) => Padding(
                              padding: const EdgeInsets.only(bottom: 24.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${entry.key + 1}.', 
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Theme.of(context).colorScheme.secondary,
                                      fontSize: 24,
                                    )
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 2.0),
                                      child: Text(entry.value, style: Theme.of(context).textTheme.bodyLarge),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                            
                            const SizedBox(height: 48),
                          ],
                          const SizedBox(height: 48),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
          ),
          
          // Floating Back Button Overlay
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back),
                color: Theme.of(context).colorScheme.onSurface,
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
