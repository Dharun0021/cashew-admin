import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_card.dart';
import '../../core/widgets/status_badge.dart';
import '../../providers/customer_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/product_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({Key? key}) : super(key: key);

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool _isExporting = false;
  String? _lastExportPath;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderProvider>(context, listen: false).loadOrders();
      Provider.of<ProductProvider>(context, listen: false).loadProducts();
      Provider.of<CustomerProvider>(context, listen: false).loadCustomers();
    });
  }

  String _csvEscape(Object? value) {
    final s = (value ?? '').toString().replaceAll('"', '""');
    return '"$s"';
  }

  Future<void> _exportExcelCsv(
    OrderProvider orderProvider,
    ProductProvider productProvider,
    CustomerProvider customerProvider,
  ) async {
    setState(() => _isExporting = true);
    try {
      final orders = orderProvider.orders;
      final products = productProvider.allProducts;
      final customers = customerProvider.customers;
      final deliveredRevenue = orderProvider.deliveredOrders
          .fold<double>(0.0, (sum, o) => sum + o.totalAmount);
      final totalStockUnits =
          products.fold<double>(0.0, (sum, p) => sum + p.stock);

      final sb = StringBuffer();
      // UTF-8 BOM for clean opening in Microsoft Excel
      sb.write('\uFEFF');

      // Section 1: Revenue & Summary
      sb.writeln('SECTION 1: REVENUE & BUSINESS SUMMARY');
      sb.writeln('Metric,Value');
      sb.writeln('${_csvEscape("Total Revenue (Non-Cancelled)")},${_csvEscape(orderProvider.totalRevenue.toStringAsFixed(2))}');
      sb.writeln('${_csvEscape("Delivered Revenue")},${_csvEscape(deliveredRevenue.toStringAsFixed(2))}');
      sb.writeln('${_csvEscape("Total Orders")},${orders.length}');
      sb.writeln('${_csvEscape("Delivered Orders")},${orderProvider.deliveredOrders.length}');
      sb.writeln('${_csvEscape("Pending Orders")},${orderProvider.pendingOrders.length}');
      sb.writeln('${_csvEscape("Total Customers")},${customers.length}');
      sb.writeln('${_csvEscape("Total Products")},${products.length}');
      sb.writeln('${_csvEscape("Total Stock Available (KG)")},${totalStockUnits.toStringAsFixed(2)}');
      sb.writeln('');

      // Section 2: Customer & Order Details
      sb.writeln('SECTION 2: ORDERS & CUSTOMER DETAILS');
      sb.writeln('Order Number,Date,Customer Name,Email,Phone,Items Ordered,Order Status,Payment Status,Amount (INR)');
      for (final o in orders) {
        final itemsText = o.items
            .map((i) => '${i.productName} x${i.quantity}')
            .join('; ');
        sb.writeln([
          _csvEscape(o.orderNumber),
          _csvEscape(o.date.split('T').first),
          _csvEscape(o.customerName),
          _csvEscape(o.customerEmail),
          _csvEscape(o.customerPhone),
          _csvEscape(itemsText),
          _csvEscape(o.status),
          _csvEscape(o.paymentStatus),
          o.totalAmount.toStringAsFixed(2),
        ].join(','));
      }
      sb.writeln('');

      // Section 3: Product Stock Details
      sb.writeln('SECTION 3: PRODUCT STOCK DETAILS');
      sb.writeln('Product Name,SKU,Category,Price (INR),Stock Left (KG),Status');
      for (final p in products) {
        sb.writeln([
          _csvEscape(p.name),
          _csvEscape(p.sku),
          _csvEscape(p.category),
          (p.discountPrice != null && p.discountPrice! > 0 ? p.discountPrice! : p.price).toStringAsFixed(2),
          p.stock,
          _csvEscape(p.status),
        ].join(','));
      }

      if (kIsWeb) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Excel CSV export is supported on Android/Desktop app.')),
          );
        }
        return;
      }

      final dateTag = DateTime.now().toIso8601String().split('T').first;
      final fileName = 'SMS_Cashews_Report_$dateTag.csv';

      Directory targetDir;
      final androidDownloads = Directory('/storage/emulated/0/Download');
      if (Platform.isAndroid && await androidDownloads.exists()) {
        targetDir = androidDownloads;
      } else {
        targetDir = Directory.systemTemp;
      }

      final file = File('${targetDir.path}${Platform.pathSeparator}$fileName');
      await file.writeAsBytes(utf8.encode(sb.toString()), flush: true);

      setState(() => _lastExportPath = file.path);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Excel CSV saved: ${file.path}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final productProvider = context.watch<ProductProvider>();
    final customerProvider = context.watch<CustomerProvider>();

    final orders = orderProvider.orders;
    final products = productProvider.allProducts;
    final customers = customerProvider.customers;
    final totalStock = products.fold<double>(0.0, (sum, p) => sum + p.stock);
    final lowStockCount = products.where((p) => p.stock <= 10).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header + Download Excel Button
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Business Reports & Export',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Revenue, customer orders, and remaining stock in one view',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ],
              ),
              CustomButton(
                text: _isExporting ? 'Exporting...' : 'Download Excel (.csv)',
                icon: Icons.download_rounded,
                isLoading: _isExporting,
                onPressed: () => _exportExcelCsv(
                  orderProvider,
                  productProvider,
                  customerProvider,
                ),
              ),
            ],
          ),

          if (_lastExportPath != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Text(
                'Saved to: $_lastExportPath (Open in Excel or Google Sheets)',
                style: TextStyle(fontSize: 12, color: Colors.green.shade900),
              ),
            ),
          ],

          const SizedBox(height: 20),

          // Summary Cards
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 600;
              final cards = [
                _summaryCard('Total Revenue', Formatters.formatCurrency(orderProvider.totalRevenue), '${orderProvider.deliveredOrders.length} delivered', Icons.currency_rupee, Colors.deepPurple),
                _summaryCard('Orders', '${orders.length}', '${orderProvider.pendingOrders.length} pending', Icons.shopping_bag_outlined, Colors.blue),
                _summaryCard('Customers', '${customers.length}', 'Registered buyers', Icons.people_outline, Colors.teal),
                _summaryCard('Stock Left', '${totalStock == totalStock.roundToDouble() ? totalStock.toInt() : totalStock.toStringAsFixed(1)} kg', '$lowStockCount low/out of stock', Icons.inventory_2_outlined, Colors.orange),
              ];
              if (isNarrow) {
                return GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.45,
                  children: cards,
                );
              }
              return Row(
                children: cards
                    .map((c) => Expanded(child: Padding(padding: const EdgeInsets.only(right: 12), child: c)))
                    .toList(),
              );
            },
          ),

          const SizedBox(height: 24),

          // Customer & Order Details Section
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Customer Orders (${orders.length})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 12),
                if (orders.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('No orders recorded yet.', style: TextStyle(color: AppColors.textSecondary)),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: orders.length > 20 ? 20 : orders.length,
                    separatorBuilder: (_, __) => const Divider(height: 16),
                    itemBuilder: (context, index) {
                      final o = orders[index];
                      final itemsSummary = o.items.map((i) => '${i.productName} x${i.quantity}').join(', ');
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${o.customerName} • #${o.orderNumber}',
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  itemsSummary.isEmpty ? 'No items' : itemsSummary,
                                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                Formatters.formatCurrency(o.totalAmount),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              StatusBadge(status: o.status),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Remaining Stock Section
          CustomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Remaining Stock (${products.length} Products)',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 12),
                if (products.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Text('No products found.', style: TextStyle(color: AppColors.textSecondary)),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    separatorBuilder: (_, __) => const Divider(height: 14),
                    itemBuilder: (context, index) {
                      final p = products[index];
                      return Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.name,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${p.category} • ${Formatters.formatCurrency(p.discountPrice != null && p.discountPrice! > 0 ? p.discountPrice! : p.price)}',
                                  style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${p.stockKgLabel} left',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: p.stock <= 0
                                  ? AppColors.error
                                  : p.stock <= 10
                                      ? Colors.orange.shade800
                                      : Colors.green.shade700,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(String title, String value, String sub, IconData icon, Color color) {
    return CustomCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            sub,
            style: const TextStyle(fontSize: 11, color: AppColors.textLight),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
