import 'package:flutter/material.dart';
import 'package:tapni_app/models/service_schedule.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';
import 'package:tapni_app/widgets/barqody_chrome.dart';

/// Owner editor for clinic clock slots or catering meal windows.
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

  @override
  Widget build(BuildContext context) {
    final mealMode = schedule.hasMealWindows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Booking schedule',
          style: WaUi.toolsTitleOf(
            size: 15,
            weight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          mealMode
              ? 'Customers pick Morning / Evening (or your custom windows).'
              : 'Clinic-style clock slots. Switch on meal windows for catering.',
          style: WaUi.body.copyWith(
            fontSize: 12,
            color: BarqodyChrome.secondaryText,
          ),
        ),
        const SizedBox(height: 12),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Meal windows (catering)',
            style: WaUi.body.copyWith(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            mealMode ? 'Morning / Evening day-parts' : 'Off — clock slots',
            style: WaUi.body.copyWith(
              fontSize: 12,
              color: BarqodyChrome.secondaryText,
            ),
          ),
          value: mealMode,
          activeColor: Colors.black,
          onChanged: (on) {
            onChanged(
              schedule.copyWith(
                namedSlots: on
                    ? (schedule.namedSlots.isNotEmpty
                        ? schedule.namedSlots
                        : ServiceSchedule.defaultCateringSlots)
                    : const [],
              ),
            );
          },
        ),
        if (!mealMode) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _ScheduleField(
                  label: 'Start hour',
                  value: schedule.startHour,
                  onChanged: (v) => onChanged(schedule.copyWith(startHour: v)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScheduleField(
                  label: 'End hour',
                  value: schedule.endHour,
                  onChanged: (v) => onChanged(schedule.copyWith(endHour: v)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScheduleField(
                  label: 'Slot min',
                  value: schedule.slotMinutes,
                  onChanged: (v) =>
                      onChanged(schedule.copyWith(slotMinutes: v)),
                ),
              ),
            ],
          ),
        ] else ...[
          const SizedBox(height: 8),
          ...List.generate(schedule.namedSlots.length, (i) {
            final slot = schedule.namedSlots[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      key: ValueKey('slot-label-$i-${slot.label}'),
                      initialValue: slot.label,
                      decoration: const InputDecoration(
                        labelText: 'Label',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) {
                        final next = List<NamedSlot>.from(schedule.namedSlots);
                        next[i] = slot.copyWith(label: v.trim());
                        onChanged(schedule.copyWith(namedSlots: next));
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      key: ValueKey('slot-start-$i-${slot.time}'),
                      initialValue: slot.time,
                      decoration: const InputDecoration(
                        labelText: 'Start',
                        hintText: '09:00',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) {
                        final next = List<NamedSlot>.from(schedule.namedSlots);
                        next[i] = slot.copyWith(time: v.trim());
                        onChanged(schedule.copyWith(namedSlots: next));
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      key: ValueKey('slot-end-$i-${slot.end}'),
                      initialValue: slot.end,
                      decoration: const InputDecoration(
                        labelText: 'End',
                        hintText: '13:00',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (v) {
                        final next = List<NamedSlot>.from(schedule.namedSlots);
                        next[i] = slot.copyWith(end: v.trim());
                        onChanged(schedule.copyWith(namedSlots: next));
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove',
                    onPressed: () {
                      final next = List<NamedSlot>.from(schedule.namedSlots)
                        ..removeAt(i);
                      onChanged(schedule.copyWith(namedSlots: next));
                    },
                    icon: const Icon(Icons.remove_circle_outline, size: 20),
                  ),
                ],
              ),
            );
          }),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () {
                final next = List<NamedSlot>.from(schedule.namedSlots)
                  ..add(
                    NamedSlot(
                      time: '12:00',
                      end: '16:00',
                      label: 'Window ${schedule.namedSlots.length + 1}',
                      sortOrder: schedule.namedSlots.length,
                    ),
                  );
                onChanged(schedule.copyWith(namedSlots: next));
              },
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add window'),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Text(
          'Open days',
          style: WaUi.body.copyWith(
            fontSize: 12,
            color: BarqodyChrome.secondaryText,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(7, (day) {
            const labels = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
            final selected = schedule.workingDays.contains(day);
            return FilterChip(
              label: Text(labels[day]),
              selected: selected,
              onSelected: (on) {
                final days = List<int>.from(schedule.workingDays);
                if (on) {
                  if (!days.contains(day)) days.add(day);
                } else {
                  days.remove(day);
                }
                days.sort();
                onChanged(schedule.copyWith(workingDays: days));
              },
              selectedColor: Colors.black,
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : Colors.black87,
              ),
              backgroundColor: Colors.white,
              side: BorderSide(
                color: selected ? Colors.black : const Color(0xFFE0E0E0),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _ScheduleField extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  const _ScheduleField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: WaUi.body.copyWith(
            fontSize: 12,
            color: BarqodyChrome.secondaryText,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            InkWell(
              onTap: () => onChanged(value > 1 ? value - 1 : 1),
              child: const Icon(Icons.remove_circle_outline, size: 20),
            ),
            Expanded(
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: WaUi.body.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            InkWell(
              onTap: () => onChanged(value + 1),
              child: const Icon(Icons.add_circle_outline, size: 20),
            ),
          ],
        ),
      ],
    );
  }
}
