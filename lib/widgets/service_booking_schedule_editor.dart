import 'package:flutter/material.dart';
import 'package:tapni_app/models/service_schedule.dart';
import 'package:tapni_app/widgets/biz_ui.dart';

class ServiceBookingScheduleEditor extends StatelessWidget {
  final ServiceSchedule schedule;
  final ValueChanged<ServiceSchedule> onChanged;
  final bool cateringPreferred;

  const ServiceBookingScheduleEditor({
    super.key,
    required this.schedule,
    required this.onChanged,
    this.cateringPreferred = false,
  });

  static const _slotLengths = [15, 20, 30, 45, 60, 90, 120];
  static const _dayLabels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  static String _hourLabel(int hour) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:00 ${hour < 12 || hour == 24 ? 'AM' : 'PM'}';
  }

  @override
  Widget build(BuildContext context) {
    final windows = schedule.hasMealWindows;
    final showWindowSwitch = cateringPreferred || windows;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BizSectionTitle('Working days'),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BizUi.card,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var day = 0; day < 7; day++)
                _chip(
                  label: _dayLabels[day],
                  selected: schedule.workingDays.contains(day),
                  onTap: () {
                    final days = List<int>.from(schedule.workingDays);
                    if (!days.remove(day)) days.add(day);
                    days.sort();
                    onChanged(schedule.copyWith(workingDays: days));
                  },
                ),
            ],
          ),
        ),
        if (showWindowSwitch) ...[
          const SizedBox(height: 14),
          Container(
            decoration: BizUi.card,
            child: SwitchListTile.adaptive(
              title: Text('Meal windows', style: BizUi.title(15)),
              subtitle: Text(
                'Customers pick a part of the day, like Morning or Evening',
                style: BizUi.sub(),
              ),
              value: windows,
              activeTrackColor: Colors.black,
              onChanged: (on) => onChanged(
                schedule.copyWith(
                  namedSlots:
                      on ? ServiceSchedule.defaultCateringSlots : const [],
                ),
              ),
            ),
          ),
        ],
        if (windows) ...[
          const BizSectionTitle('Time windows'),
          for (var i = 0; i < schedule.namedSlots.length; i++) _windowRow(i),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.black),
              onPressed: () => onChanged(
                schedule.copyWith(
                  namedSlots: [
                    ...schedule.namedSlots,
                    NamedSlot(
                      time: '12:00',
                      end: '16:00',
                      label: 'Window ${schedule.namedSlots.length + 1}',
                      sortOrder: schedule.namedSlots.length,
                    ),
                  ],
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add window'),
            ),
          ),
        ] else ...[
          const BizSectionTitle('Working hours'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BizUi.card,
            child: Row(
              children: [
                Expanded(
                  child: _hourField(
                    label: 'Opens',
                    value: schedule.startHour,
                    min: 0,
                    max: 23,
                    onChanged: (v) => onChanged(
                      schedule.copyWith(
                        startHour: v,
                        endHour: schedule.endHour <= v ? v + 1 : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _hourField(
                    label: 'Closes',
                    value: schedule.endHour,
                    min: schedule.startHour + 1,
                    max: 24,
                    onChanged: (v) => onChanged(schedule.copyWith(endHour: v)),
                  ),
                ),
              ],
            ),
          ),
          const BizSectionTitle('Time between bookings'),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BizUi.card,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final minutes in {..._slotLengths, schedule.slotMinutes}
                    .toList()
                  ..sort())
                  _chip(
                    label: '$minutes min',
                    selected: schedule.slotMinutes == minutes,
                    onTap: () =>
                        onChanged(schedule.copyWith(slotMinutes: minutes)),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? Colors.black : Colors.white,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? Colors.black : BizUi.border),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Text(
            label,
            style: BizUi.title(
              13,
              color: selected ? Colors.white : Colors.black,
            ),
          ),
        ),
      ),
    );
  }

  Widget _hourField({
    required String label,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    final current = value.clamp(min, max);
    return DropdownButtonFormField<int>(
      key: ValueKey('$label-$current-$min'),
      initialValue: current,
      isExpanded: true,
      menuMaxHeight: 320,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      items: [
        for (var hour = min; hour <= max; hour++)
          DropdownMenuItem(value: hour, child: Text(_hourLabel(hour))),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  Widget _windowRow(int i) {
    final slot = schedule.namedSlots[i];

    void update(NamedSlot next) {
      final slots = List<NamedSlot>.from(schedule.namedSlots)..[i] = next;
      onChanged(schedule.copyWith(namedSlots: slots));
    }

    Widget field(
      String id,
      String label,
      String value,
      ValueChanged<String> onText, {
      int flex = 1,
    }) {
      return Expanded(
        flex: flex,
        child: TextFormField(
          key: ValueKey('$id-$i-${schedule.namedSlots.length}'),
          initialValue: value,
          decoration: InputDecoration(
            labelText: label,
            isDense: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onChanged: (v) => onText(v.trim()),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
      decoration: BizUi.card,
      child: Row(
        children: [
          field(
            'label',
            'Name',
            slot.label,
            (v) => update(slot.copyWith(label: v)),
            flex: 2,
          ),
          const SizedBox(width: 8),
          field(
            'start',
            'From',
            slot.time,
            (v) => update(slot.copyWith(time: v)),
          ),
          const SizedBox(width: 8),
          field('end', 'To', slot.end, (v) => update(slot.copyWith(end: v))),
          IconButton(
            tooltip: 'Remove',
            onPressed: () {
              final slots = List<NamedSlot>.from(schedule.namedSlots)
                ..removeAt(i);
              onChanged(schedule.copyWith(namedSlots: slots));
            },
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
