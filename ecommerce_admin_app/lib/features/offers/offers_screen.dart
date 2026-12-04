import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/custom_table.dart';
import '../../core/widgets/custom_dialog.dart';
import '../../core/widgets/bulk_upload_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../providers/offer_provider.dart';
import 'offer_form_screen.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  static const int _itemsPerPage = 6;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OfferProvider>(context, listen: false).loadOffers();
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

  void _showDeleteDialog(String id, String heading) {
    showDialog(
      context: context,
      builder: (context) {
        return CustomDialog(
          title: 'Delete Offer',
          isDestructive: true,
          content: Text('Are you sure you want to delete offer "$heading"? This action is permanent.'),
          primaryButtonText: 'Delete Offer',
          onPrimaryPressed: () async {
            final provider = Provider.of<OfferProvider>(context, listen: false);
            await provider.deleteOffer(id);
            if (context.mounted) {
              Navigator.pop(context);
              if (provider.errorMessage.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Offer "$heading" deleted successfully'),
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
    final offerProvider = Provider.of<OfferProvider>(context);
    final allOffers = offerProvider.offers;

    final totalPages = _totalPages(allOffers.length);
    if (_currentPage > totalPages) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _currentPage = totalPages);
      });
    }

    final pagedOffers = _getPagedItems(allOffers);
    final startIndex = (_currentPage - 1) * _itemsPerPage;

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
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
                        title: 'Bulk Upload Offers',
                        templateFileName: 'offers_template.csv',
                        sampleCsv: 'offerHeading,code,discount,description,validTill,isActive,image\nFestive Cashew Sale,FESTIVE15,15% OFF,Flat 15% off on all cashew packs,2026-12-31,true,',
                        endpointPath: '/bulk/offers',
                        onSuccess: () => Provider.of<OfferProvider>(context, listen: false).loadOffers(),
                      ),
                    );
                  },
                ),
                CustomButton(
                  text: 'Add Offer',
                  icon: Icons.add,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const OfferFormScreen()),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: offerProvider.isLoading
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
                                  'Offer Campaigns',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (allOffers.isNotEmpty) ...[
                                const SizedBox(width: 8),
                                Text(
                                  '${startIndex + 1}–${(startIndex + pagedOffers.length)} of ${allOffers.length}',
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
                          child: allOffers.isEmpty
                              ? const EmptyState(
                                  title: 'No Offers Found',
                                  description: 'Create a new offer banner/coupon to display on the store.',
                                  icon: Icons.local_offer_outlined,
                                )
                              : CustomTable(
                                  columns: [
                                    CustomTableColumn(title: 'Image', width: 60),
                                    CustomTableColumn(title: 'Offer Title'),
                                    CustomTableColumn(title: 'Code/Discount', width: 140),
                                    CustomTableColumn(title: 'Products Included', width: 150),
                                    CustomTableColumn(title: 'Actions', width: 100, alignment: Alignment.centerRight),
                                  ],
                                  rowCount: pagedOffers.length,
                                  cellBuilder: (context, rowIndex, colIndex) {
                                    final offer = pagedOffers[rowIndex];
                                    switch (colIndex) {
                                      case 0:
                                        return ClipRRect(
                                          borderRadius: BorderRadius.circular(6),
                                          child: Image.network(
                                            offer.image,
                                            width: 40,
                                            height: 40,
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, _, __) => Container(
                                              width: 40,
                                              height: 40,
                                              color: AppColors.background,
                                              child: const Icon(Icons.local_offer, color: AppColors.textLight),
                                            ),
                                          ),
                                        );
                                      case 1:
                                        return Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              offer.heading,
                                              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              offer.description,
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
                                              offer.code ?? 'NO CODE',
                                              style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              offer.discount ?? 'Special Discount',
                                              style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                            ),
                                          ],
                                        );
                                      case 3:
                                        return Text(
                                          '${offer.products.length} Products',
                                          style: const TextStyle(color: AppColors.textSecondary),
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
                                                    builder: (context) => OfferFormScreen(offer: offer),
                                                  ),
                                                );
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                              onPressed: () => _showDeleteDialog(offer.id, offer.heading),
                                            ),
                                          ],
                                        );
                                      default:
                                        return const Text('');
                                    }
                                  },
                                ),
                        ),
                        if (allOffers.isNotEmpty && totalPages > 1)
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
