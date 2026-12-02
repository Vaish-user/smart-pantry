import 'dart:io';

import 'package:camera/camera.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../models/pantry_item.dart';
import '../services/pantry_service.dart';
import '../services/session_service.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  CameraController? _controller;
  List<CameraDescription>? cameras;

  String _productName = "";
  String _expiry = "Expiry not found";

  bool _scanBusy = false;
  bool _saveBusy = false;
  bool _showResults = false;
  bool _cameraInitFailed = false;

  int _step = 1;

  @override
  void initState() {
    super.initState();
    initCamera();
  }

  Future<void> initCamera() async {
    try {
      cameras = await availableCameras();
      if (cameras == null || cameras!.isEmpty) {
        if (mounted) setState(() => _cameraInitFailed = true);
        return;
      }
      _controller = CameraController(
        cameras!.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _controller!.initialize();
      if (!mounted) {
        await _controller?.dispose();
        return;
      }
      setState(() => _cameraInitFailed = false);
    } catch (e, st) {
      debugPrint('Camera init failed: $e\n$st');
      await _controller?.dispose();
      _controller = null;
      if (mounted) setState(() => _cameraInitFailed = true);
    }
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> captureImage() async {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (_scanBusy || _saveBusy) return;

    try {
      await _controller!.setFocusMode(FocusMode.auto);
      await _controller!.setExposureMode(ExposureMode.auto);
      await Future.delayed(const Duration(milliseconds: 300));

      final image = await _controller!.takePicture();
      await processImage(image.path);
    } catch (e) {
      debugPrint(e.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not capture. Try again.')),
        );
      }
    }
  }

  Future<void> processImage(String path) async {
    setState(() => _scanBusy = true);

    final textRecognizer = TextRecognizer();
    try {
      final inputImage = InputImage.fromFile(File(path));
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);
      final cleaned = cleanOcrForParse(recognizedText.text);

      if (!mounted) return;
      setState(() {
        if (_step == 1) {
          _productName = extractProductName(cleaned);
          _step = 2;
        } else {
          final found = detectExpiry(cleaned);
          _expiry = found ?? 'Expiry not found';
        }
        _showResults = true;
      });
    } catch (e, st) {
      debugPrint('OCR error: $e\n$st');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read label. Try again.')),
        );
      }
    } finally {
      textRecognizer.close();
      if (mounted) setState(() => _scanBusy = false);
    }
  }

  static const Set<String> _noiseTokens = {
    'mrp', 'rs', 'rs.', 'net', 'wt', 'weight', 'batch', 'lic', 'fssai',
    'ean', 'barcode', 'pincode', 'pack', 'pkd', 'mfg', 'mfd', 'manufacture',
    'ingredients', 'contains', 'energy', 'protein', 'carb', 'fat',
    'sodium', 'sugar', 'allergen', 'max', 'retail', 'price', 'rupees',
    'incl', 'tax', 'gram', 'grams', 'kgs',
  };

  /// Uppercase, strip noisy symbols, preserve line breaks for line-based rules.
  static String cleanOcrForParse(String raw) {
    final upper =
        raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9\s\n\r/.-]'), ' ');
    return upper
        .split(RegExp(r'[\n\r]+'))
        .map((l) => l.replaceAll(RegExp(r'[ \t]+'), ' ').trim())
        .where((l) => l.isNotEmpty)
        .join('\n');
  }

  String extractProductName(String cleanedUpper) {
    final out = <String>[];
    final weightLike = RegExp(
      r'\d+\s*(G|KG|ML|L|GM|GRAMS?|KGS?)\b',
    );
    final pctOrCode = RegExp(r'^[\d.%/\-]+$');
    final mostlyDigits = RegExp(r'^\d+[A-Z%]*$|^[A-Z]*\d+$');

    outer:
    for (final raw in cleanedUpper.split(RegExp(r'[\n\r]+'))) {
      var line = raw.trim();
      if (line.length < 3) continue;
      final low = line.toLowerCase();
      if (_noiseTokens.any((n) => low.contains(n))) continue;
      if (weightLike.hasMatch(line)) continue;
      if (RegExp(r'\d{1,2}[/-]\d{1,2}').hasMatch(line)) continue;

      line = line.replaceAll(RegExp(r'[^A-Z0-9\s]'), ' ');
      for (final w in line.split(RegExp(r'\s+'))) {
        if (w.length < 2) continue;
        final wl = w.toLowerCase();
        if (_noiseTokens.contains(wl)) continue;
        if (pctOrCode.hasMatch(w)) continue;
        if (mostlyDigits.hasMatch(w)) continue;
        if (int.tryParse(w) != null) continue;
        if (double.tryParse(w) != null) continue;
        out.add(w);
        if (out.length >= 3) break outer;
      }
    }
    return out.take(3).join(' ').trim();
  }

  static const Map<String, int> _months = {
    'jan': 1,
    'feb': 2,
    'mar': 3,
    'apr': 4,
    'may': 5,
    'jun': 6,
    'jul': 7,
    'aug': 8,
    'sep': 9,
    'sept': 9,
    'oct': 10,
    'nov': 11,
    'dec': 12,
  };

  String _formatDmY(DateTime d) => '${d.day}/${d.month}/${d.year}';

  DateTime? _tryYmd(int y, int m, int d) {
    try {
      return DateTime(y, m, d);
    } catch (_) {
      return null;
    }
  }

  DateTime? _parseMmYyyy(int m, int y) {
    if (m < 1 || m > 12) return null;
    try {
      final last = DateTime(y, m + 1, 0);
      return DateTime(y, m, last.day);
    } catch (_) {
      return null;
    }
  }

  /// `AUG.27` → August 20**27** (month + 2-digit year, end of month).
  DateTime? _parseMonthAbbrevYearDot(String line) {
    final re = RegExp(
      r'\b(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|SEPT|OCT|NOV|DEC)\.(\d{2})\b',
      caseSensitive: false,
    );
    final m = re.firstMatch(line);
    if (m == null) return null;
    final mon = _months[m.group(1)!.toLowerCase()];
    if (mon == null) return null;
    final yy = int.tryParse(m.group(2)!);
    if (yy == null) return null;
    final y = yy < 100 ? yy + 2000 : yy;
    return _parseMmYyyy(mon, y);
  }

  DateTime? _parseMonthAbbrev(String line) {
    if (_parseMonthAbbrevYearDot(line) != null) {
      return null;
    }
    final re = RegExp(
      r'\b(JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|SEPT|OCT|NOV|DEC)'
      r'[.\s]+(\d{1,2})(?:[,\s./-]+(\d{2,4}))?\b',
      caseSensitive: false,
    );
    final m = re.firstMatch(line);
    if (m == null) return null;
    final mon = _months[m.group(1)!.toLowerCase()];
    if (mon == null) return null;
    final day = int.tryParse(m.group(2)!);
    if (day == null) return null;
    var y = int.tryParse(m.group(3) ?? '');
    final now = DateTime.now();
    if (y == null) {
      y = now.year;
      var dt = _tryYmd(y, mon, day);
      if (dt != null && dt.isBefore(DateTime(now.year, now.month, now.day))) {
        y = now.year + 1;
        dt = _tryYmd(y, mon, day);
      }
      return dt;
    }
    if (y < 100) y += 2000;
    return _tryYmd(y, mon, day);
  }

  String? detectExpiry(String text) {
    // STRICT:
    // - Only lines with expiry keywords
    // - Never from MFG/manufacture/batch/price lines
    // - Only dd/MM/yyyy
    // - Priority: use by > expiry > best before > exp
    final lines = text
        .toLowerCase()
        .split(RegExp(r'[\n\r]+'))
        .map((line) => line.replaceAll(RegExp(r'\s+'), ' ').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final dateRe = RegExp(r'\d{2}/\d{2}/\d{4}');

    bool hasBlockedKeyword(String line) {
      return line.contains('mfg') ||
          line.contains('manufacture') ||
          line.contains('batch') ||
          line.contains('price');
    }

    String? pickFirstFor(String keyword) {
      for (final line in lines) {
        if (!line.contains(keyword)) continue;
        if (hasBlockedKeyword(line)) continue;
        final match = dateRe.firstMatch(line);
        if (match != null) return match.group(0);
      }
      return null;
    }

    return pickFirstFor('use by') ??
        pickFirstFor('expiry') ??
        pickFirstFor('best before') ??
        pickFirstFor('exp');
  }

  Future<void> saveItem() async {
    if (_saveBusy || _scanBusy) return;
    if (_step != 2 || _expiry == 'Expiry not found') return;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (!mounted) return;
    if (uid == null || uid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to save items.')),
      );
      return;
    }
    final name = _productName.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product name missing — scan the label again.'),
        ),
      );
      return;
    }

    setState(() => _saveBusy = true);
    try {
      await PantryService.instance.addItem(
        uid,
        PantryItem(
          id: '',
          name: name,
          quantity: 1,
          expiryDate: _expiry,
          category: 'Other',
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on FirebaseException catch (e) {
      debugPrint('Scan save pantry item failed: ${e.code} ${e.message}');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save (${e.code})')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save: $e')),
      );
    } finally {
      if (mounted) setState(() => _saveBusy = false);
    }
  }

  bool get _canAttemptSave =>
      _step == 2 && _expiry != 'Expiry not found' && !_scanBusy && !_saveBusy;

  String get _stepLabel =>
      _step == 1 ? "Scan front — product name" : "Scan back — expiry date";

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildFullScreenCamera(size),

          // 🔙 BACK BUTTON FIXED
          Positioned(
            top: 40,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.maybePop(context),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),

          // STEP TEXT
          Positioned(
            top: 40,
            right: 20,
            left: 56,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                _stepLabel,
                maxLines: 2,
                textAlign: TextAlign.right,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),

          // CAPTURE BUTTON
          Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: Center(
              child: FloatingActionButton(
                onPressed: (_scanBusy || _saveBusy) ? null : captureImage,
                child: _scanBusy
                    ? const SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.4,
                        ),
                      )
                    : const Icon(Icons.camera),
              ),
            ),
          ),

          // SAVE BUTTON
          Positioned(
            bottom: 20,
            right: 20,
            child: FloatingActionButton(
              backgroundColor: (_canAttemptSave || _saveBusy)
                  ? Colors.green
                  : Colors.grey,
              onPressed: (_step == 2 &&
                      _expiry != 'Expiry not found' &&
                      !_scanBusy &&
                      !_saveBusy)
                  ? saveItem
                  : null,
              child: _saveBusy
                  ? const SizedBox(
                      width: 26,
                      height: 26,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.4,
                      ),
                    )
                  : const Icon(Icons.check),
            ),
          ),

          // RESULT TEXT
          if (_showResults)
            Positioned(
              bottom: 150,
              left: 20,
              right: 20,
              child: Column(
                children: [
                  Text(
                    "Product: $_productName",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white),
                  ),
                  Text(
                    "Expiry: $_expiry",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFullScreenCamera(Size size) {
    if (_cameraInitFailed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Camera unavailable. Check permissions and try reopening the scanner.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      );
    }
    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final c = _controller!;
    final ar = c.value.aspectRatio;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenW = constraints.maxWidth;
        final screenH = constraints.maxHeight;
        var previewW = screenH * ar;
        var previewH = screenH;
        if (previewW < screenW) {
          previewW = screenW;
          previewH = screenW / ar;
        }
        return ColoredBox(
          color: Colors.black,
          child: ClipRect(
            child: SizedBox(
              width: screenW,
              height: screenH,
              child: Align(
                alignment: Alignment.center,
                child: SizedBox(
                  width: previewW,
                  height: previewH,
                  child: CameraPreview(c),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }
}

enum _DateTag { expiry, mfg, neutral }

class _ScannedDate {
  _ScannedDate(this.date, this.tag);

  final DateTime date;
  final _DateTag tag;
}
