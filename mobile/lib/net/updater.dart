import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:ota_update/ota_update.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// On launch, ask GitHub for the newest release. If it is newer and carries an Android build,
/// show a banner whose button downloads the APK and hands it to Android's installer.
/// Only the public release is requested; nothing about the user is sent.
class Updater {
  static const _repo = 'AbyvargheseMandapathel/kochukunj';
  static const _asset = 'kochukunj-android.apk';
  static bool _checked = false;

  static List<int> _parts(String v) =>
      v.replaceFirst(RegExp('^v'), '').split(RegExp(r'[.\-+]')).map(int.tryParse).takeWhile((p) => p != null).cast<int>().toList();

  static bool _newer(String a, String b) {
    final x = _parts(a), y = _parts(b);
    for (var i = 0; i < x.length || i < y.length; i++) {
      final p = i < x.length ? x[i] : 0, q = i < y.length ? y[i] : 0;
      if (p != q) return p > q;
    }
    return false;
  }

  static Future<void> check(GlobalKey<ScaffoldMessengerState> messenger) async {
    if (_checked) return;
    _checked = true;
    try {
      final info = await PackageInfo.fromPlatform();
      final res = await http.get(Uri.parse('https://api.github.com/repos/$_repo/releases/latest'),
          headers: {'Accept': 'application/vnd.github+json', 'User-Agent': 'kochukunj-update-check'}).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return;
      final j = jsonDecode(res.body) as Map<String, dynamic>;
      final tag = j['tag_name'] as String? ?? '';
      final apk = (j['assets'] as List? ?? []).cast<Map<String, dynamic>>().where((a) => a['name'] == _asset).firstOrNull;
      if (apk == null || !_newer(tag, info.version)) return;
      _show(messenger, tag, apk['browser_download_url'] as String);
    } catch (_) {/* offline or rate-limited: say nothing */}
  }

  static void _show(GlobalKey<ScaffoldMessengerState> messenger, String tag, String url) {
    final m = messenger.currentState;
    if (m == null) return;
    m.showMaterialBanner(MaterialBanner(
      leading: const Icon(Icons.system_update_rounded),
      content: Text('KochuKunj $tag is available'),
      actions: [
        TextButton(onPressed: m.hideCurrentMaterialBanner, child: const Text('Later')),
        FilledButton(onPressed: () { m.hideCurrentMaterialBanner(); _install(messenger, url); }, child: const Text('Download update')),
      ],
    ));
  }

  static void _install(GlobalKey<ScaffoldMessengerState> messenger, String url) {
    final m = messenger.currentState;
    final progress = ValueNotifier<String>('Starting download…');
    m?.showSnackBar(SnackBar(duration: const Duration(minutes: 10),
        content: ValueListenableBuilder<String>(valueListenable: progress, builder: (_, v, __) => Text(v))));
    OtaUpdate().execute(url, destinationFilename: _asset).listen((e) {
      switch (e.status) {
        case OtaStatus.DOWNLOADING: progress.value = 'Downloading update… ${e.value ?? ''}%';
        case OtaStatus.INSTALLING: m?.hideCurrentSnackBar();
        default:
          m?.hideCurrentSnackBar();
          m?.showSnackBar(const SnackBar(content: Text("The update couldn't be downloaded. Try again later.")));
      }
    }, onError: (_) {
      m?.hideCurrentSnackBar();
      m?.showSnackBar(const SnackBar(content: Text("The update couldn't be downloaded. Try again later.")));
    });
  }
}
