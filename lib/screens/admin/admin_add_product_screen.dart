import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import '../../config/constants.dart';
import '../../services/api_service.dart';
import '../../widgets/shared_widgets.dart';

class AdminAddProductScreen extends StatefulWidget {
  const AdminAddProductScreen({super.key});
  @override
  State<AdminAddProductScreen> createState() => _AdminAddProductScreenState();
}

class _AdminAddProductScreenState extends State<AdminAddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameC = TextEditingController();
  final _descC = TextEditingController();
  final _priceC = TextEditingController();
  final _discountC = TextEditingController();
  final _stockC = TextEditingController();
  final _brandC = TextEditingController();
  final _imageC = TextEditingController();
  String? _selectedCategory;
  List<dynamic> _categories = [];
  bool _isFeatured = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    final result = await ApiService().get(ApiConstants.categories);
    if (result['success'] == true && mounted) {
      setState(() => _categories = result['data']['categories'] ?? []);
    }
  }

  @override
  void dispose() {
    _nameC.dispose(); _descC.dispose(); _priceC.dispose();
    _discountC.dispose(); _stockC.dispose(); _brandC.dispose(); _imageC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(title: const Text('Add Product')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _field(_nameC, 'Product Name', validator: true),
              _field(_descC, 'Description', maxLines: 3, validator: true),
              Row(children: [
                Expanded(child: _field(_priceC, 'Price', type: TextInputType.number, validator: true)),
                const SizedBox(width: 12),
                Expanded(child: _field(_discountC, 'Discount Price', type: TextInputType.number)),
              ]),
              Row(children: [
                Expanded(child: _field(_stockC, 'Stock', type: TextInputType.number, validator: true)),
                const SizedBox(width: 12),
                Expanded(child: _field(_brandC, 'Brand')),
              ]),
              _field(_imageC, 'Image URL'),
              const SizedBox(height: 8),

              // Category dropdown
              const Text('Category', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: AppColors.bgSurface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    hint: const Text('Select Category', style: TextStyle(color: AppColors.textHint)),
                    dropdownColor: AppColors.bgSecondary,
                    isExpanded: true,
                    items: _categories.map((c) => DropdownMenuItem<String>(
                      value: c['_id'],
                      child: Text(c['name'], style: const TextStyle(color: AppColors.textPrimary)),
                    )).toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Featured toggle
              SwitchListTile(
                value: _isFeatured,
                onChanged: (v) => setState(() => _isFeatured = v),
                title: const Text('Featured Product', style: TextStyle(color: AppColors.textPrimary)),
                activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
                thumbColor: WidgetStatePropertyAll(AppColors.primary),
                tileColor: AppColors.bgCard,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              const SizedBox(height: 24),

              GradientButton(
                text: 'Create Product',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String hint, {TextInputType? type, int maxLines = 1, bool validator = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: type,
        maxLines: maxLines,
        style: const TextStyle(color: AppColors.textPrimary),
        decoration: InputDecoration(hintText: hint),
        validator: validator ? (v) => v == null || v.isEmpty ? 'Required' : null : null,
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields and select a category'), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _isLoading = true);
    final body = {
      'name': _nameC.text,
      'description': _descC.text,
      'price': double.tryParse(_priceC.text) ?? 0,
      'discountPrice': double.tryParse(_discountC.text) ?? 0,
      'stock': int.tryParse(_stockC.text) ?? 0,
      'brand': _brandC.text,
      'category': _selectedCategory,
      'isFeatured': _isFeatured,
      'images': _imageC.text.isNotEmpty ? [_imageC.text] : [],
    };

    final result = await ApiService().post(ApiConstants.adminProducts, body: body, auth: true);
    setState(() => _isLoading = false);

    if (result['success'] == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product created!'), backgroundColor: AppColors.success),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Failed'), backgroundColor: AppColors.error),
      );
    }
  }
}
