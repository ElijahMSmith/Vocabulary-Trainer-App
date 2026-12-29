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
    final result = await showDialog<int>(
      context: context,
      builder: (_) => _DayIntervalDialog(
        isEditing: index != null,
        initialValue: index == null ? '' : _intervals[index].toString(),
      ),
    );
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
    final accent = ThemeColors.accentPurple(context);
    return AlertDialog(
      backgroundColor: ThemeColors.background(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        'Practice Schedule',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          color: ThemeColors.onSurface(context),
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
              color: ThemeColors.muted(context, 0.65),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ThemeColors.surface(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ThemeColors.border(context, 0.14)),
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
                    backgroundColor: accent,
                    deleteIconColor: Colors.white,
                    side: BorderSide.none,
                    onPressed: () => _editOrAddDay(index: i),
                    onDeleted: _intervals.length <= 1
                        ? null
                        : () => setState(() => _intervals.removeAt(i)),
                  ),
                ActionChip(
                  label: Text(
                    '+ Day',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  backgroundColor: accent.withValues(alpha: 0.08),
                  side: BorderSide(color: accent.withValues(alpha: 0.45)),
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
              color: ThemeColors.muted(context),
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
            foregroundColor: ThemeColors.onSurface(context),
            backgroundColor: ThemeColors.surface(context),
            side: BorderSide(color: ThemeColors.border(context, 0.2)),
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

class _DayIntervalDialog extends StatefulWidget {
  final bool isEditing;
  final String initialValue;

  const _DayIntervalDialog({
    required this.isEditing,
    required this.initialValue,
  });

  @override
  State<_DayIntervalDialog> createState() => _DayIntervalDialogState();
}

class _DayIntervalDialogState extends State<_DayIntervalDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed != null && parsed >= 0) {
      Navigator.pop(context, parsed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = ThemeColors.accentPurple(context);
    return AlertDialog(
      backgroundColor: ThemeColors.background(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        widget.isEditing ? 'Edit Wait Interval' : 'Add Wait Interval',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: ThemeColors.onSurface(context),
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        style: TextStyle(color: ThemeColors.onSurface(context)),
        decoration: InputDecoration(
          labelText: 'Days',
          hintText: 'e.g., 14',
          filled: true,
          fillColor: ThemeColors.surface(context),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Cancel',
            style: TextStyle(color: ThemeColors.onSurface(context)),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
          ),
          onPressed: _submit,
          child: Text(widget.isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
