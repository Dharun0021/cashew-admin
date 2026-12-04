import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';
import '../constants/app_colors.dart';
import '../services/session_guard.dart';
import '../services/token_store.dart';
import 'custom_button.dart';

class BulkUploadDialog extends StatefulWidget {
  final String title;
  final String templateFileName;
  final String sampleCsv;
  final String endpointPath;
  final VoidCallback onSuccess;

  const BulkUploadDialog({
    Key? key,
    required this.title,
    required this.templateFileName,
    required this.sampleCsv,
    required this.endpointPath,
    required this.onSuccess,
  }) : super(key: key);

  @override
  State<BulkUploadDialog> createState() => _BulkUploadDialogState();
}

class _BulkUploadDialogState extends State<BulkUploadDialog> {
  bool _isUploading = false;
  String? _statusMessage;
  bool _isError = false;
  String? _selectedFileName;
  List<Map<String, dynamic>> _parsedRows = [];

  Future<Directory> _getTargetDir() async {
    if (!kIsWeb && Platform.isAndroid) {
      final dl = Directory('/storage/emulated/0/Download');
      if (await dl.exists()) return dl;
    }
    return Directory.systemTemp;
  }

  Future<void> _downloadTemplate() async {
    if (kIsWeb) {
      setState(() {
        _isError = true;
        _statusMessage = 'Template download to device storage is supported on Android/Desktop.';
      });
      return;
    }

    try {
      final dir = await _getTargetDir();
      final file = File('${dir.path}${Platform.pathSeparator}${widget.templateFileName}');
      await file.writeAsBytes(utf8.encode('\uFEFF${widget.sampleCsv}'), flush: true);
      if (mounted) {
        setState(() {
          _isError = false;
          _statusMessage = 'Template saved to Downloads: ${widget.templateFileName}';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isError = true;
          _statusMessage = 'Failed to save template: $e';
        });
      }
    }
  }

  Future<void> _pickCsvFile() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.any,
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final picked = result.files.single;
      if (!picked.name.toLowerCase().endsWith('.csv')) {
        setState(() {
          _isError = true;
          _statusMessage = 'Please select a .csv file (selected: ${picked.name})';
        });
        return;
      }
      String rawText;
      if (picked.bytes != null) {
        rawText = utf8.decode(picked.bytes!, allowMalformed: true);
      } else if (picked.path != null) {
        rawText = await File(picked.path!).readAsString();
      } else {
        setState(() {
          _isError = true;
          _statusMessage = 'Could not read selected file.';
        });
        return;
      }

      if (rawText.startsWith('\uFEFF')) {
        rawText = rawText.substring(1);
      }

      final rows = _parseCsv(rawText);
      if (mounted) {
        setState(() {
          _selectedFileName = picked.name;
          _parsedRows = rows;
          _isError = rows.isEmpty;
          _statusMessage = rows.isEmpty
              ? '${picked.name} has no data rows. Fill rows in Excel and save.'
              : '${picked.name} ready (${rows.length} rows)';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isError = true;
          _statusMessage = 'Failed to pick file: $e';
        });
      }
    }
  }

  List<String> _splitCsvLine(String line) {
    final result = <String>[];
    final current = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          current.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        result.add(current.toString().trim());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    result.add(current.toString().trim());
    return result;
  }

  List<Map<String, dynamic>> _parseCsv(String raw) {
    final lines = raw
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    if (lines.length < 2) return [];
    final headers = _splitCsvLine(lines.first);
    final rows = <Map<String, dynamic>>[];

    for (int i = 1; i < lines.length; i++) {
      final values = _splitCsvLine(lines[i]);
      final row = <String, dynamic>{};
      for (int c = 0; c < headers.length; c++) {
        row[headers[c]] = c < values.length ? values[c] : '';
      }
      rows.add(row);
    }
    return rows;
  }

  Future<void> _uploadRows() async {
    if (_parsedRows.isEmpty) {
      setState(() {
        _isError = true;
        _statusMessage = 'Please choose a filled CSV file first.';
      });
      return;
    }

    setState(() {
      _isUploading = true;
      _statusMessage = null;
    });

    try {
      final response = await http
          .post(
            Uri.parse('${EnvConfig.apiBaseUrl}${widget.endpointPath}'),
            headers: TokenStore.authHeaders(),
            body: jsonEncode({'rows': _parsedRows}),
          )
          .timeout(Duration(seconds: EnvConfig.apiTimeout));

      SessionGuard.handleUnauthorized(response.statusCode);
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && data['success'] == true) {
        final inserted = data['inserted'] ?? 0;
        final skipped = data['skipped'] ?? 0;
        widget.onSuccess();
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Bulk upload complete: $inserted added, $skipped skipped'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        setState(() {
          _isError = true;
          _statusMessage = data['message']?.toString() ?? 'Upload failed';
        });
      }
    } catch (e) {
      setState(() {
        _isError = true;
        _statusMessage = 'Upload error: $e';
      });
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: AppColors.surface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                '1. Download the CSV template & fill rows in Excel\n2. Choose the saved CSV file and tap Upload to DB',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),

              CustomButton(
                text: 'Download Template (.csv)',
                icon: Icons.download_rounded,
                type: CustomButtonType.secondary,
                onPressed: _downloadTemplate,
              ),
              const SizedBox(height: 10),

              CustomButton(
                text: _selectedFileName == null
                    ? 'Choose CSV File from Device'
                    : 'Change File ($_selectedFileName)',
                icon: Icons.folder_open_outlined,
                type: CustomButtonType.secondary,
                onPressed: _pickCsvFile,
              ),

              if (_statusMessage != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _isError ? Colors.red.shade50 : Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusMessage!,
                    style: TextStyle(
                      fontSize: 12,
                      color: _isError ? AppColors.error : Colors.green.shade900,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  CustomButton(
                    text: 'Cancel',
                    type: CustomButtonType.text,
                    onPressed: _isUploading ? null : () => Navigator.pop(context),
                  ),
                  CustomButton(
                    text: _isUploading ? 'Uploading...' : 'Upload to DB',
                    icon: Icons.cloud_upload_outlined,
                    isLoading: _isUploading,
                    onPressed: _uploadRows,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}