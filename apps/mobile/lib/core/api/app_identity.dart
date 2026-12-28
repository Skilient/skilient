import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// How this build names itself to the gateway. The model shows in the person's list of devices.
class AppIdentity {
  AppIdentity({required this.version, required this.build, required String model}) : userAgent = 'Skilient Android ${_ascii(version)} (${_ascii(model)})';

  final String version;
  final String build;
  final String userAgent;

  static Future<AppIdentity> read() async {
    final app = await PackageInfo.fromPlatform();
    final phone = await DeviceInfoPlugin().androidInfo;
    final maker = phone.manufacturer.isEmpty ? '' : '${phone.manufacturer[0].toUpperCase()}${phone.manufacturer.substring(1)}';
    final model = phone.model.toLowerCase().startsWith(phone.manufacturer.toLowerCase()) ? phone.model : '$maker ${phone.model}'.trim();
    return AppIdentity(version: app.version, build: app.buildNumber, model: model);
  }

  /// A header takes plain ASCII only.
  static String _ascii(String value) {
    final text = value.replaceAll(RegExp(r'[^\x20-\x7e]'), '').trim();
    return text.isEmpty ? 'unknown' : (text.length > 80 ? text.substring(0, 80) : text);
  }
}
