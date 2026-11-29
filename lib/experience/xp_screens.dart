/// Deneyim ekranları: oyun ayarları + ev kuralları, erişilebilirlik, sezon
/// yolu, ortak profil, canlı etkinlik şeridi, anı paylaşımı, tekrar ve koç.
/// Hepsi onaylı stüdyo iskeletiyle (StudioScaffold / StudioPanel) çizilir.
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../app/adaptive.dart';
import '../app/app_state.dart';
import '../app/parental_gate.dart';
import '../app/studio_ui.dart';
import '../core/game_rules.dart';
import 'a11y.dart';
import 'house_rules.dart';
import 'live_events.dart';
import 'moment.dart';
import 'prefs.dart';
import 'profile.dart';
import 'replay.dart';
import 'season.dart';
import 'tuner.dart';
import 'voice.dart';
import 'xp_texts.dart';

String _x(AppState app, String key, [Map<String, Object> p = const {}]) => xpTx(key, app.strings.lang, p);

Widget _badge(IconData i, Color c) => StudioIconBadge(i, color: c, size: 36);

Widget _group(List<Widget> rows) => StudioPanel(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: Column(children: rows),
    );

// ---- Oyun ayarları ve ev kuralları (madde 8–10) ---------------------------------

class GameSettingsScreen extends StatefulWidget {
  final AppState app;

  /// Çevrimiçi maç sırasında açıldıysa ev kuralları salt okunur.
  final bool online;
  const GameSettingsScreen({super.key, required this.app, this.online = false});

  @override
  State<GameSettingsScreen> createState() => _GameSettingsScreenState();
}

class _GameSettingsScreenState extends State<GameSettingsScreen> {
  AppState get app => widget.app;

  /// Çocuk merkezlerinde mikrofon hiç istenmez (Aileler politikası).
  bool get _voiceOk => speechInput.available && !app.config.kidsMode;

  void _prefs(void Function(PlayPrefs p) f) {
    app.updateSettings((s) {
      final p = PlayPrefs.of(s);
      f(p);
      p.writeTo(s);
    });
    setState(() {});
  }

  String _choiceLabel(Object c) => c is String ? _x(app, 'hr_v_$c') : '$c';

