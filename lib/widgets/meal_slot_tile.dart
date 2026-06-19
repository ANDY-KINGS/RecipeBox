import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/recipe_provider.dart';

class MealSlotTile extends StatelessWidget {
  final String? recipeId;
  final String slotName;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const MealSlotTile({
    super.key,
    required this.recipeId,
    required this.slotName,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (recipeId != null) {
      final recipe = context
          .read<RecipeProvider>()
          .recipes
          .where((r) => r.id == recipeId)
          .firstOrNull;

      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          leading: recipe != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    recipe.imageUrl,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 40,
                      height: 40,
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.restaurant, size: 20),
                    ),
                  ),
                )
              : const Icon(Icons.fastfood_outlined),
          title: Text(
            recipe?.name ?? 'Recipe',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            slotName,
            style: GoogleFonts.inter(fontSize: 11, color: Colors.grey),
          ),
          trailing: onClear != null
              ? IconButton(
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: onClear,
                  color: Colors.grey,
                )
              : null,
          onTap: onTap,
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.grey.shade400,
            style: BorderStyle.solid,
          ),
          color: isDark ? Colors.transparent : Colors.grey.shade50,
        ),
        child: Center(
          child: Text(
            '+ Add $slotName',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ),
      ),
    );
  }
}