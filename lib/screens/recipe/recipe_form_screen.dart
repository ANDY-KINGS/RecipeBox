import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/recipe_model.dart';
import '../../models/ingredient_model.dart';
import '../../providers/recipe_provider.dart';
import '../../providers/user_provider.dart';

class RecipeFormScreen extends StatefulWidget {
  final RecipeModel? recipe;

  const RecipeFormScreen({super.key, required this.recipe});

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _prepTimeCtrl = TextEditingController();
  final _cookTimeCtrl = TextEditingController();
  final _servingsCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _caloriesCtrl = TextEditingController();
  final _proteinCtrl = TextEditingController();
  final _carbsCtrl = TextEditingController();
  final _fatCtrl = TextEditingController();
  final _fiberCtrl = TextEditingController();
  final _sodiumCtrl = TextEditingController();

  String _category = 'Dinner';
  bool _isExotic = false;
  bool _isUploading = false;
  String _imageUrl = '';
  List<IngredientModel> _ingredients = [];
  List<TextEditingController> _stepControllers = [];

  final _categories = ['Breakfast', 'Lunch', 'Dinner', 'Snack', 'Dessert'];
  final _units = ['g', 'kg', 'ml', 'l', 'pcs', 'tbsp', 'tsp', 'cup'];

  final _picker = ImagePicker();
  final _uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    if (widget.recipe != null) {
      final r = widget.recipe!;
      _nameCtrl.text = r.name;
      _descriptionCtrl.text = r.description;
      _prepTimeCtrl.text = r.prepTime.toString();
      _cookTimeCtrl.text = r.cookTime.toString();
      _servingsCtrl.text = r.servings.toString();
      _category = r.category;
      _isExotic = r.isExotic;
      _priceCtrl.text = r.price > 0 ? r.price.toStringAsFixed(0) : '';
      _imageUrl = r.imageUrl;
      _ingredients = r.ingredients.map((i) => IngredientModel(name: i.name, amount: i.amount, unit: i.unit)).toList();
      _stepControllers = r.steps.map((s) => TextEditingController(text: s)).toList();
      _caloriesCtrl.text = r.calories > 0 ? r.calories.toStringAsFixed(0) : '';
      _proteinCtrl.text = r.protein > 0 ? r.protein.toStringAsFixed(1) : '';
      _carbsCtrl.text = r.carbs > 0 ? r.carbs.toStringAsFixed(1) : '';
      _fatCtrl.text = r.fat > 0 ? r.fat.toStringAsFixed(1) : '';
      _fiberCtrl.text = r.fiber > 0 ? r.fiber.toStringAsFixed(1) : '';
      _sodiumCtrl.text = r.sodium > 0 ? r.sodium.toStringAsFixed(0) : '';
    }
    if (_ingredients.isEmpty) {
      _ingredients.add(const IngredientModel(name: '', amount: 0, unit: 'g'));
    }
    if (_stepControllers.isEmpty) {
      _stepControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descriptionCtrl.dispose();
    _prepTimeCtrl.dispose();
    _cookTimeCtrl.dispose();
    _servingsCtrl.dispose();
    _priceCtrl.dispose();
    _caloriesCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    _fiberCtrl.dispose();
    _sodiumCtrl.dispose();
    for (final c in _stepControllers) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1200);
    if (picked == null) return;