  @override
  Widget build(BuildContext context) {
    final p = PlayPrefs.of(app.save);
    final tuner = DifficultyTuner(p, app.save.recentResults);
    final opts = app.config.ruleOptions;
    final gid = app.config.gameId;
    final values = HouseRules.read(app.save, gid, opts);
    return StudioScaffold(
      title: _x(app, 'x_game_settings'),
      icon: Icons.tune_rounded,
      body: ContentWidth(
        child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          StudioSectionHeader(icon: Icons.speed_rounded, title: _x(app, 'x_speed')),
          StudioPanel(
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              for (final s in GameSpeed.values)
                StudioPill(
                  key: ValueKey('speed_${s.name}'),
                  label: _x(app, s.textKey),
                  selected: p.speed == s,
                  onTap: () => _prefs((x) => x.speed = s),
                ),
            ]),
          ),
          _group([
            SwitchListTile(
              key: const ValueKey('drag'),
              secondary: _badge(Icons.pan_tool_alt_rounded, const Color(0xFF2F7BD9)),
              title: Text(_x(app, 'x_drag')),
              subtitle: Text(_x(app, 'x_drag_sub')),
              value: p.dragToPlay,
              onChanged: (v) => _prefs((x) => x.dragToPlay = v),
            ),
            SwitchListTile(
              key: const ValueKey('onehand'),
              secondary: _badge(Icons.back_hand_rounded, const Color(0xFF7B4FD6)),
              title: Text(_x(app, 'x_one_hand')),
              subtitle: Text(_x(app, 'x_one_hand_sub')),
              value: p.oneHand,
              onChanged: (v) => _prefs((x) => x.oneHand = v),
            ),
            SwitchListTile(
              key: const ValueKey('relaxed'),
              secondary: _badge(Icons.spa_rounded, const Color(0xFF2E9E78)),
              title: Text(_x(app, 'x_relaxed')),
              subtitle: Text(_x(app, 'x_relaxed_sub')),
              value: p.relaxed,
              onChanged: (v) => _prefs((x) => x.relaxed = v),
            ),
            SwitchListTile(
              key: const ValueKey('adaptive'),
              secondary: _badge(Icons.auto_graph_rounded, const Color(0xFFD9822B)),
              title: Text(_x(app, 'x_adaptive')),
              subtitle: Text('${_x(app, 'x_adaptive_sub')}\n${_x(app, 'x_bot_strength', {'n': tuner.strengthPercent})}'),
              isThreeLine: true,
              value: p.adaptive,
              onChanged: p.relaxed ? null : (v) => _prefs((x) => x.adaptive = v),
            ),
          ]),
          if (opts.isNotEmpty) ...[
            StudioSectionHeader(icon: Icons.rule_rounded, title: _x(app, 'x_house_rules')),
            if (widget.online)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Text(_x(app, 'x_online_rules'), style: const TextStyle(color: Colors.white70)),
              ),
            for (final o in opts)
              StudioPanel(
                key: ValueKey('rule_${o.id}'),
                child: o.isToggle
                    ? SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(_x(app, o.label), style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: o.hint == null ? null : Text(_x(app, o.hint!)),
                        value: values[o.id] == true,
                        onChanged: widget.online
                            ? null
                            : (v) {
                                app.updateSettings((s) => HouseRules.write(s, gid, o.id, v));
                                setState(() {});
                              },
                      )
                    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(_x(app, o.label), style: const TextStyle(fontWeight: FontWeight.w700)),
                        if (o.hint != null) Text(_x(app, o.hint!), style: const TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final c in o.choices)
                            StudioPill(
                              label: _choiceLabel(c),
                              selected: values[o.id] == c,
                              onTap: widget.online
                                  ? null
                                  : () {
                                      app.updateSettings((s) => HouseRules.write(s, gid, o.id, c));
                                      setState(() {});
                                    },
                            ),
                        ]),
                      ]),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
              child: Text(_x(app, 'x_applies_next'), style: const TextStyle(color: Colors.white70)),
            ),
            if (!widget.online && HouseRules.customized(app.save, gid, opts))
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: StudioButton(
                  tone: StudioButtonTone.ghost,
                  icon: Icons.restart_alt_rounded,
                  label: _x(app, 'x_reset_defaults'),
                  onPressed: () {
                    app.updateSettings((s) => HouseRules.reset(s, gid));
                    setState(() {});
                  },
                ),
              ),
          ],
        ]),
      ),
    );
  }
}

// ---- Erişilebilirlik (madde 17) ----------------------------------------------------

class A11ySettingsScreen extends StatefulWidget {
  final AppState app;
  const A11ySettingsScreen({super.key, required this.app});

  @override
  State<A11ySettingsScreen> createState() => _A11ySettingsScreenState();
}

class _A11ySettingsScreenState extends State<A11ySettingsScreen> {
  AppState get app => widget.app;

