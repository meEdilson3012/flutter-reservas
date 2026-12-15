import 'package:flutter/material.dart';


/*

BookingDateTimeSelector(
  monthTitle: 'August 2025',
  onDaySelected: (day) {
    // Dia selecionado
  },
  onTimeSelected: (time) {
    // Horário selecionado
  },
)*/

class BookingDateTimeSelector extends StatefulWidget {
  final String monthTitle;
  final List<BookingDayItem> days;
  final List<String> timeSlots;
  final int initialDayIndex;
  final int initialTimeIndex;
  final String durationLabel;
  final ValueChanged<BookingDayItem>? onDaySelected;
  final ValueChanged<String>? onTimeSelected;

  const BookingDateTimeSelector({
    super.key,
    this.monthTitle = 'August 2025',
    this.days = const [
      BookingDayItem(weekday: 'Sun', day: 12),
      BookingDayItem(weekday: 'Mon', day: 13),
      BookingDayItem(weekday: 'Tue', day: 14),
      BookingDayItem(weekday: 'Wed', day: 15),
      BookingDayItem(weekday: 'Thu', day: 16),
      BookingDayItem(weekday: 'Fri', day: 17),
      BookingDayItem(weekday: 'Sat', day: 18),
    ],
    this.timeSlots = const [
      '10:30',
      '11:30',
      '12:30',
      '01:30',
      '02:30',
    ],
    this.initialDayIndex = 3,
    this.initialTimeIndex = 1,
    this.durationLabel = '11:30 - 12:30',
    this.onDaySelected,
    this.onTimeSelected,
  });

  @override
  State<BookingDateTimeSelector> createState() =>
      _BookingDateTimeSelectorState();
}

class _BookingDateTimeSelectorState extends State<BookingDateTimeSelector> {
  static const Color _bgColor = Color(0xFF0A1008);
  static const Color _surfaceColor = Color(0xFF182016);
  static const Color _mutedSurfaceColor = Color(0xFF232C21);
  static const Color _accentGreen = Color(0xFF39E51C);
  static const Color _textSecondary = Color(0xFF9EA39D);

  late int _selectedDayIndex;
  late int _selectedTimeIndex;

  @override
  void initState() {
    super.initState();
    _selectedDayIndex =
        widget.initialDayIndex.clamp(0, widget.days.length - 1);
    _selectedTimeIndex =
        widget.initialTimeIndex.clamp(0, widget.timeSlots.length - 1);
  }

  String get _formattedSummaryDate {
    final selectedDay = widget.days[_selectedDayIndex];
    final weekdayFull = _fullWeekdayName(selectedDay.weekday);
    final monthName = widget.monthTitle.split(' ').first;
    return '$weekdayFull, $monthName ${selectedDay.day}';
  }

  String _fullWeekdayName(String shortName) {
    switch (shortName.toLowerCase()) {
      case 'sun':
        return 'Sunday';
      case 'mon':
        return 'Monday';
      case 'tue':
        return 'Tuesday';
      case 'wed':
        return 'Wednesday';
      case 'thu':
        return 'Thursday';
      case 'fri':
        return 'Friday';
      case 'sat':
        return 'Saturday';
      default:
        return shortName;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedTime = widget.timeSlots[_selectedTimeIndex];

    return Container(
      color: _bgColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho do mês
          Text(
            widget.monthTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),

          // Seletor semanal de dias em formato cápsula
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(widget.days.length, (index) {
              final item = widget.days[index];
              final isSelected = index == _selectedDayIndex;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => _selectedDayIndex = index);
                    widget.onDaySelected?.call(item);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? _accentGreen : _surfaceColor,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          item.weekday,
                          style: TextStyle(
                            color: isSelected ? Colors.black : _textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.black
                                : _mutedSurfaceColor,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${item.day}',
                            style: TextStyle(
                              color: isSelected ? _accentGreen : Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 22),

          // Secção de horários
          const Text(
            'Time',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(widget.timeSlots.length, (index) {
                final slot = widget.timeSlots[index];
                final isSelected = index == _selectedTimeIndex;

                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _selectedTimeIndex = index);
                      widget.onTimeSelected?.call(slot);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected ? _accentGreen : _surfaceColor,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: isSelected
                              ? _accentGreen
                              : const Color(0xFF2B3529),
                        ),
                      ),
                      child: Text(
                        slot,
                        style: TextStyle(
                          color: isSelected ? Colors.black : _textSecondary,
                          fontSize: 14,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 18),

          // Barra de resumo da data e horário selecionados
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _surfaceColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF263024)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  color: _accentGreen,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _formattedSummaryDate,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  selectedTime == '11:30' && widget.durationLabel.isNotEmpty
                      ? widget.durationLabel
                      : selectedTime,
                  style: const TextStyle(
                    color: _accentGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BookingDayItem {
  final String weekday;
  final int day;

  const BookingDayItem({
    required this.weekday,
    required this.day,
  });
}