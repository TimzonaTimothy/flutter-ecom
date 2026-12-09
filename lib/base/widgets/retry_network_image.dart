import 'dart:async';

import 'package:flutter/material.dart';

import '../res/styles/app_styles.dart';

/// `Image.network` that shows a placeholder while loading and retries
/// failed loads (e.g. a server waking up or rate-limiting) a few times with
/// backoff, instead of staying blank until the screen happens to rebuild.
class RetryNetworkImage extends StatefulWidget {
  const RetryNetworkImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.maxRetries = 3,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final int maxRetries;

  @override
  State<RetryNetworkImage> createState() => _RetryNetworkImageState();
}

class _RetryNetworkImageState extends State<RetryNetworkImage> {
  int _attempt = 0;
  Timer? _retryTimer;

  @override
  void didUpdateWidget(RetryNetworkImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _retryTimer?.cancel();
      _retryTimer = null;
      _attempt = 0;
    }
  }

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  void _scheduleRetry() {
    if (_retryTimer != null || _attempt >= widget.maxRetries) return;
    _retryTimer = Timer(Duration(seconds: 1 << _attempt), () {
      if (!mounted) return;
      NetworkImage(widget.url).evict();
      setState(() {
        _attempt++;
        _retryTimer = null;
      });
    });
  }

  Widget _placeholder({bool failed = false}) => Container(
        width: widget.width,
        height: widget.height,
        color: AppStyles.whiteSmokeColor.withValues(alpha: .25),
        alignment: Alignment.center,
        child: failed
            ? Icon(Icons.image_not_supported_outlined,
                color: AppStyles.greColor)
            : null,
      );

  @override
  Widget build(BuildContext context) {
    if (widget.url.isEmpty) return _placeholder(failed: true);
    return Image.network(
      widget.url,
      key: ValueKey(_attempt), // new attempt => fresh load
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      gaplessPlayback: true,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : _placeholder(),
      errorBuilder: (context, error, stackTrace) {
        final willRetry = _attempt < widget.maxRetries;
        if (willRetry) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => mounted ? _scheduleRetry() : null);
        }
        return _placeholder(failed: !willRetry);
      },
    );
  }
}
