import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../res/styles/app_styles.dart';
import '../utils/app_settings.dart';

enum ToastType { success, error, info }

/// Minimal frosted-glass toast that drops in from the top.
///
/// One toast at a time: showing a new one replaces the current one.
/// Tap it or swipe it up to dismiss early.
class AppToast {
  AppToast._();

  static _ToastHandle? _current;

  static void _haptic(ToastType type) => switch (type) {
        ToastType.success => HapticFeedback.lightImpact(),
        ToastType.error => HapticFeedback.mediumImpact(),
        ToastType.info => HapticFeedback.selectionClick(),
      };

  /// The top-level Overlay when the app isn't a GetMaterialApp (e.g. a plain
  /// MaterialApp in tests or embedded screens).
  static OverlayState? _rootOverlay() {
    OverlayState? found;
    void visit(Element element) {
      if (found != null) return;
      if (element is StatefulElement && element.state is OverlayState) {
        found = element.state as OverlayState;
        return;
      }
      element.visitChildElements(visit);
    }

    final root = WidgetsBinding.instance.rootElement;
    if (root != null) visit(root);
    return found;
  }

  static void show(
    String message, {
    String? title,
    ToastType type = ToastType.info,
    Duration? duration,
  }) {
    final overlay = Get.key.currentState?.overlay ?? _rootOverlay();
    if (overlay == null) return; // app not mounted yet (e.g. during startup)

    _current?.dismiss(fast: true);

    if (AppSettings.haptics.value) _haptic(type);
    SemanticsService.sendAnnouncement(
      View.of(overlay.context),
      [if (title != null) title, message].join('. '),
      TextDirection.ltr,
    );

    // Long enough to read: ~2.5s plus a little per word, capped.
    final readTime = duration ??
        Duration(
          milliseconds: (2500 + message.length * 35)
              .clamp(2500, type == ToastType.error ? 6000 : 4500),
        );

    final handle = _ToastHandle();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastView(
        handle: handle,
        message: message,
        title: title,
        type: type,
        duration: readTime,
        onGone: () {
          entry.remove();
          if (identical(_current, handle)) _current = null;
        },
      ),
    );
    _current = handle;
    overlay.insert(entry);
  }
}

class _ToastHandle {
  void Function({bool fast})? _dismiss;
  void dismiss({bool fast = false}) => _dismiss?.call(fast: fast);
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    required this.handle,
    required this.message,
    required this.title,
    required this.type,
    required this.duration,
    required this.onGone,
  });

  final _ToastHandle handle;
  final String message;
  final String? title;
  final ToastType type;
  final Duration duration;
  final VoidCallback onGone;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    reverseDuration: const Duration(milliseconds: 220),
  );
  late final Animation<Offset> _slide = Tween(
    begin: const Offset(0, -1.4),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutBack,
    reverseCurve: Curves.easeInCubic,
  ));
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, .5, curve: Curves.easeOut),
  );
  // The icon pops in just after the pill lands.
  late final Animation<double> _iconPop = CurvedAnimation(
    parent: _controller,
    curve: const Interval(.35, 1, curve: Curves.elasticOut),
  );

  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    widget.handle._dismiss = _dismiss;
    _controller.forward();
    _timer = Timer(widget.duration, _dismiss);
  }

  Future<void> _dismiss({bool fast = false}) async {
    if (_closing || !mounted) return;
    _closing = true;
    _timer?.cancel();
    if (fast) _controller.reverseDuration = const Duration(milliseconds: 120);
    await _controller.reverse();
    widget.onGone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  (IconData, Color) get _style => switch (widget.type) {
        ToastType.success => (Icons.check_rounded, const Color(0xFF22C55E)),
        ToastType.error => (Icons.close_rounded, const Color(0xFFEF4444)),
        ToastType.info => (Icons.info_outline_rounded, AppStyles.primaryColor),
      };

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _style;
    final hasTitle = widget.title != null && widget.title!.isNotEmpty;

    return Positioned(
      top: MediaQuery.paddingOf(context).top + 8,
      left: 16,
      right: 16,
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(
                opacity: _fade,
                child: Dismissible(
                  key: const ValueKey('toast'),
                  direction: DismissDirection.up,
                  onDismissed: (_) {
                    _closing = true;
                    _timer?.cancel();
                    widget.onGone();
                  },
                  child: GestureDetector(
                    onTap: _dismiss,
                    child: _glass(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ScaleTransition(
                            scale: _iconPop,
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: .16),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(icon, size: 16, color: color),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (hasTitle)
                                  Text(
                                    widget.title!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xE6111111),
                                    ),
                                  ),
                                Text(
                                  widget.message,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 1.3,
                                    fontWeight: hasTitle
                                        ? FontWeight.w400
                                        : FontWeight.w500,
                                    color: hasTitle
                                        ? const Color(0x99111111)
                                        : const Color(0xD9111111),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Frosted pill: blurred backdrop, translucent white fill, hairline
  /// highlight border and a soft floating shadow.
  Widget _glass(Widget child) {
    const radius = BorderRadius.all(Radius.circular(22));
    return Material(
      type: MaterialType.transparency,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: .72),
                    Colors.white.withValues(alpha: .52),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: .7),
                  width: .8,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
