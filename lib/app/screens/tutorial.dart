import 'package:flutter/material.dart';

import '../../redesign/rd_dialogs.dart';
import '../app_state.dart';
import '../studio_ui.dart';

Future<void> showTutorial(BuildContext context, AppState app) {
  final steps = app.config.tutorial;
  final rd = RdDialogs.of(context);
  if (rd != null) {
    return showRdDialog<void>(context,
        design: rd,
        lang: app.strings.lang,
        builder: (c) => RdDialog(
              key: const ValueKey('rd-tutorial-dialog'),
              art: const RdDialogArt(Icons.school_rounded, color: Color(0xFF7B4FD6)),
              title: app.t('tutorial_title'),
              body: Column(mainAxisSize: MainAxisSize.min, children: [
                for (final s in steps)
                  RdDialogRow(
                    icon: s.icon,
                    color: const Color(0xFF5B8DEF),
                    label: app.config.localized(s.text, app.strings.lang),
                    trailing: const SizedBox.shrink(),
                    maxLines: 6,
                  ),
              ]),
              actions: [
                RdDialogAction(app.t('got_it'),
                    kind: RdActionKind.primary, icon: Icons.check_rounded, onTap: () => Navigator.pop(c)),
              ],
            ));
  }
  return showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      icon: const Icon(Icons.school_rounded, size: 40),
      title: Text(app.t('tutorial_title')),
      content: SizedBox(
        width: 420,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final s in steps)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  StudioIconBadge(s.icon, color: StudioLook.of(c).play, size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(app.config.localized(s.text, app.strings.lang),
                        style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.3)),
                  ),
                ]),
              ),
          ],
        ),
      ),
      actions: [FilledButton(onPressed: () => Navigator.pop(c), child: Text(app.t('got_it')))],
    ),
  );
}
