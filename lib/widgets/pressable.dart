import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

/// Efek tekan untuk semua elemen yang bisa diklik: mengecil, lalu kembali
/// dengan sedikit pantulan. Ripple dimatikan di seluruh app.
///
/// [builder] menerima tingkat tekan 0 (normal) sampai 1 (ditekan) untuk
/// menukar warna. Aksinya tetap langsung jalan saat jari dilepas.
class Pressable extends StatefulWidget {
  /// Skala elemen besar (card dan baris).
  static const double surfaceScale = 0.97;

  final Widget Function(BuildContext context, double pressed) builder;

  /// null = elemen nonaktif, kecuali untuk [Pressable.passive].
  final VoidCallback? onTap;
  final bool enabled;
  final double scale;
  final HitTestBehavior? behavior;

  /// Titik tumpu saat mengecil.
  final Alignment alignment;

  const Pressable({
    super.key,
    required this.builder,
    required this.onTap,
    this.scale = 0.95,
    this.behavior,
    this.alignment = Alignment.center,
  }) : enabled = onTap != null;

  /// Hanya efeknya. Untuk widget yang menangani ketukannya sendiri,
  /// mis. `TextButton`, `Switch`, dan `ExpansionTile`.
  const Pressable.passive({
    super.key,
    required this.builder,
    this.enabled = true,
    this.scale = 0.95,
    this.alignment = Alignment.center,
  })  : onTap = null,
        behavior = null;

  /// Link teks: mengecil dan memudar.
  Pressable.link({
    super.key,
    required Widget child,
    required this.onTap,
    this.behavior,
    this.alignment = Alignment.center,
  })  : enabled = onTap != null,
        scale = 0.95,
        builder =
            ((_, pressed) => Opacity(opacity: 1 - 0.4 * pressed, child: child));

  /// Card dan baris: warnanya tetap, hanya dilapisi warna tipis.
  Pressable.surface({
    super.key,
    required Widget child,
    required this.onTap,
    required double radius,
    bool onDanger = false,
    this.behavior,
  })  : enabled = onTap != null,
        scale = surfaceScale,
        alignment = Alignment.center,
        builder = ((_, pressed) => PressOverlay(
              pressed: pressed,
              radius: radius,
              onDanger: onDanger,
              child: child,
            ));

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with TickerProviderStateMixin {
  static const _minHold = Duration(milliseconds: 100);

  /// Sentuhan terakhir yang sudah dipakai. Elemen terdalam menerima sentuhan
  /// lebih dulu, jadi tombol di dalam card tidak ikut menekan card-nya.
  static int? _claimedPointer;

  late final _scaleController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
    reverseDuration: const Duration(milliseconds: 220),
  );
  late final _colorController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 90),
    reverseDuration: const Duration(milliseconds: 160),
  );
  late final _scaleCurve = CurvedAnimation(
    parent: _scaleController,
    curve: Curves.easeOutCubic,
    // Dibalik, karena saat dilepas nilainya berjalan dari 1 ke 0.
    reverseCurve: Curves.easeOutBack.flipped,
  );
  late final _colorCurve =
      CurvedAnimation(parent: _colorController, curve: Curves.easeOut);

  int? _pointer;
  Offset _start = Offset.zero;
  double _slop = kTouchSlop;

  /// Menunggu kepastian bahwa jari tidak sedang menggeser daftar.
  Timer? _delay;
  Timer? _hold;
  bool _releaseAfterHold = false;

  @override
  void didUpdateWidget(Pressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled && !widget.enabled) _release();
  }

  @override
  void dispose() {
    _delay?.cancel();
    _hold?.cancel();
    _scaleCurve.dispose();
    _colorCurve.dispose();
    _scaleController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  void _press() {
    _delay?.cancel();
    _delay = null;
    _releaseAfterHold = false;
    _scaleController.forward();
    _colorController.forward();
    _hold?.cancel();
    _hold = Timer(_minHold, () {
      _hold = null;
      if (_releaseAfterHold) _animateBack();
    });
  }

  void _animateBack() {
    _releaseAfterHold = false;
    _scaleController.reverse();
    _colorController.reverse();
  }

  /// Kembali normal, tapi ketukan cepat tetap terlihat selama [_minHold].
  void _release() {
    _pointer = null;
    _delay?.cancel();
    _delay = null;
    if (_hold != null) {
      _releaseAfterHold = true;
    } else {
      _animateBack();
    }
  }

  /// Langsung kembali, karena jari ternyata menggeser.
  void _cancel() {
    if (_pointer == null) return;
    _pointer = null;
    _delay?.cancel();
    _delay = null;
    _hold?.cancel();
    _hold = null;
    _animateBack();
  }

  void _onDown(PointerDownEvent event) {
    if (!widget.enabled || event.pointer == _claimedPointer) return;
    _claimedPointer = event.pointer;
    if (_pointer != null) return;
    _pointer = event.pointer;
    _start = event.position;
    final inScrollable =
        context.findAncestorWidgetOfExactType<Scrollable>() != null;
    if (inScrollable) {
      _slop = MediaQuery.maybeGestureSettingsOf(context)?.touchSlop ??
          kTouchSlop;
      _delay = Timer(kPressTimeout, _press);
    } else {
      _slop = kTouchSlop;
      _press();
    }
  }

  void _onMove(PointerMoveEvent event) {
    if (event.pointer == _pointer &&
        (event.position - _start).distance > _slop) {
      _cancel();
    }
  }

  void _onUp(PointerUpEvent event) {
    if (event.pointer != _pointer) return;
    if (_delay != null) _press();
    _release();
  }

  void _onPointerCancel(PointerCancelEvent event) {
    if (event.pointer == _pointer) _cancel();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    Widget result = AnimatedBuilder(
      animation: _colorCurve,
      builder: (context, _) => widget.builder(context, _colorCurve.value),
    );
    result = AnimatedBuilder(
      animation: _scaleCurve,
      builder: (_, child) => Transform.scale(
        scale: reduceMotion ? 1 : 1 - (1 - widget.scale) * _scaleCurve.value,
        alignment: widget.alignment,
        child: child,
      ),
      child: result,
    );
    if (widget.onTap != null) {
      result = GestureDetector(
        onTap: widget.onTap,
        onTapCancel: _cancel,
        behavior: widget.behavior,
        child: result,
      );
    }
    return Listener(
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: _onUp,
      onPointerCancel: _onPointerCancel,
      child: result,
    );
  }
}

/// Bagian di dalam [Pressable] yang tidak bisa diklik, jadi sentuhan di
/// sini tidak memunculkan efek.
class PressableBarrier extends StatelessWidget {
  final Widget child;

  const PressableBarrier({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (event) =>
          _PressableState._claimedPointer = event.pointer,
      child: child,
    );
  }
}

/// Lapisan tipis di atas card selama ditekan.
class PressOverlay extends StatelessWidget {
  final double pressed;
  final double radius;

  /// true = lapisan putih untuk card merah, selain itu mint.
  final bool onDanger;
  final Widget child;

  const PressOverlay({
    super.key,
    required this.pressed,
    required this.radius,
    required this.child,
    this.onDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: pressed == 0
          ? const BoxDecoration()
          : BoxDecoration(
              color: onDanger
                  ? AppColors.white.withValues(alpha: 0.15 * pressed)
                  : AppColors.mint.withValues(alpha: 0.35 * pressed),
              // Multiply: bidang putih menjadi mint, teksnya tetap gelap.
              backgroundBlendMode: onDanger ? null : BlendMode.multiply,
              borderRadius: BorderRadius.circular(radius),
            ),
      child: child,
    );
  }
}
