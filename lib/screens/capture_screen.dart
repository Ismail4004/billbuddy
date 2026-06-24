import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/bill.dart';
import '../services/ocr_service.dart';
import '../services/receipt_parser.dart';
import '../theme/app_theme.dart';
import '../widgets/receipt_panel.dart';
import 'edit_items_screen.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  bool _scanning = false;
  String? _error;

  Future<void> _pickAndScan(ImageSource source) async {
    setState(() {
      _error = null;
    });

    final picker = ImagePicker();
    XFile? file;
    try {
      file = await picker.pickImage(source: source, imageQuality: 90);
    } catch (e) {
      setState(() => _error = "Couldn't access camera. Try uploading a photo instead.");
      return;
    }
    if (file == null) return; // user cancelled

    setState(() => _scanning = true);

    try {
      final bytes = await file.readAsBytes();
      final dataUrl = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      final rawText = await OcrService.recognizeText(dataUrl);

      final items = ReceiptParser.parse(rawText);
      final totals = ReceiptParser.parseTotals(rawText);

      if (!mounted) return;

      final bill = Bill(
        title: 'New bill',
        items: items,
        tax: totals.tax ?? 0,
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => EditItemsScreen(
            bill: bill,
            scanNotice: items.isEmpty
                ? "Couldn't find clear item lines on that receipt — add items manually below."
                : 'Found ${items.length} item${items.length == 1 ? '' : 's'}. Double-check prices and names before splitting.',
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _scanning = false;
        _error = "Scanning didn't work out. You can still add items by hand.";
      });
    }
  }

  void _startManually() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => EditItemsScreen(bill: Bill(title: 'New bill')),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('NEW BILL')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _scanning ? _buildScanningState() : _buildChoices(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScanningState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(color: AppColors.stamp),
        const SizedBox(height: 24),
        Text(
          'Reading your receipt…',
          style: AppTextStyles.mono.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          "This runs right in your browser — it can take a few\nseconds on the first scan.",
          textAlign: TextAlign.center,
          style: AppTextStyles.sans.copyWith(color: AppColors.faded),
        ),
      ],
    );
  }

  Widget _buildChoices() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ReceiptPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SCAN A RECEIPT',
                style: AppTextStyles.mono.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                "We'll read the items and prices for you — you can fix anything that comes out wrong.",
                style: AppTextStyles.sans.copyWith(color: AppColors.faded),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _pickAndScan(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Take a photo'),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _pickAndScan(ImageSource.gallery),
                  icon: const Icon(Icons.upload_outlined),
                  label: const Text('Upload a photo'),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'On a phone, "Take a photo" opens your camera. On a computer, it opens a file picker instead — that\'s just how browsers work.',
                style: AppTextStyles.sans.copyWith(
                  color: AppColors.faded,
                  fontSize: 12,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(
                  _error!,
                  style: AppTextStyles.sans.copyWith(
                    color: AppColors.danger,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextButton(
          onPressed: _startManually,
          child: Text(
            'Skip scanning — add items by hand',
            style: AppTextStyles.sans.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
