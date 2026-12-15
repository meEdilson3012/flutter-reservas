
import 'dart:ui';
import 'package:flutter/material.dart';

/*
final searchController = TextEditingController();

SearchNearbyWidget(
  controller: searchController,
  onChanged: (value) {
    debugPrint('Pesquisa: $value');
  },
  onSearch: () {
    debugPrint('Pesquisar: ${searchController.text}');
  },
)*/

class SearchNearbyWidget extends StatelessWidget {
  final TextEditingController? controller;
  final VoidCallback? onSearch;
  final ValueChanged<String>? onChanged;
  final String hintText;

  const SearchNearbyWidget({
    super.key,
    this.controller,
    this.onSearch,
    this.onChanged,
    this.hintText = 'Procurar serviço',
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF071C0D).withOpacity(0.94),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: const Color(0xFF183B20),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search,
                color: Color(0xFF35A64F),
                size: 25,
              ),

              const SizedBox(width: 14),

              Container(
                height: 24,
                width: 1,
                color: Colors.white.withOpacity(0.12),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  cursorColor: const Color(0xFF35A64F),
                  decoration: InputDecoration(
                    hintText: hintText,
                    hintStyle: TextStyle(
                      color: Colors.white.withOpacity(0.65),
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),

              GestureDetector(
                onTap: onSearch,
                child: const Icon(
                  Icons.search,
                  color: Color(0xFF35A64F),
                  size: 25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
