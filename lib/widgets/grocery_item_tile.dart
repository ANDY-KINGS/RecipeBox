import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/grocery_item_model.dart';

class GroceryItemTile extends StatelessWidget {
  final GroceryItemModel item;
  final ValueChanged<bool?>? onChanged;

  const GroceryItemTile({
    super.key,
    required this.item,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: item.isChecked,
      onChanged: onChanged,
      title: Text(
        '${item.totalAmount.toStringAsFixed(1)} ${item.unit} ${item.name}',
        style: GoogleFonts.inter(
          fontSize: 14,
          decoration: item.isChecked ? TextDecoration.lineThrough : null,
          color: item.isChecked ? Colors.grey : null,
        ),
      ),
      activeColor: const Color(0xFFE85D24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}