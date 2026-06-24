import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;

/// Calls into the Tesseract.js instance loaded in web/index.html.
/// Tesseract.js runs OCR entirely client-side in the browser — no
/// server, no API key, no per-scan cost. See web/index.html for the
/// `window.recognizeReceipt(imageDataUrl)` bridge function.
///
/// `window.recognizeReceipt` is looked up dynamically (rather than as
/// a top-level `@JS()` external function) because it's defined by a
/// plain <script> tag in index.html, not bundled via JS modules.
class OcrService {
  /// Runs OCR on an image (as a data: URL) and returns the raw
  /// recognized text. Throws if Tesseract.js isn't ready or the
  /// recognition call fails.
  static Future<String> recognizeText(String imageDataUrl) async {
    final fn = web.window.getProperty('recognizeReceipt'.toJS) as JSFunction?;
    if (fn == null) {
      throw StateError('OCR engine not loaded yet — please try again.');
    }
    final promise =
        fn.callAsFunction(web.window, imageDataUrl.toJS) as JSPromise<JSString>;
    final result = await promise.toDart;
    return result.toDart;
  }

  /// True once the Tesseract.js bridge has finished loading in
  /// index.html. Useful for showing a "still warming up OCR" state
  /// on first load, since the worker script downloads lazily.
  static bool get isReady =>
      (web.window.getProperty('receiptOcrReady'.toJS) as JSBoolean?)
          ?.toDart ??
      false;
}
