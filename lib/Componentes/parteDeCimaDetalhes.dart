import 'package:flutter/material.dart';

/*

Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    BarberDetailsHeaderBanner(
      title: 'Details',
      onBack: () => Navigator.pop(context),
      onShare: () {
        // Ação de compartilhar
      },
    ),
    const BarberShopInfoCard(),
  ],
)*/




class BarberDetailsHeaderBanner extends StatefulWidget {
  final String title;
  final List<String> imageUrls;
  final VoidCallback? onBack;
  final VoidCallback? onShare;
  final double height;

  const BarberDetailsHeaderBanner({
    super.key,
    this.title = 'Details',
    this.imageUrls = const [
      'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?auto=format&fit=crop&w=900&q=80',
      'https://images.unsplash.com/photo-1621605815971-fbc98d665033?auto=format&fit=crop&w=900&q=80',
      'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?auto=format&fit=crop&w=900&q=80',
      'https://images.unsplash.com/photo-1585747860715-2ba37e788b70?auto=format&fit=crop&w=900&q=80',
    ],
    this.onBack,
    this.onShare,
    this.height = 290,
  });

  @override
  State<BarberDetailsHeaderBanner> createState() =>
      _BarberDetailsHeaderBannerState();
}

class _BarberDetailsHeaderBannerState extends State<BarberDetailsHeaderBanner> {
  final PageController _pageController = PageController();
  int _currentIndex = 1; // Começa no 2º indicador (pílula verde), como na imagem

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pageController.hasClients && widget.imageUrls.length > 1) {
        _pageController.jumpToPage(
          _currentIndex.clamp(0, widget.imageUrls.length - 1),
        );
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return SizedBox(
      
      height: widget.height,
      width: double.infinity,
      child: Stack(
        
         children: [
            Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 110 + topPadding,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: topPadding + 10,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CircleActionButton(
                  icon: Icons.arrow_back,
                  onTap: widget.onBack ?? () => Navigator.maybePop(context),
                ),
                Text(
                  widget.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.2,
                  ),
                ),
                _CircleActionButton(
                  icon: Icons.share_outlined,
                  onTap: widget.onShare ?? () {},
                ),
              ],
            ),
          ),

         ],
      )
          // Barra superior: Botão Voltar, Título e Botão Compartilhar
          
    );
  }


}

class _CircleActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleActionButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            color: Colors.black87,
            size: 20,
          ),
        ),
      ),
    );
  }
}

