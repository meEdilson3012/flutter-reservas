import 'package:flutter/material.dart';

/// Cartão de informação (título, avaliação opcional, linha de detalhe, preço e descrição).
class BarberShopInfoCard extends StatelessWidget {
  final String title;
  final String rating;        // vazio = sem badge de avaliação
  final String reviewCount;
  final String address;       // linha de detalhe (endereço, duração…)
  final IconData addressIcon;
  final String price;
  final String discountText;  // vazio = não mostra
  final String description;   // vazio = não mostra

  const BarberShopInfoCard({
    super.key,
    this.title = '',
    this.rating = '',
    this.reviewCount = '',
    this.address = '',
    this.addressIcon = Icons.location_on_outlined,
    this.price = '',
    this.discountText = '',
    this.description = '',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (rating.isNotEmpty) const SizedBox(width: 8),
              if (rating.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2D322C),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Color(0xFFE54D42), size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '$rating$reviewCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (address.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(addressIcon, color: const Color(0xFF9EA39D), size: 16),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    address,
                    style: const TextStyle(color: Color(0xFF9EA39D), fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
          if (price.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  price,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (discountText.isNotEmpty) const SizedBox(width: 8),
                if (discountText.isNotEmpty)
                  Text(
                    discountText,
                    style: const TextStyle(color: Color(0xFF9EA39D), fontSize: 13),
                  ),
              ],
            ),
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(color: Color(0xFFC9CCC8), fontSize: 14, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}