  void _prefs(void Function(PlayPrefs p) f) {
    app.updateSettings((s) {
      final p = PlayPrefs.of(s);
      f(p);
      p.writeTo(s);
      // Eski ayar (tek anahtar) yeni paletle uyumlu kalır.
      s.colorBlindMode = p.colorVision != ColorVision.none;
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = PlayPrefs.of(app.save);
    final lang = app.strings.lang;
    return A11yScope(
      prefs: p,
      child: StudioScaffold(
        title: _x(app, 'x_a11y'),
        icon: Icons.accessibility_new_rounded,
        body: ContentWidth(
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            _group([
              SwitchListTile(
                key: const ValueKey('contrast'),
                secondary: _badge(Icons.contrast_rounded, const Color(0xFF3C6E8F)),
                title: Text(_x(app, 'x_high_contrast')),
                value: p.highContrast,
                onChanged: (v) => _prefs((x) => x.highContrast = v),
              ),
              SwitchListTile(
                key: const ValueKey('dyslexia'),
                secondary: _badge(Icons.text_fields_rounded, const Color(0xFF2F7BD9)),
                title: Text(_x(app, 'x_dyslexia')),
                value: p.dyslexiaFont,
                onChanged: (v) => _prefs((x) => x.dyslexiaFont = v),
              ),
              SwitchListTile(
                key: const ValueKey('targets'),
                secondary: _badge(Icons.touch_app_rounded, const Color(0xFF2E9E78)),
                title: Text(_x(app, 'x_large_targets')),
                value: p.largeTargets,
                onChanged: (v) => _prefs((x) => x.largeTargets = v),
              ),
              SwitchListTile(
                secondary: _badge(Icons.motion_photos_off_rounded, const Color(0xFF7B4FD6)),
                title: Text(app.t('reduced_motion')),
                value: app.save.reducedMotion,
                onChanged: (v) {
                  app.updateSettings((x) => x.reducedMotion = v);
                  setState(() {});
                },
              ),
              SwitchListTile(
                secondary: _badge(Icons.vibration_rounded, const Color(0xFFC23D7A)),
                title: Text(app.t('haptics')),
                value: app.save.haptics,
                onChanged: (v) {
                  app.updateSettings((x) => x.haptics = v);
                  setState(() {});
                },
              ),
            ]),
            StudioSectionHeader(icon: Icons.palette_rounded, title: _x(app, 'x_cb_palette')),
            StudioPanel(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (final v in ColorVision.values)
                  RadioListTile<ColorVision>(
                    key: ValueKey('cv_${v.name}'),
                    contentPadding: EdgeInsets.zero,
                    value: v,
                    groupValue: p.colorVision,
                    title: Text(_x(app, v.textKey)),
                    secondary: _Swatches(A11yPalettes.pieces(v)),
                    onChanged: (n) => _prefs((x) => x.colorVision = n ?? ColorVision.none),
                  ),
              ]),
            ),
            StudioSectionHeader(icon: Icons.record_voice_over_rounded, title: _x(app, 'x_voice')),
            _group([
              SwitchListTile(
                key: const ValueKey('voice'),
                secondary: _badge(Icons.mic_rounded, const Color(0xFFD9822B)),
                title: Text(_x(app, 'x_voice')),
                subtitle: Text(_voiceOk
                    ? _x(app, 'x_voice_sub', {'ex': VoiceCommandParser(lang).example()})
                    : _x(app, 'x_voice_unavail')),
                value: p.voiceCommands && _voiceOk,
                onChanged: _voiceOk
                    ? (v) async {
                        // Açarken önce neden mikrofon gerektiği anlatılır; izin
                        // verilmezse ayar kapalı kalır.
                        if (v && !await VoiceGate.enable(context, lang)) return;
                        if (!mounted) return;
                        _prefs((x) => x.voiceCommands = v);
                      }
                    : null,
              ),
              ListTile(
                leading: _badge(Icons.hearing_rounded, const Color(0xFF1B998B)),
                title: Text(_x(app, 'x_sr_note')),
                subtitle: Text(A11yLabels(lang).card(Suit.hearts, 7)),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _Swatches extends StatelessWidget {
  final List<Color>? colors;
  const _Swatches(this.colors);
  @override
  Widget build(BuildContext context) {
    final c = colors ?? const [Color(0xFFE53935), Color(0xFF43A047), Color(0xFF1E88E5), Color(0xFFFDD835)];
    return ExcludeSemantics(
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final x in c.take(4))
          Container(
            width: 14,
            height: 14,
            margin: const EdgeInsets.only(left: 3),
            decoration: BoxDecoration(color: x, shape: BoxShape.circle, border: Border.all(color: Colors.white54)),
          ),
      ]),
    );
  }
}

// ---- Ortak profil ve sezon yolu (madde 13–14) -------------------------------------

class ProfileCard extends StatelessWidget {
  final AppState app;
  final StudioProfile profile;
  const ProfileCard({super.key, required this.app, required this.profile});

  @override
  Widget build(BuildContext context) {
    final look = StudioLook.of(context);
    final freezes = StreakGuard.freezes(app.save);
    Widget stat(String label, int v) => Expanded(
          child: Column(children: [
            Text('$v', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: look.number)),
            Text(label, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        );
    return StudioPanel(
      key: const ValueKey('profile_card'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const StudioIconBadge(Icons.person_rounded, color: Color(0xFF7B4FD6)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_x(app, 'x_profile_level', {'n': profile.level}),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              Text(_x(app, 'x_profile_sub'), style: const TextStyle(color: Colors.white70)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        StudioBar(value: profile.progress),
        const SizedBox(height: 10),
        Row(children: [
          stat(_x(app, 'x_total_xp'), profile.totalXp),
          stat(_x(app, 'x_rounds'), profile.rounds),
          stat(_x(app, 'x_wins'), profile.wins),
          stat(_x(app, 'x_games_played'), profile.gamesPlayed),
        ]),
        const Divider(height: 22),
        Row(children: [
          const Icon(Icons.shield_rounded, color: Color(0xFF2FD3F5)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_x(app, 'x_streak_freeze'), style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(_x(app, 'x_streak_freeze_sub', {'n': freezes}), style: const TextStyle(color: Colors.white70)),
            ]),
          ),
        ]),
      ]),
    );
  }
}

class SeasonPassScreen extends StatefulWidget {
  final AppState app;
  final DateTime? now;
  const SeasonPassScreen({super.key, required this.app, this.now});

  @override
  State<SeasonPassScreen> createState() => _SeasonPassScreenState();
}

class _SeasonPassScreenState extends State<SeasonPassScreen> {
  AppState get app => widget.app;
  StudioProfile? _profile;

  @override
  void initState() {
    super.initState();
    _profile = app.profile;
    app.loadProfile().then((p) {
      if (mounted) setState(() => _profile = p);
    }, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now ?? DateTime.now();
    final season = StudioPass.seasonAt(now);
    final table = StudioPass.table(season);
    final xp = StudioPass.xp(app.save, now);
    final reached = StudioPass.tierReached(app.save, now);
    final nextNeed = ((reached + 1).clamp(1, StudioPass.tiers)) * StudioPass.xpPerTier;
    final claimed = StudioPass.claimed(app.save, now);
    Widget cell(PassTier t, bool premium) {
      final r = premium ? t.premium : t.free;
      final got = claimed.contains(r.id);
      final can = StudioPass.canClaim(app.save, now, t, premiumTrack: premium);
      final locked = reached < t.tier || (premium && !app.save.premium);
      return Expanded(
        child: Semantics(
          label: '${_x(app, 'x_pass_tier', {'n': t.tier})}, ${_x(app, premium ? 'x_pass_premium' : 'x_pass_free')}, ${_x(app, r.kind.textKey)}',
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(r.color).withValues(alpha: locked ? 0.25 : 0.55),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: can ? StudioLook.gold : Colors.white24, width: can ? 2 : 1),
            ),
            child: Column(children: [
              Icon(_icon(r.kind), color: Colors.white),
              Text(_x(app, r.kind.textKey), maxLines: 2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 4),
              if (got)
                Text(_x(app, 'x_pass_claimed'), style: const TextStyle(color: StudioLook.good, fontWeight: FontWeight.w800, fontSize: 12))
              else if (can)
                FilledButton(
                  key: ValueKey('claim_${r.id}'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    minimumSize: const Size(64, 40),
                    tapTargetSize: MaterialTapTargetSize.padded,
                  ),
                  onPressed: () {
                    app.updateSettings((s) => StudioPass.claim(s, now, t, premiumTrack: premium));
                    setState(() {});
                  },
                  child: Text(_x(app, 'x_pass_claim'), maxLines: 1, softWrap: false),
                )
              else
                const Icon(Icons.lock_rounded, size: 16, color: Colors.white54),
            ]),
          ),
        ),
      );
    }

    return StudioScaffold(
      title: _x(app, 'x_pass'),
      icon: Icons.workspace_premium_rounded,
      body: ContentWidth(
        child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          if (_profile != null) ProfileCard(app: app, profile: _profile!),
          StudioPanel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(_x(app, 'x_pass_season', {'n': season, 'd': StudioPass.daysLeft(now)}),
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
              const SizedBox(height: 8),
              StudioBar(value: reached >= StudioPass.tiers ? 1 : (xp % StudioPass.xpPerTier) / StudioPass.xpPerTier),
              const SizedBox(height: 4),
              Text(_x(app, 'x_pass_xp', {'a': xp, 'b': nextNeed}), style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Text(_x(app, 'x_pass_fair'), style: const TextStyle(color: Colors.white70, fontSize: 13)),
              if (!app.save.premium)
                Text(_x(app, 'x_pass_premium_need'), style: const TextStyle(color: StudioLook.gold, fontSize: 13)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              const SizedBox(width: 64),
              Expanded(child: Center(child: Text(_x(app, 'x_pass_free'), style: const TextStyle(fontWeight: FontWeight.w800)))),
              Expanded(child: Center(child: Text(_x(app, 'x_pass_premium'), style: const TextStyle(fontWeight: FontWeight.w800, color: StudioLook.gold)))),
            ]),
          ),
          for (final t in table)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                SizedBox(
                  width: 64,
                  child: Text(_x(app, 'x_pass_tier', {'n': t.tier}),
                      textAlign: TextAlign.center,
                      style: TextStyle(fontWeight: FontWeight.w800, color: reached >= t.tier ? Colors.white : Colors.white54)),
                ),
                cell(t, false),
                cell(t, true),
              ]),
            ),
        ]),
      ),
    );
  }

  static IconData _icon(PassRewardKind k) => switch (k) {
        PassRewardKind.table => Icons.table_restaurant_rounded,
        PassRewardKind.cardBack => Icons.style_rounded,
        PassRewardKind.frame => Icons.crop_square_rounded,
        PassRewardKind.theme => Icons.palette_rounded,
        PassRewardKind.badge => Icons.military_tech_rounded,
      };
}

