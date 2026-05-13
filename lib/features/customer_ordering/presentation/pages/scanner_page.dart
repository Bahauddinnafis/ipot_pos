import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'menu_page.dart';
import '../../domain/repositories/customer_ordering_repository.dart';
import 'package:ipot_pos/core/widgets/error_dialog.dart';

String? parseTableIdFromQr(String rawValue) {
  final normalized = rawValue.trim();
  final uri = Uri.tryParse(normalized);
  if (uri == null) {
    return null;
  }

  if (uri.scheme != 'ipot') {
    return null;
  }

  if (uri.authority == 'table' && uri.pathSegments.length == 1) {
    final tableId = uri.pathSegments.first.trim();
    return tableId.isEmpty ? null : tableId;
  }

  final pathSegments = uri.pathSegments;
  if (pathSegments.length != 2 || pathSegments.first != 'table') {
    return null;
  }

  final tableId = pathSegments.last.trim();
  return tableId.isEmpty ? null : tableId;
}

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  final TextEditingController _manualController = TextEditingController(
    text: 'ipot://table/T001',
  );
  final FocusNode _manualFocus = FocusNode();
  final MobileScannerController _scannerController = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    facing: CameraFacing.back,
  );

  bool _isHandling = false;

  @override
  void dispose() {
    _manualController.dispose();
    _manualFocus.dispose();
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _openMenu(String rawValue) async {
    final tableId = parseTableIdFromQr(rawValue);
    if (tableId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid QR code. Use this format: ipot://table/T001'),
        ),
      );
      return;
    }

    if (_isHandling) return;
    _isHandling = true;
    try {
      // Verify the table exists before navigating
      await context.read<CustomerOrderingRepository>().fetchMenu(tableId);
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => MenuPage(tableId: tableId)),
      );
    } catch (error) {
      if (!mounted) return;
      await showErrorDialog(
        context,
        title: 'Table not found',
        message: 'The QR refers to table "$tableId" which is not available.',
        secondaryLabel: 'Enter manually',
        onSecondary: () {
          try {
            _manualFocus.requestFocus();
            _manualController.selection = TextSelection(baseOffset: 0, extentOffset: _manualController.text.length);
          } catch (_) {}
        },
      );
    } finally {
      // small delay to avoid duplicate scans immediately
      await Future<void>.delayed(const Duration(milliseconds: 300));
      _isHandling = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[Color(0xFFF5F7FB), Color(0xFFE0F2F1)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: <Widget>[
              const SizedBox(height: 12),
              Text(
                'IPOT POS',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Scan a table QR code to open the restaurant menu. This app is a simple demo of the full customer ordering flow.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 24),
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: AspectRatio(
                  aspectRatio: 0.82,
                  child: MobileScanner(
                    controller: _scannerController,
                    onDetect: (capture) {
                      if (_isHandling) {
                        return;
                      }
                      if (capture.barcodes.isEmpty) {
                        return;
                      }
                      final barcode = capture.barcodes.first;
                      final rawValue = barcode.rawValue;
                      if (rawValue == null) {
                        return;
                      }
                      _isHandling = true;
                      _openMenu(rawValue);
                      Future<void>.delayed(const Duration(seconds: 1), () {
                        _isHandling = false;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Or try it manually',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _manualController,
                        focusNode: _manualFocus,
                        decoration: const InputDecoration(
                          labelText: 'QR payload',
                          hintText: 'ipot://table/T001',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => _openMenu(_manualController.text),
                        icon: const Icon(Icons.qr_code_scanner),
                        label: const Text('Open table menu'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}