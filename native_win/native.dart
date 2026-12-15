// WINDOWS SÜRÜMÜ: sadece dosyadan yedek yükleme var; bildirim, parmak izi, konum yok.
import 'dart:convert';
import 'dart:typed_data';
import 'package:printing/printing.dart' as pr;
import 'package:file_selector/file_selector.dart' as fs;

class NotifItem {
  final int id;
  final DateTime at;
  final String title, body;
  NotifItem(this.id, this.at, this.title, this.body);
}

class Nat {
  static const bool full = false;
  static const bool files = true;
  static const String ad = 'Windows';
  static const bool print = true;
  static Future<bool> printPdf(List<int> bytes, String name) async {
    try {
      return await pr.Printing.layoutPdf(name: name, onLayout: (format) async => Uint8List.fromList(bytes));
    } catch (_) {
      return false;
    }
  }

  static Future<bool> printDirect(List<int> bytes, String name) async {
    try {
      final l = await pr.Printing.listPrinters();
      if (l.isEmpty) return false;
      final p = l.firstWhere((x) => x.isDefault, orElse: () => l.first);
      return await pr.Printing.directPrintPdf(printer: p, name: name, onLayout: (format) async => Uint8List.fromList(bytes));
    } catch (_) {
      return false;
    }
  }
  static Future<void> init() async {}
  static Future<void> reschedule(List<NotifItem> items) async {}
  static Future<bool> bioAvailable() async => false;
  static Future<bool> bioAuth(String reason) async => false;
  static Future<List<double>?> location() async => null;
  static Future<String?> pickJson() async {
    try {
      final f = await fs.openFile();
      if (f == null) return null;
      if (f.name.toLowerCase().endsWith('.xlsx')) return 'XLSX64:${base64Encode(await f.readAsBytes())}';
      return await f.readAsString();
    } catch (_) {
      return null;
    }
  }
}