// ---- Canlı etkinlik şeridi (madde 15) ---------------------------------------------

class LiveEventBanner extends StatefulWidget {
  final AppState app;
  final DateTime? now;
  final LiveEventSource? source;
  final void Function(LiveEvent e)? onPlay;
  const LiveEventBanner({super.key, required this.app, this.now, this.source, this.onPlay});

  @override
  State<LiveEventBanner> createState() => _LiveEventBannerState();
}

class _LiveEventBannerState extends State<LiveEventBanner> {
  List<LiveEvent> _events = LiveEvents.builtIn();

  @override
  void initState() {
    super.initState();
    final b = widget.app.session.store.backend;
    LiveEvents.load(b).then((e) {
      if (mounted) setState(() => _events = e);
    });
    final src = widget.source;
    if (src != null) {
      unawaited(src.fetch().then((raw) async {
        if (raw == null || !await LiveEvents.store(b, raw)) return;
        if (mounted) setState(() => _events = LiveEvents.merge(raw));
      }));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.now ?? DateTime.now();
    final active = LiveEvents.activeAt(_events, now);
    if (active.isEmpty) return const SizedBox.shrink();
    final e = active.first;
    final lang = widget.app.strings.lang;
    return StudioPanel(
      key: ValueKey('event_${e.id}'),
      gradient: LinearGradient(colors: [Color(e.color), Color(e.color).withValues(alpha: 0.55)]),
      onTap: widget.onPlay == null ? null : () => widget.onPlay!(e),
      child: Row(children: [
        const Icon(Icons.celebration_rounded, color: Colors.white, size: 32),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(e.title(lang, (k) => xpTx(k, lang)),
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Colors.white)),
            Text('${xpTx('x_event_play', lang)} · ${xpTx('x_event_days', lang, {'d': e.daysLeft(now)})}',
                style: const TextStyle(color: Colors.white)),
          ]),
        ),
        if (widget.onPlay != null) const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 34),
      ]),
    );
  }
}

