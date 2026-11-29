/// Gizlilik arayüzü: "Yalnız bu cihazda" anahtarı ve şifreli yedek parolası.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../core/privacy_mode.dart';
import '../online/online_service.dart';
import 'services/cloud_telemetry.dart';
import 'services/lazy_ads.dart';

class DeviceOnlySwitch extends StatefulWidget {
  final String lang;
  final Widget? secondary;
  const DeviceOnlySwitch({super.key, required this.lang, this.secondary});

  @override
  State<DeviceOnlySwitch> createState() => _DeviceOnlySwitchState();
}

class _DeviceOnlySwitchState extends State<DeviceOnlySwitch> {
  bool _on = PrivacyMode.deviceOnly;

  @override
  void initState() {
    super.initState();
    PrivacyMode.load().then((v) {
      if (mounted) setState(() => _on = v);
    });
  }

  @override
  Widget build(BuildContext context) => SwitchListTile(
        key: const ValueKey('device-only'),
        secondary: widget.secondary,
        title: Text(pvTx('pv_device_only', widget.lang)),
        subtitle: Text(pvTx('pv_device_only_sub', widget.lang), style: const TextStyle(fontSize: 12.5)),
        isThreeLine: true,
        value: _on,
        onChanged: (v) async {
          setState(() => _on = v);
          await PrivacyMode.setDeviceOnly(v);
          if (v) {
            unawaited(CloudTelemetry.setCrashReports(false));
            unawaited(CloudTelemetry.setMeasurement(false));
          }
          Online.instance.privacyChanged();
          unawaited(LazyAdsService.privacyChanged());
        },
      );
}

/// Taşıma/yedek parolası sorar. [create]: yeni yedek (boş = şifresiz, null = vazgeç).
Future<String?> askBackupPassword(BuildContext context, String lang, {required bool create, bool wrong = false}) async {
  final c = TextEditingController();
  String? err;
  final res = await showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => AlertDialog(
        title: Text(pvTx('pv_seal', lang)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(pvTx(create ? 'pv_seal_info' : (wrong ? 'pv_wrong' : 'pv_need'), lang), style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('backup-password'),
              controller: c,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(labelText: pvTx('pv_pass', lang), errorText: err),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel)),
          FilledButton(
            key: const ValueKey('backup-password-ok'),
            onPressed: () {
              final t = c.text;
              if ((t.isNotEmpty && t.length < 8) || (!create && t.isEmpty)) {
                set(() => err = pvTx('pv_pass', lang));
                return;
              }
              Navigator.pop(ctx, t);
            },
            child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
          ),
        ],
      ),
    ),
  );
  c.dispose();
  return res;
}
