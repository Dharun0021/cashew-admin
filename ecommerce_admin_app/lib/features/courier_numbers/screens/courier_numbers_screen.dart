import 'package:flutter/material.dart';
import '../../../core/config/env_config.dart';
import '../../../core/services/api_service.dart';
import '../../../core/constants/app_colors.dart';

class CourierNumbersScreen extends StatefulWidget {
  const CourierNumbersScreen({Key? key}) : super(key: key);

  @override
  State<CourierNumbersScreen> createState() => _CourierNumbersScreenState();
}

class _CourierNumbersScreenState extends State<CourierNumbersScreen> {
  final ApiService _apiService = ApiService();

  bool _isLoading = true;
  bool _isSubmitting = false;
  String _errorMessage = '';

  int _totalCount = 0;
  int _availableCount = 0;
  int _assignedCount = 0;
  bool _isLowCount = false;
  String? _alertMessage;

  List<dynamic> _courierNumbers = [];

  // Bulk add form controllers
  final TextEditingController _prefixController = TextEditingController(text: 'ST');
  final TextEditingController _startNumController = TextEditingController(text: '10001');
  final TextEditingController _countController = TextEditingController(text: '50');
  final TextEditingController _bulkTextController = TextEditingController();

  int _inputMode = 0; // 0 = Range Generator, 1 = Raw Text

  @override
  void initState() {
    super.initState();
    _fetchCourierData();
  }

  @override
  void dispose() {
    _prefixController.dispose();
    _startNumController.dispose();
    _countController.dispose();
    _bulkTextController.dispose();
    super.dispose();
  }

  Future<void> _fetchCourierData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final res = await _apiService.getSingle<Map<String, dynamic>>(
        '${EnvConfig.apiBaseUrl}/courier/admin/mappings',
        (json) => json,
      );

