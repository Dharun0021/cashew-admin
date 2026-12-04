import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_table.dart';

import '../../core/widgets/custom_dialog.dart';
import '../../core/widgets/bulk_upload_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../providers/product_provider.dart';
import 'product_form_screen.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const int _itemsPerPage = 6;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).loadProducts();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  int _totalPages(int totalItems) {
    if (totalItems == 0) return 1;
    return (totalItems / _itemsPerPage).ceil();
  }

  List<T> _getPagedItems<T>(List<T> items) {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = (start + _itemsPerPage).clamp(0, items.length);
    return items.sublist(start, end);
  }

  void _goToPage(int page, int totalPages) {
    if (page < 1 || page > totalPages) return;
    setState(() => _currentPage = page);
  }

  void _showDeleteDialog(String id, String name) {
    showDialog(
      context: context,
      builder: (context) {
        return CustomDialog(
          title: 'Delete Product',
          isDestructive: true,
          content: Text('Are you sure you want to delete "$name" from the cashew catalog? This action is permanent.'),
          primaryButtonText: 'Delete Product',
          onPrimaryPressed: () async {
            final provider = Provider.of<ProductProvider>(context, listen: false);
            await provider.deleteProduct(id);
            if (context.mounted) {
              Navigator.pop(context);
              if (provider.errorMessage.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Product "$name" deleted successfully'),
                    backgroundColor: Colors.green,
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: ${provider.errorMessage}'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final allProducts = productProvider.products;

    // Clamp current page if products shrink (e.g. after delete)
    final totalPages = _totalPages(allProducts.length);
    if (_currentPage > totalPages) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _currentPage = totalPages);
      });
    }

    final pagedProducts = _getPagedItems(allProducts);
    final startIndex = (_currentPage - 1) * _itemsPerPage;

    if (productProvider.errorMessage.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${productProvider.errorMessage}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      });
    }

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          // Bulk Upload + Add Product buttons - Top Right
          Align(
            alignment: Alignment.centerRight,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                CustomButton(
                  text: 'Bulk Upload',
                  icon: Icons.upload_file_outlined,
                  type: CustomButtonType.secondary,
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => BulkUploadDialog(
                        title: 'Bulk Upload Products',
                        templateFileName: 'products_template.csv',
                        sampleCsv: 'productName,categoryName,amount,discountAmount,stock,kg,description,isFeatured,image\nPremium W180 Cashews,Whole Cashews,950,850,50,0.5,Hand-picked jumbo W180 cashews,true,',
                        endpointPath: '/bulk/products',
                        onSuccess: () => Provider.of<ProductProvider>(context, listen: false).loadProducts(),
                      ),
                    );
                  },
                ),
                CustomButton(
                  text: 'Add Product',
                  icon: Icons.add,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const ProductFormScreen()),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Main data table
          Expanded(
            child: productProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : CustomCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Table header
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                          child: Row(
                            children: [
                              const Flexible(
                                child: Text(
                                  'Product Catalog Listings',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (allProducts.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '${startIndex + 1}–${(startIndex + pagedProducts.length)} of ${allProducts.length}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Table body
                        Expanded(
                          child: allProducts.isEmpty
                              ? const EmptyState(
                                  title: 'No Products Found',
                                  description: 'No products in catalog. Create a new product to get started.',
                                  icon: Icons.shopping_basket_outlined,
                                )
                              : CustomTable(
                                  columns: [
                                    CustomTableColumn(title: 'Image', width: 60),
                                    CustomTableColumn(title: 'Product Name'),
                                    CustomTableColumn(title: 'Price', width: 100),
                                    CustomTableColumn(title: 'Actions', width: 100, alignment: Alignment.centerRight),
                                  ],
                                  rowCount: pagedProducts.length,
                                  cellBuilder: (context, rowIndex, colIndex) {
                                    final product = pagedProducts[rowIndex];
                                    switch (colIndex) {
                                      case 0:
                                        return ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: Image.network(
                                            product.image,
                                            width: 40,
                                            height: 40,
                                            cacheWidth: 120,
                                            cacheHeight: 120,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, _, __) => Container(
                                              width: 40,
                                              height: 40,
                                              color: AppColors.background,
                                              child: const Icon(Icons.image, color: AppColors.textLight),
                                            ),
                                          ),
                                        );
                                      case 1:
                                        return Text(
                                          product.name,
                                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        );
                                      case 2:
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              Formatters.formatCurrency(product.activePrice),
                                              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                            ),
                                            if (product.hasDiscount)
                                              Text(
                                                Formatters.formatCurrency(product.price),
                                                style: const TextStyle(
                                                  color: AppColors.textLight,
                                                  fontSize: 10,
                                                  decoration: TextDecoration.lineThrough,
                                                ),
                                              ),
                                          ],
                                        );
                                      case 3:
                                        return Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary, size: 20),
                                              onPressed: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => ProductFormScreen(product: product),
                                                  ),
                                                );
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                              onPressed: () => _showDeleteDialog(product.id, product.name),
                                            ),
                                          ],
                                        );
                                      default:
                                        return const Text('');
                                    }
                                  },
                                ),
                        ),

                        // Pagination footer
                        if (allProducts.isNotEmpty && totalPages > 1)
                          _PaginationBar(
                            currentPage: _currentPage,
                            totalPages: totalPages,
                            onPageChanged: (page) => _goToPage(page, totalPages),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Pagination Bar Widget (arrows only) ─────────────────────────────────────

class _PaginationBar extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const _PaginationBar({
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Previous arrow
          _ArrowButton(
            icon: Icons.chevron_left,
            enabled: currentPage > 1,
            onTap: () => onPageChanged(currentPage - 1),
          ),

          const SizedBox(width: 16),

          // Page indicator
          Text(
            'Page $currentPage / $totalPages',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),

          const SizedBox(width: 16),

          // Next arrow
          _ArrowButton(
            icon: Icons.chevron_right,
            enabled: currentPage < totalPages,
            onTap: () => onPageChanged(currentPage + 1),
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _ArrowButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: enabled ? AppColors.border : AppColors.border.withValues(alpha: 0.4),
          ),
        ),
        child: Icon(
          icon,
          size: 22,
          color: enabled ? AppColors.textSecondary : AppColors.textLight,
        ),
      ),
    );
  }
}
