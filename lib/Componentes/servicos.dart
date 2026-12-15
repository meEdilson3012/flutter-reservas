import 'package:flutter/material.dart';

class ServiceItem {
  final String name;
  final double price;
  final String imageUrl;
  final bool horizontal;
  final String subtitle;     // ex.: duração
  final String? priceLabel;  // preço já formatado (com moeda)
  final Object? payload;     // objeto original (Servico)

  const ServiceItem({
    required this.name,
    required this.price,
    required this.horizontal,
    this.imageUrl = '',
    this.subtitle = '',
    this.priceLabel,
    this.payload,
  });
}

class DarkHairdressingSection extends StatelessWidget {
  final String title;
  final List<ServiceItem> items;
  final VoidCallback? onSeeAll;
  final ValueChanged<ServiceItem>? onItemTap;
  final ValueChanged<ServiceItem>? onAddTap;
  final String emptyText;

  const DarkHairdressingSection({
    super.key,
    this.title = 'Serviços',
    required this.items,
    this.onSeeAll,
    this.onItemTap,
    this.onAddTap,
    this.emptyText = 'Nenhum serviço encontrado.',
  });

  @override
  Widget build(BuildContext context) {
    const double gap = 14.0;

    // Agrupa a lista de 2 em 2
    final List<List<ServiceItem>> pairs = [
      for (int i = 0; i < items.length; i += 2)
        items.sublist(i, (i + 2).clamp(0, items.length)),
    ];

    Widget buildCard(ServiceItem item) {
      return _DarkServiceCard(
        item: item,
        onTap: () => onItemTap?.call(item),
        onAdd: () => onAddTap?.call(item),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              if (onSeeAll != null)
                GestureDetector(
                  onTap: onSeeAll,
                  child: const Text(
                    'Ver todos',
                    style: TextStyle(
                      color: Color(0xFF9E9EA8),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24),
            child: Text(emptyText, style: const TextStyle(color: Color(0xFF9E9EA8))),
          )
        else if (!items.first.horizontal)
          // Modo grelha: 2 cards lado a lado por linha
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(pairs.length, (rowIndex) {
                final pair = pairs[rowIndex];
                return Padding(
                  padding: EdgeInsets.only(bottom: rowIndex == pairs.length - 1 ? 0 : gap),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: buildCard(pair[0])),
                      const SizedBox(width: gap),
                      Expanded(child: pair.length > 1 ? buildCard(pair[1]) : const SizedBox()),
                    ],
                  ),
                );
              }),
            ),
          )
        else
          // Modo horizontal: 2 cards empilhados por coluna, com scroll horizontal
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(pairs.length, (colIndex) {
                final pair = pairs[colIndex];
                return Padding(
                  padding: EdgeInsets.only(right: colIndex == pairs.length - 1 ? 0 : gap),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      buildCard(pair[0]),
                      if (pair.length > 1) ...[
                        const SizedBox(height: gap),
                        buildCard(pair[1]),
                      ],
                    ],
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _DarkServiceCard extends StatelessWidget {
  final ServiceItem item;
  final VoidCallback? onTap;
  final VoidCallback? onAdd;

  const _DarkServiceCard({required this.item, this.onTap, this.onAdd});

  Widget _placeholder() => Container(
        color: const Color(0xFF26262C),
        alignment: Alignment.center,
        child: const Icon(Icons.content_cut, color: Color(0xFF8E8E98), size: 28),
      );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 168,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C20),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF2B2B31), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 1.25,
                child: item.imageUrl.isEmpty
                    ? _placeholder()
                    : Image.network(
                        item.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _placeholder(),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFEAEAEF),
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (item.subtitle.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                item.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF9E9EA8), fontSize: 12),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    item.priceLabel ?? item.price.toStringAsFixed(2),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Material(
                  color: const Color(0xFF39ED22),
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onAdd,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 34,
                      height: 34,
                      child: Icon(Icons.add, color: Color(0xFF0B3B06), size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
