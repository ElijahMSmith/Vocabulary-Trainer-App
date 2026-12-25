import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';
import 'package:vocab_trainer_app/misc/shared_preferences_helper.dart';

Future<List<int>?> showScheduleEditorDialog(
  BuildContext context, {
  required List<int> initialSchedule,
}) {
  return showDialog<List<int>>(
    context: context,
    builder: (dialogContext) => _ScheduleEditorDialog(
      initialSchedule: initialSchedule,
    ),
  );
}

class _ScheduleEditorDialog extends StatefulWidget {
  final List<int> initialSchedule;

  const _ScheduleEditorDialog({required this.initialSchedule});

  @override
  State<_ScheduleEditorDialog> createState() => _ScheduleEditorDialogState();
}

class _ScheduleEditorDialogState extends State<_ScheduleEditorDialog> {
  late List<int> _intervals;

  @override
  void initState() {
    super.initState();
    _intervals = List<int>.from(widget.initialSchedule);
  }

  Future<void> _editOrAddDay({int? index}) async {
    final controller = TextEditingController(
      text: index == null ? '' : _intervals[index].toString(),
    );
    final result = await showDialog<int>(
      context: context,
      builder: (innerContext) {
        return AlertDialog(
          backgroundColor: ThemeColors.accent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            index == null ? 'Add Wait Interval' : 'Edit Wait Interval',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Days',
              hintText: 'e.g., 14',
              filled: true,
              fillColor: ThemeColors.primary,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onSubmitted: (val) {
              final parsed = int.tryParse(val.trim());
              if (parsed != null && parsed >= 0) {
                Navigator.pop(innerContext, parsed);
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(innerContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: ThemeColors.black),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ThemeColors.secondary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              onPressed: () {
                final parsed = int.tryParse(controller.text.trim());
                if (parsed != null && parsed >= 0) {
                  Navigator.pop(innerContext, parsed);
                }
              },
              child: Text(index == null ? 'Add' : 'Save'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (result == null || !mounted) return;
    setState(() {
      if (index == null) {
        _intervals.add(result);
      } else {
        _intervals[index] = result;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ThemeColors.accent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Text(
        'Practice Schedule',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          color: ThemeColors.black,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Wait intervals (in days) after each correct review:',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: ThemeColors.black.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ThemeColors.primary,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: ThemeColors.black.withValues(alpha: 0.14),
              ),
            ),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                for (int i = 0; i < _intervals.length; i++)
                  InputChip(
                    label: Text(
                      '${_intervals[i]}d',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    backgroundColor: ThemeColors.secondary,
                    deleteIconColor: Colors.white,
                    side: BorderSide.none,
                    onPressed: () => _editOrAddDay(index: i),
                    onDeleted: _intervals.length <= 1
                        ? null
                        : () => setState(() => _intervals.removeAt(i)),
                  ),
                ActionChip(
                  label: const Text(
                    '+ Day',
                    style: TextStyle(
                      color: ThemeColors.secondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  backgroundColor:
                      ThemeColors.secondary.withValues(alpha: 0.06),
                  side: BorderSide(
                    color: ThemeColors.secondary.withValues(alpha: 0.45),
                  ),
                  onPressed: () => _editOrAddDay(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tap a chip to edit or remove. Changes apply to upcoming reviews immediately.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              color: ThemeColors.black.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actions: [
        OutlinedButton(
          onPressed: () {
            setState(() => _intervals = List<int>.from(DEFAULT_SCHEDULE));
          },
          style: OutlinedButton.styleFrom(
            foregroundColor: ThemeColors.black,
            backgroundColor: ThemeColors.primary,
            side: BorderSide(color: ThemeColors.black.withValues(alpha: 0.2)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
          ),
          child: const Text('Reset Default'),
        ),
        ElevatedButton(
          onPressed: _intervals.isEmpty
              ? null
              : () => Navigator.pop(context, _intervals),
          style: ElevatedButton.styleFrom(
            backgroundColor: ThemeColors.blue,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
