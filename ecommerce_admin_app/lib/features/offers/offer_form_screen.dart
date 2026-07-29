import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/custom_card.dart';
import '../../models/offer_model.dart';
import '../../models/product_model.dart';
import '../../providers/offer_provider.dart';
import '../../providers/product_provider.dart';

class OfferFormScreen extends StatefulWidget {
  final OfferModel? offer;

  const OfferFormScreen({Key? key, this.offer}) : super(key: key);

  @override
  State<OfferFormScreen> createState() => _OfferFormScreenState();
}

class _OfferFormScreenState extends State<OfferFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  late TextEditingController _headingController;
  late TextEditingController _descriptionController;
  late TextEditingController _discountController;
  late TextEditingController _codeController;

  DateTime? _selectedDate;
  bool _isActive = true;
  File? _selectedImage;
  bool _isLoading = false;

  List<String> _selectedProductIds = [];

  @override
  void initState() {
    super.initState();
    final o = widget.offer;
    _headingController = TextEditingController(text: o?.heading ?? '');
    _descriptionController = TextEditingController(text: o?.description ?? '');
    _discountController = TextEditingController(text: o?.discount ?? '');
    _codeController = TextEditingController(text: o?.code ?? '');
    _isActive = o?.isActive ?? true;
    _selectedDate = o?.validTill;

    if (o != null) {
      _selectedProductIds = o.products.map((p) => p.id).toList();
    }

    // Prefetch products so we have list ready for selection
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).loadProducts();
    });
  }

  @override
  void dispose() {
    _headingController.dispose();
    _descriptionController.dispose();
    _discountController.dispose();
    _codeController.dispose();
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

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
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
              title: const Text('Select Offer Products'),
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
      if (widget.offer == null && _selectedImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an offer image')),
        );
        return;
      }

      final offerProvider = Provider.of<OfferProvider>(context, listen: false);

      setState(() => _isLoading = true);

      try {
        if (widget.offer == null) {
          await offerProvider.addOffer(
            heading: _headingController.text.trim(),
            description: _descriptionController.text.trim(),
            productIds: _selectedProductIds,
            isActive: _isActive,
            discount: _discountController.text.trim().isNotEmpty ? _discountController.text.trim() : null,
            code: _codeController.text.trim().isNotEmpty ? _codeController.text.trim() : null,
            validTill: _selectedDate,
            imageFile: _selectedImage!,
          );
        } else {
          await offerProvider.editOffer(
            id: widget.offer!.id,
            heading: _headingController.text.trim(),
            description: _descriptionController.text.trim(),
            productIds: _selectedProductIds,
            isActive: _isActive,
            discount: _discountController.text.trim().isNotEmpty ? _discountController.text.trim() : null,
            code: _codeController.text.trim().isNotEmpty ? _codeController.text.trim() : null,
            validTill: _selectedDate,
            imageFile: _selectedImage,
          );
        }

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.offer == null ? 'Offer created successfully!' : 'Offer updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving offer: $e'),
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
    final isEditing = widget.offer != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modify Offer Info' : 'New Offer Registration'),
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
                          isEditing ? 'Modify Offer details' : 'Offer Information',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                        ),
                        const SizedBox(height: 24),
                        
                        CustomTextField(
                          labelText: 'Offer Heading',
                          hintText: 'e.g. Festival Special Discount',
                          controller: _headingController,
                          validator: (value) => value!.isEmpty ? 'Offer heading is required' : null,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          labelText: 'Offer Description',
                          hintText: 'e.g. Get 30% off on all gift boxes',
                          controller: _descriptionController,
                          validator: (value) => value!.isEmpty ? 'Offer description is required' : null,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          labelText: 'Discount Text',
                          hintText: 'e.g. 30% OFF (optional)',
                          controller: _discountController,
                        ),
                        const SizedBox(height: 16),

                        CustomTextField(
                          labelText: 'Coupon Code',
                          hintText: 'e.g. FESTIVAL30 (optional)',
                          controller: _codeController,
                        ),
                        const SizedBox(height: 16),

                        // Valid Till Picker
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Validity Period', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          subtitle: Text(_selectedDate != null 
                              ? 'Offer valid till: ${_selectedDate!.toLocal().toString().split(' ')[0]}'
                              : 'No end date (runs indefinitely)'),
                          trailing: CustomButton(
                            text: 'Select Date',
                            type: CustomButtonType.outlined,
                            onPressed: _selectDate,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Products selector
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Applicable Products', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                          subtitle: Text('${_selectedProductIds.length} products selected'),
                          trailing: CustomButton(
                            text: 'Select Products',
                            onPressed: () => _showProductSelector(allProducts),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Offer Image
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Offer Image Banner',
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
                                  : (widget.offer?.image != null && widget.offer!.image.isNotEmpty
                                      ? Stack(
                                          children: [
                                            Image.network(
                                              widget.offer!.image,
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
                                                'Click to upload offer banner',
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
                            'Active Campaign',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                          ),
                          subtitle: const Text(
                            'Make this campaign live on the store',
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
                            : (isEditing ? 'Save Changes' : 'Publish Offer'),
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
