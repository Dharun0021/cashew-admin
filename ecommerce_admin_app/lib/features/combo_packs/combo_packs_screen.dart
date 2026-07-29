import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_table.dart';
import '../../core/widgets/custom_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../providers/combo_provider.dart';
import 'combo_pack_form_screen.dart';

class ComboPacksScreen extends StatefulWidget {
  const ComboPacksScreen({super.key});

  @override
  State<ComboPacksScreen> createState() => _ComboPacksScreenState();
}

class _ComboPacksScreenState extends State<ComboPacksScreen> {
  static const int _itemsPerPage = 6;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ComboProvider>(context, listen: false).loadCombos();
    });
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

  void _showDeleteDialog(String id, String title) {
    showDialog(
      context: context,
      builder: (context) {
        return CustomDialog(
          title: 'Delete Combo Pack',
          isDestructive: true,
          content: Text('Are you sure you want to delete combo pack "$title"? This action is permanent.'),
          primaryButtonText: 'Delete Combo',
          onPrimaryPressed: () async {
            final provider = Provider.of<ComboProvider>(context, listen: false);
            await provider.deleteComboPack(id);
            if (context.mounted) {
              Navigator.pop(context);
              if (provider.errorMessage.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Combo Pack "$title" deleted successfully'),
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
    final comboProvider = Provider.of<ComboProvider>(context);
    final allCombos = comboProvider.combos;

    final totalPages = _totalPages(allCombos.length);
    if (_currentPage > totalPages) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _currentPage = totalPages);
      });
    }

    final pagedCombos = _getPagedItems(allCombos);
    final startIndex = (_currentPage - 1) * _itemsPerPage;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: CustomButton(
              text: 'Add Combo Pack',
              icon: Icons.add,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ComboPackFormScreen()),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: comboProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : CustomCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                          child: Row(
                            children: [
                              const Flexible(
                                child: Text(
                                  'Combo Pack Bundles',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (allCombos.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '${startIndex + 1}–${(startIndex + pagedCombos.length)} of ${allCombos.length}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Expanded(
                          child: allCombos.isEmpty
                              ? const EmptyState(
                                  title: 'No Combo Packs Found',
                                  description: 'Create a new combo pack bundle with multiple products and a set price.',
                                  icon: Icons.auto_awesome_motion_outlined,
                                )
                              : CustomTable(
                                  columns: [
                                    CustomTableColumn(title: 'Image', width: 60),
                                    CustomTableColumn(title: 'Combo Title'),
                                    CustomTableColumn(title: 'Price', width: 120),
                                    CustomTableColumn(title: 'Products Included', width: 180),
                                    CustomTableColumn(title: 'Actions', width: 100, alignment: Alignment.centerRight),
                                  ],
                                  rowCount: pagedCombos.length,
                                  cellBuilder: (context, rowIndex, colIndex) {
                                    final combo = pagedCombos[rowIndex];
                                    switch (colIndex) {
                                      case 0:
                                        return ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: Image.network(
                                            combo.image,
                                            width: 40,
                                            height: 40,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, _, __) => Container(
                                              width: 40,
                                              height: 40,
                                              color: AppColors.background,
                                              child: const Icon(Icons.shopping_bag, color: AppColors.textLight),
                                            ),
                                          ),
                                        );
                                      case 1:
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              combo.title,
                                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              combo.description,
                                              style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        );
                                      case 2:
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              Formatters.formatCurrency(combo.price),
                                              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                            ),
                                            if (combo.originalPrice != null && combo.originalPrice! > combo.price)
                                              Text(
                                                Formatters.formatCurrency(combo.originalPrice!),
                                                style: const TextStyle(
                                                  color: AppColors.textLight,
                                                  fontSize: 10,
                                                  decoration: TextDecoration.lineThrough,
                                                ),
                                              ),
                                          ],
                                        );
                                      case 3:
                                        return Text(
                                          combo.products.map((p) => p.name).join(', '),
                                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        );
                                      case 4:
                                        return Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit_outlined, color: AppColors.textSecondary, size: 20),
                                              onPressed: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) => ComboPackFormScreen(combo: combo),
                                                  ),
                                                );
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                              onPressed: () => _showDeleteDialog(combo.id, combo.title),
                                            ),
                                          ],
                                        );
                                      default:
                                        return const Text('');
                                    }
                                  },
                                ),
                        ),
                        if (allCombos.isNotEmpty && totalPages > 1)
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
          _ArrowButton(
            icon: Icons.chevron_left,
            enabled: currentPage > 1,
            onTap: () => onPageChanged(currentPage - 1),
          ),
          const SizedBox(width: 16),
          Text(
            'Page $currentPage / $totalPages',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 16),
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
