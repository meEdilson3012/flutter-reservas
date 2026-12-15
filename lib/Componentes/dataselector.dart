
import 'package:flutter/material.dart';

/*

HorizontalDateSelector(
  onDateSelected: (date) {
    print('Data selecionada: $date');

    // Atualizar horários disponíveis
    // ou carregar agendamentos do dia
  },
)*/

class HorizontalDateSelector extends StatefulWidget {
  final ValueChanged<DateTime>? onDateSelected;
  final int dias;

  const HorizontalDateSelector({
    super.key,
    this.onDateSelected,
    this.dias = 14,
  });

  @override
  State<HorizontalDateSelector> createState() =>
      _HorizontalDateSelectorState();
}

class _HorizontalDateSelectorState
    extends State<HorizontalDateSelector> {

  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    selectedDate = DateTime(n.year, n.month, n.day);
  }

  final List<String> weekDays = [
    'Seg', 'Ter', 'Qua', 'Qui',
    'Sex', 'Sáb', 'Dom'
  ];

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    // Exibe os próximos 7 dias
    final dates = List.generate(
      widget.dias,
      (index) => DateTime(
        today.year,
        today.month,
        today.day + index,
      ),
    );

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: dates.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final date = dates[index];

          final isSelected =
              date.year == selectedDate.year &&
              date.month == selectedDate.month &&
              date.day == selectedDate.day;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedDate = date;
              });

              widget.onDateSelected?.call(date);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 78,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF39ED22)
                    : const Color(0xFF0D1A10),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    date.day.toString().padLeft(2, '0'),
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF10200F)
                          : Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    weekDays[date.weekday - 1],
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF10200F)
                          : Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
