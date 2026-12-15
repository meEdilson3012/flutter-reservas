import 'package:flutter/material.dart';

/*

Padding(
  padding: const EdgeInsets.symmetric(horizontal: 24.0),
  child: GetStartedSlideButton(
    text: 'Get Started',
    onComplete: () {
      // Navegar para a próxima tela ou executar ação
      print('Ação concluída!');
    },
  ),
)*/

class GetStartedSlideButton extends StatefulWidget {
  final VoidCallback onComplete;
  final String text;

  const GetStartedSlideButton({
    super.key,
    required this.onComplete,
    this.text = 'Get Started',
  });

  @override
  State<GetStartedSlideButton> createState() => _GetStartedSlideButtonState();
}

class _GetStartedSlideButtonState extends State<GetStartedSlideButton> {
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
            color: const Color(0xFF39E61E), // Verde vibrante da imagem
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Texto centralizado (desaparece suavemente ao deslizar)
              Opacity(
                opacity: (1 - (_dragPosition / maxDrag)).clamp(0.0, 1.0),
                child: Text(
                  widget.text,
                  style: const TextStyle(
                    color: Color(0xFF0B3B06), // Verde bem escuro para contraste
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),

              // Três setas com opacidade progressiva à direita
              Positioned(
                right: 18,
                child: Opacity(
                  opacity: (1 - (_dragPosition / (maxDrag * 0.5))).clamp(0.0, 1.0),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_right_rounded,
                          color: Color(0x330B3B06), size: 22),
                      Align(
                        widthFactor: 0.5,
                        child: Icon(Icons.chevron_right_rounded,
                            color: Color(0x770B3B06), size: 22),
                      ),
                      Align(
                        widthFactor: 0.5,
                        child: Icon(Icons.chevron_right_rounded,
                            color: Color(0xCC0B3B06), size: 22),
                      ),
                    ],
                  ),
                ),
              ),

              // Botão circular branco deslizável (Thumb)
              Positioned(
                left: _dragPosition,
                child: GestureDetector(
                  onHorizontalDragUpdate: (details) {
                    if (_completed) return;
                    setState(() {
                      _dragPosition = (_dragPosition + details.delta.dx)
                          .clamp(0.0, maxDrag);
                    });
                  },
                  onHorizontalDragEnd: (details) {
                    if (_completed) return;
                    // Se passou de 80% do caminho, completa a ação
                    if (_dragPosition >= maxDrag * 0.8) {
                      setState(() {
                        _dragPosition = maxDrag;
                        _completed = true;
                      });
                      widget.onComplete();
                    } else {
                      // Caso contrário, volta ao início
                      setState(() {
                        _dragPosition = 0.0;
                      });
                    }
                  },
                  child: Container(
                    width: thumbSize,
                    height: thumbSize,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.near_me_outlined, // Ícone equivalente ao da imagem
                        color: Color(0xFF1F242D),
                        size: 24,
                      ),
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