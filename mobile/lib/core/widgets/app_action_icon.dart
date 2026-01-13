import 'package:flutter/material.dart';

class AppActionIcon extends StatefulWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final int? badge;
  final Color? iconColor;
  final Color? backgroundColor;
  final double? size;
  final bool withScaleAnimation;

  const AppActionIcon({
    super.key,
    required this.icon,
    required this.onPressed,
    this.badge,
    this.iconColor,
    this.backgroundColor,
    this.size = 24,
    this.withScaleAnimation = true,
  });

  @override
  State<AppActionIcon> createState() => _AppActionIconState();
}

class _AppActionIconState extends State<AppActionIcon> {
  bool _isPressed = false;
  double _scale = 1.0;

  void _onTapDown(TapDownDetails details) {
    setState(() {
      _isPressed = true;
      _scale = 0.9;
    });
  }

  void _onTapUp(TapUpDetails details) {
    setState(() {
      _isPressed = false;
      _scale = 1.0;
    });
  }

  void _onTapCancel() {
    setState(() {
      _isPressed = false;
      _scale = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onPressed,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Latar belakang dengan animasi
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _isPressed
                    ? (widget.backgroundColor ?? Colors.grey.shade200)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: AnimatedScale(
                duration: const Duration(milliseconds: 200),
                scale: widget.withScaleAnimation ? _scale : 1.0,
                child: Icon(
                  widget.icon,
                  size: widget.size,
                  color: widget.iconColor ?? Colors.grey.shade800,
                ),
              ),
            ),

            // Badge dengan animasi
            if (widget.badge != null && widget.badge! > 0)
              Positioned(
                right: 2,
                top: 2,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (child, animation) =>
                      ScaleTransition(scale: animation, child: child),
                  child: Container(
                    key: ValueKey(widget.badge),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.4),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        widget.badge! > 9 ? '9+' : widget.badge.toString(),
                        style: const TextStyle(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
