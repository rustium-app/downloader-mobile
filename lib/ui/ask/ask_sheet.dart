import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../model/store.dart';
import '../../platform/native.dart';
import '../../src/rust/api/ask.dart' as rust;
import '../theme.dart';
import '../widgets.dart';
import 'ask_orb.dart';
import 'ask_run.dart';

/// Just ask, as on the computer (Ctrl+K there): type a command or say it, and the orb answers.
/// Every command also has its own button; this is a shortcut to them.
Future<void> openAsk(BuildContext host, Store s, {required VoidCallback showDownloads, required Future<void> Function(String link) openAdd}) =>
    showSheet(host, (_) => AskSheet(store: s, host: host, showDownloads: showDownloads, openAdd: openAdd));

/// The top bar's way in: the orb, still.
class AskButton extends StatelessWidget {
  const AskButton({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TopIcon(tip: 'Just ask  ${key('Mod+K')}', onTap: onTap, child: const AskOrb(size: 30, still: true));
}

class AskSheet extends StatefulWidget {
  const AskSheet({super.key, required this.store, required this.host, required this.showDownloads, required this.openAdd});
  final Store store;

  /// The page Just ask was opened from, to open things on once it closes.
  final BuildContext host;
  final VoidCallback showDownloads;
  final Future<void> Function(String link) openAdd;

  @override
  State<AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<AskSheet> {
  final _text = TextEditingController();
  List<rust.AskCommand> _rows = const [];
  String? _reply;
  bool _replyOk = true;
  OrbMood _mood = OrbMood.idle;
  double _level = 0;
  int _stamp = 0;
  bool _voice = false, _listening = false;

  /// Listening ends by itself after speech and about 0.9 s of quiet, or after 8 s in all, as on
  /// the computer.
  Timer? _quiet;
  DateTime _startedAt = DateTime.now(), _spokeAt = DateTime.now();
  bool _saidSomething = false;

  /// The second press (or the quiet) came: the words are on their way.
  bool _stopping = false;

  /// Back or Escape cancelled the listen: what arrives from it is dropped.
  bool _dropped = false;
  StreamSubscription<Map<String, dynamic>>? _heard;
  Timer? _settle;

  static const _icons = {
    'pause_all': 'pause',
    'resume_all': 'resume',
    'pause': 'pause',
    'resume': 'resume',
    'cancel': 'trash',
    'finish': 'hourglass',
    'left': 'left',
    'copied': 'paste',
    'stream': 'tv',
    'pick_stream': 'stream',
    'folder': 'open',
    'limit': 'speed',
    'only_wifi': 'wifi',
    'every_network': 'connections',
    'help': 'help',
  };

  @override
  void initState() {
    super.initState();
    _suggest();
    _text.addListener(_suggest);
    Voice.available().then((v) {
      if (mounted) setState(() => _voice = v);
    });
    _heard = Voice.events().listen(_onVoice, onError: (_) {});
  }

  @override
  void dispose() {
    if (_listening) Voice.cancel();
    _quiet?.cancel();
    _heard?.cancel();
    _settle?.cancel();
    _text.dispose();
    super.dispose();
  }

  int get _limit => widget.store.settings.overallDown;

  void _suggest() {
    final rows = rust.askSuggest(text: _text.text, limitBps: _limit, max: 8).where(askFits).take(6).toList();
    if (mounted) setState(() => _rows = rows);
  }

  void _answer(String reply, {required bool ok}) {
    _settle?.cancel();
    setState(() {
      _reply = reply;
      _replyOk = ok;
      _mood = ok ? OrbMood.done : OrbMood.unsure;
      _stamp++;
    });
    _settle = Timer(const Duration(milliseconds: 1600), () {
      if (mounted && !_listening) setState(() => _mood = OrbMood.idle);
    });
  }

  Future<void> _submit({bool spoken = false}) async {
    final r = rust.askUnderstand(text: _text.text, limitBps: _limit);
    if (r == null) return;
    if (r.command case final c?) {
      // A spoken cancel waits for a tap on it or Enter, as on the computer.
      if (spoken && c.action == 'cancel') {
        setState(() {
          _mood = OrbMood.idle;
          _reply = 'Tap "${askLabel(c)}" or press Enter to confirm';
          _replyOk = true;
        });
        return;
      }
      return _run(c);
    }
    _answer(r.unsure ?? 'Not sure what to do. Try "pause all" or "what is left"', ok: false);
  }

  Future<void> _run(rust.AskCommand c) async {
    HapticFeedback.selectionClick();
    setState(() => _mood = OrbMood.thinking);
    final done = await runAsk(widget.store, c, host: widget.host, showDownloads: widget.showDownloads, openAdd: widget.openAdd);
    if (!mounted) return;
    if (done.then != null) {
      // It opens something: close first, so the page or player is on top, and say it there.
      final host = widget.host;
      Navigator.of(context).pop();
      if (host.mounted) toast(host, done.reply);
      done.then!();
      return;
    }
    _answer(done.reply, ok: done.ok);
    _text.clear();
  }

  /// One press starts listening at once, the next press stops and answers, as on the
  /// computer. Nothing is held.
  Future<void> _talk() async {
    if (_listening) return _finish();
    if (!_voice) {
      _answer('Voice needs speech recognition on this phone. Type a command instead', ok: false);
      return;
    }
    FocusScope.of(context).unfocus();
    _text.clear();
    switch (await Voice.listen()) {
      case 'ok':
        _hearing();
      case 'permission':
        setState(() => _reply = 'Allow the microphone to talk to Just ask');
      default:
        _answer('Voice is off on this phone. Type a command instead', ok: false);
    }
  }

  /// Stops listening; the words then come in and are answered.
  Future<void> _finish() async {
    if (!_listening || _stopping) return;
    _stopping = true;
    _quiet?.cancel();
    setState(() {
      _mood = OrbMood.thinking;
      _level = 0;
    });
    await Voice.stop();
  }

  /// Back or Escape while listening: what was heard is dropped and Just ask stays open.
  void _cancelListening() {
    _quiet?.cancel();
    _dropped = true;
    Voice.cancel();
    _text.clear();
    setState(() {
      _listening = false;
      _stopping = false;
      _level = 0;
      _mood = OrbMood.idle;
      _reply = null;
      _replyOk = true;
    });
  }

  void _hearing() {
    _startedAt = _spokeAt = DateTime.now();
    _saidSomething = false;
    _stopping = false;
    _dropped = false;
    _quiet?.cancel();
    _quiet = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final now = DateTime.now();
      final long = now.difference(_startedAt) > const Duration(seconds: 8);
      final quiet = _saidSomething && now.difference(_spokeAt) > const Duration(milliseconds: 900);
      if (long || quiet) _finish();
    });
    setState(() {
      _listening = true;
      _mood = OrbMood.listening;
      _reply = "Press the orb again when you're done. Back cancels";
      _replyOk = true;
    });
  }

  void _onVoice(Map<String, dynamic> e) {
    if (!mounted) return;
    switch (e['type']) {
      case 'ready':
        if (!_listening) _hearing();
      case 'level':
        final v = (e['value'] as num).toDouble();
        if (v > 0.25) _spokeAt = DateTime.now();
        if (_listening && !_stopping) setState(() => _level = v);
      case 'partial':
        if (_dropped) return;
        final heard = e['text'] as String? ?? '';
        if (heard.trim().isNotEmpty && heard != _text.text) {
          _saidSomething = true;
          _spokeAt = DateTime.now();
        }
        _text.text = heard;
      case 'end':
        setState(() => _level = 0);
      case 'final':
        _quiet?.cancel();
        if (_dropped) return;
        final said = (e['text'] as String? ?? '').trim();
        setState(() {
          _listening = false;
          _stopping = false;
          _level = 0;
        });
        _text.text = said;
        if (said.isEmpty) {
          _answer("Didn't catch that. Press the orb and speak", ok: false);
        } else {
          _submit(spoken: true);
        }
      case 'denied':
        setState(() => _listening = false);
        _answer('Voice needs the microphone. You can type instead', ok: false);
      case 'error':
        _quiet?.cancel();
        if (_dropped) return;
        setState(() {
          _listening = false;
          _stopping = false;
          _level = 0;
        });
        _answer(switch (e['code']) {
          6 || 7 || -1 => "Didn't catch that. Press the orb and speak",
          9 => 'Voice needs the microphone. You can type instead',
          12 || 13 => 'This phone has no English speech for voice yet. Type a command instead',
          _ => 'Voice stopped. Type a command instead',
        }, ok: false);
    }
  }

  Widget _row(rust.AskCommand c, bool first) => Tooltip(
    message: first ? '${askLabel(c)}  Enter' : askLabel(c),
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => _run(c),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
        child: Row(
          children: [
            Glyph(_icons[c.action] ?? 'help', size: 16),
            const SizedBox(width: 12),
            Expanded(
              child: Text(askLabel(c), maxLines: 1, overflow: TextOverflow.ellipsis, style: txt(13.5)),
            ),
            if (first && _text.text.isNotEmpty) Text('Enter', style: txt(11, color: Rc.faint)),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => PopScope(
    // Back while listening cancels the listen and keeps Just ask open; back again closes it.
    canPop: !_listening,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && _listening) _cancelListening();
    },
    child: CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): () => _listening ? _cancelListening() : Navigator.of(context).maybePop()},
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Just ask', style: txt(16, weight: FontWeight.w600)),
                const Spacer(),
                TopIcon(icon: 'close', tip: 'Close  Esc', onTap: () => Navigator.of(context).maybePop()),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                children: [
                  Tooltip(
                    message: _listening ? "Press the orb again when you're done" : (_voice ? 'Press to talk' : 'Voice is off on this phone'),
                    child: GestureDetector(
                      onTap: _talk,
                      child: AskOrb(size: 68, mood: _mood, level: _level, stamp: _stamp),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 2, 4, 2),
                      decoration: BoxDecoration(
                        color: Rc.sunk,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Rc.lineStrong),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _text,
                              autofocus: !Platform.isIOS,
                              textInputAction: TextInputAction.go,
                              style: txt(14.5),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: 'Ask, like "pause all"',
                                hintStyle: txt(14.5, color: Rc.muted),
                              ),
                              onSubmitted: (_) => _submit(),
                              // Stay ready for the next command after one runs.
                              onEditingComplete: () {},
                            ),
                          ),
                          if (_text.text.isNotEmpty) IconButton(tooltip: 'Clear', icon: const Glyph('close', size: 14), onPressed: _text.clear),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                _reply ?? (_voice ? 'Voice is ready. Press the orb and speak' : 'Type a command'),
                style: txt(12.5, color: _replyOk ? Rc.soft : Rc.amber),
              ),
            ),
            const SizedBox(height: 6),
            for (final (i, c) in _rows.indexed) _row(c, i == 0),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                _voice
                    ? 'Only English commands are supported, typed or spoken. Your voice is heard by this phone alone and never leaves it.'
                    : 'Only English commands are supported. This phone has no on-device speech recognition, so Just ask is typed here.',
                style: txt(11, color: Rc.muted),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