// ---- Anı paylaş (madde 12) -----------------------------------------------------------

/// Paylaşımı yapan katman (testlerde değiştirilir).
Future<void> Function(List<XFile> files, String text) shareFiles = (files, text) async {
  await SharePlus.instance.share(ShareParams(files: files, text: text));
};

Future<void> showShareMoment(BuildContext context, AppState app, RoundResult r, MomentRecorder moment) async {
  // Çocuk oyunlarında paylaşım ebeveyn kapısının arkasındadır.
  if (app.config.kidsMode && !await parentalGate(context, app)) return;
  if (!context.mounted) return;
  final cardKey = GlobalKey();
  final lang = app.strings.lang;
  final game = app.config.localized(app.config.title, lang);
  final text = xpTx('x_share_text', lang, {'game': game, 'score': r.score});
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ContentWidth(
          maxWidth: 520,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            StudioSheetTitle(xpTx('x_share_moment', lang), icon: Icons.ios_share_rounded),
            RepaintBoundary(key: cardKey, child: ScoreCard(app: app, result: r)),
            const SizedBox(height: 12),
            StudioButton(
              key: const ValueKey('share_card'),
              icon: Icons.image_rounded,
              label: xpTx('x_share_card', lang),
              onPressed: () async {
                final png = await renderPng(cardKey);
                if (png == null) return;
                await shareFiles([XFile.fromData(png, mimeType: 'image/png', name: 'skor.png')], text);
              },
            ),
            const SizedBox(height: 8),
            StudioButton(
              key: const ValueKey('share_clip'),
              tone: StudioButtonTone.ghost,
              icon: Icons.gif_box_rounded,
              label: moment.frameCount == 0 ? xpTx('x_share_none', lang) : xpTx('x_share_clip', lang),
              onPressed: moment.frameCount == 0
                  ? null
                  : () async {
                      final Uint8List? gif = moment.gif();
                      if (gif == null) return;
                      await shareFiles([XFile.fromData(gif, mimeType: 'image/gif', name: 'an.gif')], text);
                    },
            ),
          ]),
        ),
      ),
    ),
  );
}

