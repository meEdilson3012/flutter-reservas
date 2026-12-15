
import 'package:flutter/material.dart';

/*

ServiceCategoryFilter(
  categories: const [
    'All Services',
    'Living Room',
    'Bed Room',
    'Kitchen',
    'Bathroom',
  ],
  onSelected: (category) {
    print('Categoria selecionada: $category');

    // Filtrar os serviços pela categoria
  },
)*/

class ServiceCategoryFilter extends StatefulWidget {
  final List<String> categories;
  final ValueChanged<String>? onSelected;

  const ServiceCategoryFilter({
    super.key,
    this.categories = const [
      'All Services',
      'Living Room',
      'Bed Room',
    ],
    this.onSelected,
  });

  @override
  State<ServiceCategoryFilter> createState() =>
      _ServiceCategoryFilterState();
}

class _ServiceCategoryFilterState
    extends State<ServiceCategoryFilter> {

  late String selectedCategory;

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.categories.isEmpty ? '' : widget.categories.first;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: widget.categories.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final category = widget.categories[index];
          final isSelected = selectedCategory == category;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = category;
              });

              widget.onSelected?.call(category);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF39ED22)
                    : const Color(0xFF101C12),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Center(
                child: Text(
                  category,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? const Color(0xFF10200F)
                        : Colors.white70,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
