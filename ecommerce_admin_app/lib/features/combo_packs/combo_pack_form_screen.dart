import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/custom_card.dart';
import '../../models/combo_model.dart';
import '../../models/product_model.dart';
import '../../providers/combo_provider.dart';
import '../../providers/product_provider.dart';

class ComboPackFormScreen extends StatefulWidget {
  final ComboModel? combo;

  const ComboPackFormScreen({Key? key, this.combo}) : super(key: key);

  @override
  State<ComboPackFormScreen> createState() => _ComboPackFormScreenState();
}

class _ComboPackFormScreenState extends State<ComboPackFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _originalPriceController;

  bool _isActive = true;
  File? _selectedImage;
  bool _isLoading = false;

  List<String> _selectedProductIds = [];

  @override
  void initState() {
    super.initState();
    final c = widget.combo;
    _titleController = TextEditingController(text: c?.title ?? '');
    _descriptionController = TextEditingController(text: c?.description ?? '');
    _priceController = TextEditingController(text: c?.price.toString() ?? '');
    _originalPriceController = TextEditingController(text: c?.originalPrice?.toString() ?? '');
    _isActive = c?.isActive ?? true;

    if (c != null) {
      _selectedProductIds = c.products.map((p) => p.id).toList();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).loadProducts();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _originalPriceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  void _showProductSelector(List<ProductModel> allProducts) {
    showDialog(
      context: context,
      builder: (context) {
        List<String> tempSelected = List.from(_selectedProductIds);
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Select Combo Products'),
              content: SizedBox(
                width: 450,
                height: 400,
                child: allProducts.isEmpty
                    ? const Center(child: Text('No products available.'))
                    : ListView.builder(
                        itemCount: allProducts.length,
                        itemBuilder: (context, index) {
                          final product = allProducts[index];
                          final isChecked = tempSelected.contains(product.id);
                          return CheckboxListTile(
                            title: Text(product.name),
                            subtitle: Text('SKU: ${product.sku}'),
                            secondary: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.network(
                                product.image,
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(Icons.image),
                              ),
                            ),
                            value: isChecked,
                            onChanged: (val) {
                              setDialogState(() {
                                if (val == true) {
                                  tempSelected.add(product.id);
                                } else {
                                  tempSelected.remove(product.id);
                                }
                              });
                            },
                          );
                        },
                      ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _selectedProductIds = tempSelected;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _handleSave() async {
    if (_formKey.currentState!.validate()) {
      if (widget.combo == null && _selectedImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a combo pack image')),
        );
        return;
      }

      if (_selectedProductIds.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select at least one product for the combo')),
        );
        return;
      }

      final comboProvider = Provider.of<ComboProvider>(context, listen: false);

      setState(() => _isLoading = true);

      try {
        final double price = double.parse(_priceController.text.trim());
        final double? originalPrice = _originalPriceController.text.trim().isNotEmpty
            ? double.parse(_originalPriceController.text.trim())
            : null;

        if (widget.combo == null) {
          await comboProvider.addComboPack(
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            productIds: _selectedProductIds,
            price: price,
            originalPrice: originalPrice,
            isActive: _isActive,
            imageFile: _selectedImage!,
          );
        } else {
          await comboProvider.editComboPack(
            id: widget.combo!.id,
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            productIds: _selectedProductIds,
            price: price,
            originalPrice: originalPrice,
            isActive: _isActive,
            imageFile: _selectedImage,
          );
        }

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.combo == null ? 'Combo Pack created successfully!' : 'Combo Pack updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving combo pack: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final allProducts = productProvider.allProducts;
    final isEditing = widget.combo != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modify Combo Pack' : 'New Combo Pack Registration'),
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Modify Combo Pack details' : 'Combo Pack Information',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 24),
                        
                        CustomTextField(
                          labelText: 'Combo Title',
                          hintText: 'e.g. Family Value Pack',
                          controller: _titleController,
                          validator: (value) => value!.isEmpty ? 'Combo title is required' : null,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          labelText: 'Combo Description',
                          hintText: 'e.g. Assortment of roasted, raw, and spiced cashews',
                          controller: _descriptionController,
                          validator: (value) => value!.isEmpty ? 'Combo description is required' : null,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          labelText: 'Bundle Price (\$)',
                          hintText: 'e.g. 29.99',
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value!.isEmpty) return 'Combo price is required';
                            if (double.tryParse(value) == null) return 'Enter a valid number';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          labelText: 'Original Price (\$)',
                          hintText: 'e.g. 39.99 (optional)',
                          controller: _originalPriceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value!.isNotEmpty && double.tryParse(value) == null) {
                              return 'Enter a valid number';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),

                        // Products selector
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Included Products', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          subtitle: Text('${_selectedProductIds.length} products selected'),
                          trailing: CustomButton(
                            text: 'Select Products',
                            onPressed: () => _showProductSelector(allProducts),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Combo Image
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Combo Pack Image',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              width: double.infinity,
                              height: 180,
                              decoration: BoxDecoration(
                                border: Border.all(color: AppColors.border, width: 2),
                                borderRadius: BorderRadius.circular(8),
                                color: AppColors.background,
                              ),
                              child: _selectedImage != null
                                  ? Stack(
                                      children: [
                                        Image.file(
                                          _selectedImage!,
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                        Positioned(
                                          bottom: 8,
                                          right: 8,
                                          child: GestureDetector(
                                            onTap: _pickImage,
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius: BorderRadius.circular(50),
                                              ),
                                              child: const Icon(Icons.edit, color: Colors.white, size: 16),
                                            ),
                                          ),
                                        ),
                                      ],
                                    )
                                  : (widget.combo?.image != null && widget.combo!.image.isNotEmpty
                                      ? Stack(
                                          children: [
                                            Image.network(
                                              widget.combo!.image,
                                              width: double.infinity,
                                              height: double.infinity,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => const Center(
                                                child: Icon(Icons.image_not_supported, size: 40, color: AppColors.textLight),
                                              ),
                                            ),
                                            Positioned(
                                              bottom: 8,
                                              right: 8,
                                              child: GestureDetector(
                                                onTap: _pickImage,
                                                child: Container(
                                                  padding: const EdgeInsets.all(8),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.primary,
                                                    borderRadius: BorderRadius.circular(50),
                                                  ),
                                                  child: const Icon(Icons.edit, color: Colors.white, size: 16),
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      : GestureDetector(
                                          onTap: _pickImage,
                                          child: const Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(Icons.cloud_upload_outlined, size: 48, color: AppColors.textLight),
                                              SizedBox(height: 12),
                                              Text(
                                                'Click to upload combo image',
                                                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
                                              ),
                                            ],
                                          ),
                                        )),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            'Active Combo Pack',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                          subtitle: const Text(
                            'Display this bundle on the web store',
                            style: TextStyle(fontSize: 12),
                          ),
                          value: _isActive,
                          activeColor: AppColors.primary,
                          onChanged: (val) {
                            setState(() {
                              _isActive = val;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      CustomButton(
                        text: 'Cancel',
                        type: CustomButtonType.outlined,
                        onPressed: _isLoading ? null : () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 16),
                      CustomButton(
                        text: _isLoading
                            ? (isEditing ? 'Saving...' : 'Publishing...')
                            : (isEditing ? 'Save Changes' : 'Publish Combo'),
                        onPressed: _isLoading ? null : _handleSave,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
