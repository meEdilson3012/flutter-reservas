import 'package:flutter/material.dart';

/// Botão de deslizar para confirmar. Para o repor depois de uma falha,
/// reconstrua-o com outra `key`.
class GetStartedSlideButtonSemIcone extends StatefulWidget {
  final VoidCallback onComplete;
  final String text;

  const GetStartedSlideButtonSemIcone({
    super.key,
    required this.onComplete,
    this.text = 'Fazer Agendamento',
  });

  @override
  State<GetStartedSlideButtonSemIcone> createState() => _GetStartedSlideButtonState();
}

class _GetStartedSlideButtonState extends State<GetStartedSlideButtonSemIcone> {
  double _dragPosition = 0.0;
  bool _completed = false;

  @override
  Widget build(BuildContext context) {
    const double height = 64.0;
    const double padding = 6.0;
    const double thumbSize = height - (padding * 2);

    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxWidth = constraints.maxWidth;
        final double maxDrag = maxWidth - thumbSize - (padding * 2);

        return Container(
          height: height,
          width: maxWidth,
          padding: const EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: const Color(0xFF39E61E),
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: (1 - (_dragPosition / maxDrag)).clamp(0.0, 1.0),
                child: Text(
                  widget.text,
                  style: const TextStyle(
                    color: Color(0xFF0B3B06),
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              Positioned(
                right: 18,
                child: Opacity(
                  opacity: (1 - (_dragPosition / (maxDrag * 0.5))).clamp(0.0, 1.0),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_right_rounded, color: Color(0x330B3B06), size: 22),
                      Align(
                        widthFactor: 0.5,
                        child: Icon(Icons.chevron_right_rounded, color: Color(0x770B3B06), size: 22),
                      ),
                      Align(
                        widthFactor: 0.5,
                        child: Icon(Icons.chevron_right_rounded, color: Color(0xCC0B3B06), size: 22),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: _dragPosition,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    if (_completed) return;
                    setState(() {
                      _dragPosition = (_dragPosition + details.delta.dx).clamp(0.0, maxDrag);
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    if (_completed) return;
                    if (_dragPosition >= maxDrag * 0.8) {
                      setState(() {
                        _dragPosition = maxDrag;
                        _completed = true;
                      });
                      widget.onComplete();
                    } else {
                      setState(() => _dragPosition = 0.0);
                    }
                  },
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const Center(
                      child: Icon(Icons.near_me_outlined, color: Color(0xFF1F242D), size: 24),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
