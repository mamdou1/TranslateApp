import 'package:flutter/material.dart';
import '../../screens/overlay/overlay_entry_point.dart';
import '../../../../core/constants/app_constants.dart';

/// Bulle flottante de contrôle affichée en superposition.
/// - Appui court  → déclenche traduction
/// - Appui long   → menu contextuel (effacer, fermer)
/// Déplaçable librement sur l'écran.
class FloatingBubble extends StatefulWidget {
  final OverlayStatus status;
  final VoidCallback  onTap;
  final VoidCallback  onClear;
  final VoidCallback  onClose;

  const FloatingBubble({
    super.key,
    required this.status,
    required this.onTap,
    required this.onClear,
    required this.onClose,
  });

  @override
  State<FloatingBubble> createState() => _FloatingBubbleState();
}

class _FloatingBubbleState extends State<FloatingBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double>   _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pulseAnim = Tween(begin: 1.0, end: 1.12).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(FloatingBubble old) {
    super.didUpdateWidget(old);
    if (widget.status == OverlayStatus.loading) {
      _pulseCtrl.repeat(reverse: true);
    } else {
      _pulseCtrl.stop();
      _pulseCtrl.reset();
    }
  }

  Color get _bubbleColor {
    switch (widget.status) {
      case OverlayStatus.loading    : return Colors.orange;
      case OverlayStatus.translated : return Colors.green;
      case OverlayStatus.error      :
      case OverlayStatus.fallback   : return Colors.red;
      default                       : return const Color(0xFF2563EB);
    }
  }

  IconData get _bubbleIcon {
    switch (widget.status) {
      case OverlayStatus.loading    : return Icons.hourglass_top;
      case OverlayStatus.translated : return Icons.check_rounded;
      case OverlayStatus.noText     : return Icons.text_fields_outlined;
      case OverlayStatus.error      :
      case OverlayStatus.fallback   : return Icons.warning_amber_rounded;
      default                       : return Icons.translate_rounded;
    }
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.clear_all),
              title: const Text('Effacer la traduction'),
              onTap: () { Navigator.pop(context); widget.onClear(); },
            ),
            ListTile(
              leading: const Icon(Icons.close, color: Colors.red),
              title: const Text('Fermer l\'overlay',
                style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                widget.onClose();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
        onTap     : widget.onTap,
        onLongPress: () => _showContextMenu(context),
        child: AnimatedBuilder(
          animation: _pulseAnim,
          builder : (_, child) => Transform.scale(
            scale: widget.status == OverlayStatus.loading
                ? _pulseAnim.value
                : 1.0,
            child: child,
          ),
          child: Container(
            width : AppConstants.overlayBubbleSize,
            height: AppConstants.overlayBubbleSize,
            decoration: BoxDecoration(
              color      : _bubbleColor,
              shape      : BoxShape.circle,
              boxShadow  : [
                BoxShadow(
                  color  : _bubbleColor.withValues(alpha: 0.4),
                  blurRadius   : 12,
                  spreadRadius : 2,
                )
              ],
            ),
            child: Icon(_bubbleIcon, color: Colors.white, size: 28),
          ),
        ),
    );
  }
}