class ScoreCard extends StatelessWidget {
  final AppState app;
  final RoundResult result;
  const ScoreCard({super.key, required this.app, required this.result});

  @override
  Widget build(BuildContext context) {
    final look = StudioLook.of(context);
    final lang = app.strings.lang;
    return AspectRatio(
      aspectRatio: 1.6,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
            app.config.seedColor,
            look.background.last,
          ]),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(app.config.icon, color: Colors.white, size: 30),
            const SizedBox(width: 8),
            Expanded(
              child: Text(app.config.localized(app.config.title, lang),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
            ),
          ]),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: FittedBox(
                child: Text('${result.score}',
                    style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.w900, height: 1)),
              ),
            ),
          ),
          Row(children: [
            for (var i = 0; i < 3; i++)
              Icon(i < result.stars ? Icons.star_rounded : Icons.star_outline_rounded, color: StudioLook.gold, size: 26),
            const Spacer(),
            Text(app.t(result.won ? 'win_title' : 'lose_title'),
                style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
          ]),
        ]),
      ),
    );
  }
}

// ---- Tekrar ve koç (madde 11) ----------------------------------------------------------

class ReplayScreen extends StatefulWidget {
  final AppState app;
  final MatchRecorder recorder;
  final int seat;
  const ReplayScreen({super.key, required this.app, required this.recorder, this.seat = 0});

  @override
  State<ReplayScreen> createState() => _ReplayScreenState();
}

class _ReplayScreenState extends State<ReplayScreen> {
  int _step = 0;
  Timer? _auto;

  @override
  void dispose() {
    _auto?.cancel();
    super.dispose();
  }

  void _go(int s) => setState(() => _step = s.clamp(0, widget.recorder.moves.length));

