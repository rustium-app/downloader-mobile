import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../l10n/l10n.dart';
import '../model/store.dart';
import '../platform/native.dart';
import '../src/rust/api/tv.dart' as tv;
import 'orb.dart';
import 'theme.dart';
import 'widgets.dart';

/// Send a finished file to another screen: TVs on the same Wi-Fi play it directly, and any
/// laptop, tablet or phone opens it in its browser from the link or the code.
class TvPage extends StatefulWidget {
  const TvPage({super.key, required this.job});
  final Job job;

  @override
  State<TvPage> createState() => _TvPageState();
}

class _TvPageState extends State<TvPage> {
  tv.SharedFile? _file;
  List<tv.Screen> _screens = const [];
  String? _error;
  String? _playing;
  Timer? _t;
  int _ticks = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await Native.tvListening(true);
      await tv.tvStart(deviceName: await Native.deviceName());
      final file = await tv.tvShare(path: widget.job.path, title: widget.job.name);
      if (!mounted) return;
      setState(() => _file = file);
      _t = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        _ticks++;
        // Ask again now and then: TVs that were asleep answer late.
        if (_ticks % 8 == 0) tv.tvRefresh();
        setState(() => _screens = tv.tvScreens());
      });
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    Native.tvListening(false);
    super.dispose();
  }

  Future<void> _play(tv.Screen s) async {
    try {
      await tv.tvPlay(screenId: s.id, fileId: _file!.id);
      setState(() => _playing = s.id);
    } catch (e) {
      if (mounted) toast(context, context.l.tvDidNotStart('$e'));
    }
  }

  @override
  Widget build(BuildContext context) => PageFrame(
    title: context.l.tvTitle,
    subtitle: widget.job.name,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
      children: [
        Panel(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
          child: Column(
            children: [
              StreamOrb(size: 150, energy: _screens.isEmpty ? 0.35 : 0.6),
              const SizedBox(height: 10),
              Text(_screens.isEmpty ? context.l.tvLooking : context.l.tvFound, style: txt(15, weight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                context.l.tvExplainer,
                textAlign: TextAlign.center,
                style: txt(12, color: Rc.soft),
              ),
              const SizedBox(height: 12),
              // New screens drop in below the sphere.
              AnimatedSize(
                duration: const Duration(milliseconds: 380),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: Column(
                  children: [for (final s in _screens) _Drop(key: ValueKey(s.id), child: _screen(s))],
                ),
              ),
            ],
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: txt(12.5, color: Rc.red)),
          ),
        if (_file != null) ...[const SizedBox(height: 16), _browser(_file!)],
      ],
    ),
  );

  Widget _screen(tv.Screen s) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Container(
      decoration: BoxDecoration(
        color: Rc.raised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _playing == s.id ? Rc.n2.withValues(alpha: 0.6) : Rc.line),
      ),
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      child: Row(
        children: [
          const Glyph('tv', size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.name, style: txt(14, weight: FontWeight.w500)),
                Text(s.model ?? s.ip, style: txt(11.5, color: Rc.muted)),
              ],
            ),
          ),
          if (_playing == s.id)
            IconPill(
              icon: 'close',
              tip: context.l.tvStopTip,
              label: context.l.tvStop,
              size: 34,
              onTap: () {
                tv.tvStop(screenId: s.id);
                setState(() => _playing = null);
              },
            )
          else
            IconPill(icon: 'play', tip: context.l.tvPlayOn(s.name), label: context.l.tvPlay, size: 34, tint: Rc.n2, filled: true, onTap: () => _play(s)),
        ],
      ),
    ),
  );

  Widget _browser(tv.SharedFile f) => Panel(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Glyph('screens', size: 18),
            const SizedBox(width: 10),
            Text(context.l.tvOtherDevice, style: txt(14.5, weight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          context.l.tvScanOrType,
          style: txt(12.5, color: Rc.soft),
        ),
        const SizedBox(height: 14),
        Center(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: QrImageView(data: f.page, size: 180, padding: EdgeInsets.zero, backgroundColor: Colors.white),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: SelectableText(
            f.page,
            textAlign: TextAlign.center,
            style: fig(13.5, color: Rc.n2),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(context.l.tvTypeExactly, style: txt(11, color: Rc.faint)),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconPill(
              icon: 'link',
              label: context.l.tvCopyLink,
              tip: '${context.l.tvCopyLink}  ${key('Mod+C')}',
              size: 38,
              onTap: () {
                Native.copy(f.page);
                toast(context, context.l.tvLinkCopied);
              },
            ),
            const SizedBox(width: 8),
            IconPill(icon: 'upload', label: context.l.tvSendLink, tip: context.l.tvSendLinkTip, size: 38, onTap: () => Native.shareText(f.page)),
          ],
        ),
      ],
    ),
  );
}

/// A row that drops in from above and fades up, once.
class _Drop extends StatefulWidget {
  const _Drop({super.key, required this.child});
  final Widget child;

  @override
  State<_Drop> createState() => _DropState();
}

class _DropState extends State<_Drop> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 420))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: a,
      child: AnimatedBuilder(
        animation: a,
        builder: (_, child) => Transform.translate(offset: Offset(0, -12 * (1 - a.value)), child: child),
        child: widget.child,
      ),
    );
  }
}
