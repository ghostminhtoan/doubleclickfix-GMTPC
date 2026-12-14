import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import '../models/mouse_config.dart';

class ConfigService {
  static File _getConfigFile() {
    final appData = Platform.environment['APPDATA'] ?? Directory.current.path;
    return File(p.join(appData, 'GMTPC', 'DoubleClickFix', 'config.json'));
  }

  static Future<MouseConfig> load() async {
    try {
      final file = _getConfigFile();
      if (!await file.exists()) {
        return const MouseConfig();
      }
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return MouseConfig.fromJson(decoded);
    } catch (_) {
      return const MouseConfig();
    }
  }

  static Future<void> save(MouseConfig config) async {
    final file = _getConfigFile();
    if (!await file.parent.exists()) {
      await file.parent.create(recursive: true);
    }
    const encoder = JsonEncoder.withIndent('  ');
    await file.writeAsString(encoder.convert(config.toJson()));
  }
}