    setState(() => _isUploading = true);
    try {
      final uri = Uri.parse('https://api.cloudinary.com/v1_1/${dotenv.env['CLOUDINARY_CLOUD_NAME']}/image/upload');
      final request = http.MultipartRequest('POST', uri);
      request.fields['upload_preset'] = dotenv.env['CLOUDINARY_UPLOAD_PRESET'] ?? '';
      request.files.add(await http.MultipartFile.fromPath('file', picked.path));

      final response = await request.send();
      final body = await response.stream.bytesToString();
      final data = jsonDecode(body);

      if (data['secure_url'] != null) {
        setState(() => _imageUrl = data['secure_url']);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Image upload failed: $e'), backgroundColor: Colors.red.shade700),
        );
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imageUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Please add an image'), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    final validIngredients = _ingredients.where((ing) => ing.name.trim().isNotEmpty && ing.amount > 0).toList();
    if (validIngredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Please add at least one ingredient'), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    final validSteps = _stepControllers.map((c) => c.text.trim()).where((s) => s.isNotEmpty).toList();
    if (validSteps.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Please add at least one instruction step'), backgroundColor: Colors.red.shade700),
      );
      return;
    }

    final userProvider = context.read<UserProvider>();
    final recipeProvider = context.read<RecipeProvider>();

    final recipe = RecipeModel(
      id: widget.recipe?.id ?? _uuid.v4(),
      name: _nameCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      imageUrl: _imageUrl,
      category: _category,
      createdBy: widget.recipe?.createdBy ?? userProvider.currentUser!.uid,
      ingredients: validIngredients,
      steps: validSteps,
      prepTime: int.tryParse(_prepTimeCtrl.text) ?? 0,
      cookTime: int.tryParse(_cookTimeCtrl.text) ?? 0,
      servings: int.tryParse(_servingsCtrl.text) ?? 1,
      createdAt: widget.recipe?.createdAt ?? DateTime.now(),
      calories: double.tryParse(_caloriesCtrl.text) ?? 0,
      protein: double.tryParse(_proteinCtrl.text) ?? 0,
      carbs: double.tryParse(_carbsCtrl.text) ?? 0,
      fat: double.tryParse(_fatCtrl.text) ?? 0,
      fiber: double.tryParse(_fiberCtrl.text) ?? 0,
      sodium: double.tryParse(_sodiumCtrl.text) ?? 0,
      isExotic: _isExotic,
      price: _isExotic ? (double.tryParse(_priceCtrl.text) ?? 0) : 0,
      accessCount: widget.recipe?.accessCount ?? 0,
    );

    try {
      if (widget.recipe == null) {
        await recipeProvider.addRecipe(recipe);
      } else {
        await recipeProvider.updateRecipe(recipe);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving recipe: $e'), backgroundColor: Colors.red.shade700),
        );
      }
    }
  }

  Future<void> _deleteRecipe() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Recipe', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: const Text('Are you sure? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: GoogleFonts.inter(color: Colors.red.shade700)),
          ),
        ],
      ),
    );
    if (confirmed == true && widget.recipe != null) {
      if (!mounted) return;
      try {
        await context.read<RecipeProvider>().deleteRecipe(widget.recipe!.id);
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error deleting recipe: $e'), backgroundColor: Colors.red.shade700),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final orange = const Color(0xFFE85D24);
    final isEdit = widget.recipe != null;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 1,
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded)),
        title: Text(isEdit ? 'Edit Recipe' : 'Add Recipe', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600)),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(backgroundColor: orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
              child: Text('Publish', style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Recipe Cover
                _buildSectionHeader('Recipe Cover', Icons.image_outlined),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey, width: 1),
                    ),
                    child: _isUploading
                        ? const Center(child: CircularProgressIndicator())
                        : _imageUrl.isEmpty
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.add_a_photo_rounded, size: 32),
                                  const SizedBox(height: 8),
                                  Text('Upload Image', style: GoogleFonts.inter()),
                                ],
                              )
                            : Image.network(_imageUrl, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 32),

                // General Information
                _buildSectionHeader('General Information', Icons.info_outline_rounded),
                const SizedBox(height: 16),
                _buildTextField('Recipe Name', 'e.g. Wagyu Beef Tataki', _nameCtrl),
                const SizedBox(height: 16),
                _buildTextField('Description', 'Describe your recipe...', _descriptionCtrl, maxLines: 3),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildDropdown('Category', _categories, _category, (v) => setState(() => _category = v!))),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTextField('Servings', '4', _servingsCtrl, keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildTextField('Prep Time', '15 min', _prepTimeCtrl, keyboardType: TextInputType.number)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTextField('Cook Time', '30 min', _cookTimeCtrl, keyboardType: TextInputType.number)),
                  ],
                ),
                const SizedBox(height: 32),

                // Exotic Recipe
                Container(
                  decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey, width: 1)),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Exotic Recipe', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text('Charge users to unlock', style: GoogleFonts.inter(fontSize: 12)),
                            ],
                          ),
                          Switch(value: _isExotic, onChanged: (v) => setState(() => _isExotic = v), activeThumbColor: orange),
                        ],
                      ),
                      if (_isExotic) ...[
                        const SizedBox(height: 16),
                        Divider(color: Colors.grey),
                        const SizedBox(height: 16),
                        _buildTextField('Price (KES)', '0.00', _priceCtrl, keyboardType: TextInputType.number),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Ingredients
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionHeader('Ingredients', Icons.format_list_bulleted_rounded, isInline: true),
                    TextButton.icon(
                      onPressed: () => setState(() => _ingredients.add(const IngredientModel(name: '', amount: 0, unit: 'g'))),
                      icon: Icon(Icons.add, size: 16, color: orange),
                      label: Text('Add', style: GoogleFonts.inter(color: orange)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ..._ingredients.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final ing = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            initialValue: ing.name,
                            decoration: InputDecoration(hintText: 'Name', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                            onChanged: (v) => _ingredients[idx] = ing.copyWith(name: v),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            initialValue: ing.amount > 0 ? ing.amount.toString() : '',
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(hintText: 'Amt', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                            onChanged: (v) => _ingredients[idx] = ing.copyWith(amount: double.tryParse(v) ?? 0),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: _units.contains(ing.unit) ? ing.unit : 'g',
                            isDense: true,
                            decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                            items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u, overflow: TextOverflow.ellipsis))).toList(),
                            onChanged: (v) => _ingredients[idx] = ing.copyWith(unit: v ?? 'g'),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red.shade400),
                          onPressed: () => setState(() => _ingredients.removeAt(idx)),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 32),

                // Instructions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildSectionHeader('Instructions', Icons.menu_book_rounded, isInline: true),
                    TextButton.icon(
                      onPressed: () => setState(() => _stepControllers.add(TextEditingController())),
                      icon: Icon(Icons.add, size: 16, color: orange),
                      label: Text('Add Step', style: GoogleFonts.inter(color: orange)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ..._stepControllers.asMap().entries.map((entry) {
                  final idx = entry.key;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(color: orange, shape: BoxShape.circle),
                          child: Center(
                            child: Text('${idx + 1}', style: GoogleFonts.inter(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: entry.value,
                            maxLines: 2,
                            decoration: InputDecoration(hintText: 'Step ${idx + 1}', border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red.shade400),
                          onPressed: () => setState(() {
                            _stepControllers.removeAt(idx);
                            entry.value.dispose();
                          }),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 32),

                // Nutrition
                _buildSectionHeader('Nutrition (per serving)', Icons.analytics_outlined),
                const SizedBox(height: 16),
                GridView.count(
                  shrinkWrap: true,
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 3,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _buildTextField('Calories', '450 kcal', _caloriesCtrl, keyboardType: TextInputType.number),
                    _buildTextField('Protein', '32g', _proteinCtrl, keyboardType: TextInputType.number),
                    _buildTextField('Carbs', '12g', _carbsCtrl, keyboardType: TextInputType.number),
                    _buildTextField('Fat', '28g', _fatCtrl, keyboardType: TextInputType.number),
                  ],
                ),
                const SizedBox(height: 32),

                if (isEdit)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _deleteRecipe,
                      icon: Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red.shade400),
                      label: Text('Delete Recipe', style: GoogleFonts.inter(color: Colors.red.shade400)),
                      style: OutlinedButton.styleFrom(side: BorderSide(color: Colors.red.shade400), padding: const EdgeInsets.symmetric(vertical: 14)),
                    ),
                  ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, {bool isInline = false}) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFFE85D24)),
        const SizedBox(width: 8),
        Text(title, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller,
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text, IconData? icon}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon, size: 18) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.grey)),
      ),
      validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
    );
  }
}