      if (res['success'] == true) {
        final List mappings = res['courierNumbers'] ?? [];
        final available = res['availableCount'] ?? 0;
        final isLow = res['isLowCount'] == true;

        setState(() {
          _courierNumbers = mappings;
          _availableCount = available;
          _totalCount = res['pagination']?['total'] ?? mappings.length;
          _assignedCount = _totalCount - _availableCount;
          _isLowCount = isLow;
          _alertMessage = isLow
              ? '⚠️ Warning: Low Courier Numbers Pool! Only $available numbers remaining.'
              : null;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = res['message'] ?? 'Failed to load courier data';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _handleBulkAdd() async {
    Map<String, dynamic> body = {};

    if (_inputMode == 0) {
      final prefix = _prefixController.text.trim();
      final start = int.tryParse(_startNumController.text.trim()) ?? 1;
      final count = int.tryParse(_countController.text.trim()) ?? 50;

      if (prefix.isEmpty) {
        _showSnackBar('Please enter a prefix (e.g. ST)', isError: true);
        return;
      }
      body = {
        'prefix': prefix,
        'start': start,
        'count': count,
      };
    } else {
      final rawText = _bulkTextController.text.trim();
      if (rawText.isEmpty) {
        _showSnackBar('Please enter courier numbers separated by commas or lines', isError: true);
        return;
      }
      final list = rawText
          .split(RegExp(r'[,\n]'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      body = {'numbers': list};
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final res = await _apiService.post<Map<String, dynamic>>(
        '${EnvConfig.apiBaseUrl}/courier/admin/bulk-add',
        body,
        (json) => json,
      );

      if (res['success'] == true) {
        _showSnackBar(res['message'] ?? 'Courier tracking numbers added!');
        _bulkTextController.clear();
        await _fetchCourierData();
      } else {
        _showSnackBar(res['message'] ?? 'Failed to add numbers', isError: true);
      }
    } catch (e) {
      _showSnackBar('Error adding courier numbers: $e', isError: true);
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header / Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Courier Tracking Numbers',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Manage bulk tracking numbers pool & view order mappings',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _fetchCourierData,
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Low Inventory Alert Banner
          if (_isLowCount || _alertMessage != null)
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.shade700, width: 1.5),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.amber, size: 28),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LOW COURIER NUMBERS ALERT',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _alertMessage ??
                              'Only $_availableCount tracking numbers left! Please add more numbers to prevent delay in order dispatching.',
                          style: TextStyle(color: Colors.amber.shade900),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Metrics Summary Cards (responsive for mobile & desktop)
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 600) {
                return Column(
                  children: [
                    _buildMetricCard('Total Numbers', '$_totalCount', Icons.local_shipping, Colors.blue, expand: false),
                    const SizedBox(height: 12),
                    _buildMetricCard('Available Pool', '$_availableCount', Icons.check_circle_outline, Colors.green, expand: false),
                    const SizedBox(height: 12),
                    _buildMetricCard('Assigned to Orders', '$_assignedCount', Icons.assignment_turned_in, Colors.orange, expand: false),
                  ],
                );
              }
              return Row(
                children: [
                  _buildMetricCard('Total Numbers', '$_totalCount', Icons.local_shipping, Colors.blue),
                  const SizedBox(width: 16),
                  _buildMetricCard('Available Pool', '$_availableCount', Icons.check_circle_outline, Colors.green),
                  const SizedBox(width: 16),
                  _buildMetricCard('Assigned to Orders', '$_assignedCount', Icons.assignment_turned_in, Colors.orange),
                ],
              );
            },
          ),
          const SizedBox(height: 32),

          // Bulk Addition Section Card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.add_task, color: AppColors.primary),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Bulk Add Courier Numbers',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Mode Toggle (Wrap avoids horizontal overflow on mobile)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Auto Range (ST10001 - ST10050)'),
                        selected: _inputMode == 0,
                        onSelected: (val) => setState(() => _inputMode = 0),
                      ),
                      ChoiceChip(
                        label: const Text('Paste Comma / Newline List'),
                        selected: _inputMode == 1,
                        onSelected: (val) => setState(() => _inputMode = 1),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (_inputMode == 0) ...[
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _prefixController,
                            decoration: const InputDecoration(
                              labelText: 'Tracking Prefix',
                              hintText: 'ST',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _startNumController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Start Number',
                              hintText: '10001',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _countController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Quantity (Count)',
                              hintText: '50',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    TextField(
                      controller: _bulkTextController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Paste Courier Numbers',
                        hintText: 'ST10001, ST10002, ST10003...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _handleBulkAdd,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.cloud_upload),
                    label: Text(_isSubmitting ? 'Adding Numbers...' : 'Add Courier Numbers to Pool'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      backgroundColor: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Mapped Orders & Courier List
          const Text(
            'Courier Numbers & Mapped Orders',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          if (_isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
          else if (_errorMessage.isNotEmpty)
            Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red)))
          else if (_courierNumbers.isEmpty)
            const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No courier numbers added yet.')))
          else
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Tracking Number', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Mapped Order #', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Customer Details', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Assigned Date', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: _courierNumbers.map<DataRow>((item) {
                    final isAssigned = item['status'] == 'assigned';
                    final order = item['assignedOrderId'];
                    final orderNum = item['assignedOrderNumber'] ?? (order != null ? order['orderNumber'] : '-');
                    final customerName = order != null && order['shippingAddress'] != null
                        ? order['shippingAddress']['fullName'] ?? 'Customer'
                        : '-';
                    final assignedDate = item['assignedAt'] != null
                        ? DateTime.parse(item['assignedAt']).toLocal().toString().split('.')[0]
                        : '-';

                    return DataRow(
                      cells: [
                        DataCell(Text(
                          item['trackingNumber'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        )),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isAssigned ? Colors.orange.shade100 : Colors.green.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              isAssigned ? 'Assigned' : 'Available',
                              style: TextStyle(
                                color: isAssigned ? Colors.orange.shade900 : Colors.green.shade900,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        DataCell(Text(orderNum.isNotEmpty ? orderNum : '-')),
                        DataCell(Text(customerName)),
                        DataCell(Text(assignedDate)),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon, Color color, {bool expand = true}) {
    final card = Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return expand ? Expanded(child: card) : card;
  }
}