  void _toggleAuto() {
    if (_auto != null) {
      _auto!.cancel();
      setState(() => _auto = null);
      return;
    }
    _auto = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (_step >= widget.recorder.moves.length) {
        _auto?.cancel();
        setState(() => _auto = null);
      } else {
        _go(_step + 1);
      }
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.app;
    final rec = widget.recorder;
    final n = rec.moves.length;
    final report = Coach.analyze(rec.moves, seat: widget.seat, scale: rec.scale);
    final cur = _step == 0 ? null : rec.moves[_step - 1];
    final board = rec.boardAt;
    Color gradeColor(MoveGrade g) => switch (g) {
          MoveGrade.best || MoveGrade.good => StudioLook.good,
          MoveGrade.inaccuracy => const Color(0xFFFFC93C),
          MoveGrade.mistake => const Color(0xFFFF9A3C),
          MoveGrade.blunder => StudioLook.bad,
        };
    return StudioScaffold(
      title: _x(app, 'x_analysis'),
      icon: Icons.insights_rounded,
      body: ContentWidth(
        child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          if (board != null)
            StudioPanel(
              // Yatay tablette tahta ekranın en çok %45'i: oynatma düğmeleri ve
              // koç notları kaydırmadan görünür.
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.45),
                child: AspectRatio(aspectRatio: 1.2, child: board(context, _step)),
              ),
            ),
          StudioPanel(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(_step == 0 ? _x(app, 'x_start_pos') : _x(app, 'x_step', {'a': _step, 'b': n}),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              if (cur != null) ...[
                const SizedBox(height: 4),
                Text('${app.t('player_n', {'n': cur.seat + 1})}: ${cur.label}', style: const TextStyle(fontSize: 17)),
                if (cur.evaluated && cur.seat == widget.seat)
                  Text(
                    Coach.grade(cur, rec.scale).index >= MoveGrade.inaccuracy.index
                        ? '${_x(app, Coach.grade(cur, rec.scale).textKey)} · ${_x(app, 'x_better', {'m': cur.bestLabel ?? '?', 'd': Coach.delta(cur.loss)})}'
                        : _x(app, Coach.grade(cur, rec.scale).textKey),
                    style: TextStyle(color: gradeColor(Coach.grade(cur, rec.scale)), fontWeight: FontWeight.w700),
                  ),
              ],
              Slider(
                value: _step.toDouble(),
                max: n.toDouble().clamp(1, double.infinity),
                divisions: n > 0 ? n : 1,
                onChanged: n == 0 ? null : (v) => _go(v.round()),
              ),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                IconButton(
                    tooltip: _x(app, 'x_prev'),
                    iconSize: 32,
                    onPressed: _step > 0 ? () => _go(_step - 1) : null,
                    icon: const Icon(Icons.skip_previous_rounded)),
                IconButton(
                    tooltip: _x(app, 'x_replay'),
                    iconSize: 40,
                    onPressed: n == 0 ? null : _toggleAuto,
                    icon: Icon(_auto == null ? Icons.play_circle_fill_rounded : Icons.pause_circle_filled_rounded)),
                IconButton(
                    tooltip: _x(app, 'x_next'),
                    iconSize: 32,
                    onPressed: _step < n ? () => _go(_step + 1) : null,
                    icon: const Icon(Icons.skip_next_rounded)),
              ]),
            ]),
          ),
          StudioSectionHeader(icon: Icons.school_rounded, title: _x(app, 'x_analysis')),
          StudioPanel(
            key: const ValueKey('coach'),
            child: report.accuracy == null
                ? Text(_x(app, 'x_no_analysis'))
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(_x(app, 'x_accuracy', {'n': report.accuracy!}),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    if (report.topMistakes.isEmpty)
                      Text(_x(app, 'x_no_mistakes'))
                    else ...[
                      Text(_x(app, 'x_top_mistakes'), style: const TextStyle(fontWeight: FontWeight.w800)),
                      for (final m in report.topMistakes)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.flag_rounded, color: gradeColor(m.grade)),
                          title: Text('${_x(app, 'x_step', {'a': m.index + 1, 'b': n})}: ${m.move.label}'),
                          subtitle: Text(_x(app, 'x_better', {'m': m.move.bestLabel ?? '?', 'd': Coach.delta(m.move.loss)})),
                          onTap: () => _go(m.index + 1),
                        ),
                      for (final t in report.tips)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            const Icon(Icons.lightbulb_rounded, color: StudioLook.gold, size: 18),
                            const SizedBox(width: 6),
                            Expanded(child: Text(t)),
                          ]),
                        ),
                    ],
                  ]),
          ),
        ]),
      ),
    );
  }
}
