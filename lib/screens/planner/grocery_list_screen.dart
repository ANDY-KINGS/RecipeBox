import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/grocery_provider.dart';
import '../../widgets/grocery_item_tile.dart';

class GroceryListScreen extends StatelessWidget {
  const GroceryListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final groceryProvider = context.watch<GroceryProvider>();
    final items = groceryProvider.groceryItems;

    return Scaffold(
      appBar: AppBar(
        title: Text('Grocery List',
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        actions: [
          if (items.isNotEmpty)
            TextButton(
              onPressed: () => groceryProvider.clearChecks(),
              child: Text('Clear All',
                  style: GoogleFonts.inter(color: const Color(0xFFE85D24))),
            ),
        ],
      ),
      body: items.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    'Your meal plan is empty.',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add some recipes first!',
                    style: GoogleFonts.inter(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return GroceryItemTile(
                  item: items[index],
                  onChanged: (_) => groceryProvider.toggleItem(index),
                );
              },
            ),
    );
  }
}