// Dosya, fotoğraf ve kayıt işlemleri (Android / masaüstü; web desteklemez)
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart' show SharePlus, ShareParams;

bool get isDesktop =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.linux);

// ---------------- Veri kaydı ----------------
Future<File> _stateFile() async {
  final d = await getApplicationDocumentsDirectory();
  return File('${d.path}/is_takip_veri.json');
}

// Okuma hatası bilerek yutulmaz: yutulursa örnek veri gerçek verinin üstüne yazılır
Future<String?> loadStateRaw() async {
  final f = await _stateFile();
  return await f.exists() ? await f.readAsString() : null;
}

Future<void> _queue = Future.value();

// Kayıtlar sırayla yazılır; önce geçici dosya, sonra yeniden adlandırma
Future<void> saveStateRaw(String raw) {
  return _queue = _queue.then((_) async {
    try {
      final f = await _stateFile();
      final tmp = File('${f.path}.tmp');
      await tmp.writeAsString(raw, flush: true);
      await tmp.rename(f.path);
    } catch (e) {
      debugPrint('Kayıt hatası: $e');
    }
  });
}

// ---------------- Fotoğraflar ----------------
Future<Directory> _photoDir() async {
  final d = await getApplicationDocumentsDirectory();
  return Directory('${d.path}/fotolar').create(recursive: true);
}

Future<String> storePickedPhoto(XFile img, String key) async {
  final d = await _photoDir();
  final safe = key.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');
  final path = '${d.path}/${safe}_${DateTime.now().microsecondsSinceEpoch}.jpg';
  await File(path).writeAsBytes(await img.readAsBytes(), flush: true);
  return path;
}

bool photoExists(String? p) => p != null && p.isNotEmpty && File(p).existsSync();

Future<Uint8List?> photoBytes(String? p) async => photoExists(p) ? await File(p!).readAsBytes() : null;

ImageProvider photoProvider(String? p) => FileImage(File(p ?? ''));

Widget photoImage(String? p, {BoxFit? fit, ImageErrorWidgetBuilder? errorBuilder}) =>
    Image.file(File(p ?? ''), fit: fit, errorBuilder: errorBuilder);

void deletePhoto(String? p) {
  if (photoExists(p)) File(p!).deleteSync();
}

// keep: silinmeyecek dosya adı (logo)
Future<void> clearPhotos(String keep) async {
  final d = await _photoDir();
  await for (final f in d.list()) {
    if (f is File && (keep.isEmpty || f.uri.pathSegments.last != keep)) await f.delete();
  }
}

// ---------------- Dışa aktarma ----------------
// Paylaşım penceresini açar. null döner (İndirilenler'e doğrudan kaydetmez).
Future<String?> saveExport(List<int> bytes, String name) async {
  final d = await getTemporaryDirectory();
  final f = File('${d.path}/$name');
  await f.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(ShareParams(files: [XFile(f.path)]));
  return null;
}

// ---------------- Excel (zip) açma ----------------
Uint8List inflateRaw(List<int> data) => Uint8List.fromList(ZLibDecoder(raw: true).convert(data));
