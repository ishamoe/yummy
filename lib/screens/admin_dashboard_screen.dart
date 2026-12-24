import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/l10n/app_strings.dart';
import '../core/theme/app_theme.dart';
import '../models/recipe.dart';
import '../providers/app_state.dart';
import 'admin_recipe_form_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _seeding = false;

  Future<void> _confirmDelete(BuildContext context, Recipe recipe) async {
    final s = AppStrings.of(context);
    final state = context.read<AppState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.t('delete_recipe')),
        content: Text(s.t('delete_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.t('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.t('delete')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await state.deleteRecipe(recipe.id);
    }
  }

  Future<void> _seedSamples() async {
    final s = AppStrings.of(context);
    setState(() => _seeding = true);
    try {
      await context.read<AppState>().seedSamplesToFirestore();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.accent,
            content: Text(s.t('seed_success')),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final s = AppStrings.of(context);
    final recipes = state.allRecipesAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('admin_panel')),
        actions: [
          IconButton(
            tooltip: s.t('seed_samples'),
            onPressed: _seeding ? null : _seedSamples,
            icon: _seeding
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.cloud_upload_outlined),
          ),
          IconButton(
            tooltip: s.t('sign_out'),
            onPressed: () async {
              await state.signOutAdmin();
              if (context.mounted) Navigator.of(context).pop();
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AdminRecipeFormScreen(),
          ),
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text(s.t('new_recipe')),
      ),
      body: Column(
        children: [
          if (state.isDemoAdmin)
            Container(
              width: double.infinity,
              color: Colors.amber.withValues(alpha: 0.16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                s.t('status_demo'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.amber.shade900,
                ),
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              itemCount: recipes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: SizedBox(
                        width: 56,
                        height: 56,
                        child: recipe.imageUrl.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: recipe.imageUrl,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => Container(
                                  color: AppTheme.primary.withValues(alpha: 0.2),
                                  child: const Icon(Icons.restaurant_rounded),
                                ),
                              )
                            : Container(
                                color: AppTheme.primary.withValues(alpha: 0.2),
                                child: const Icon(Icons.restaurant_rounded),
                              ),
                      ),
                    ),
                    title: Text(
                      recipe.title.forLocale(state.localeCode),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${s.t('cat_${recipe.category}')} • ${recipe.totalTimeMinutes} ${s.t('min')}'
                      '${recipe.isFeatured ? ' • ★' : ''}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  AdminRecipeFormScreen(existing: recipe),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.red,
                          ),
                          onPressed: () => _confirmDelete(context, recipe),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
