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
    final blue = ThemeColors.accentBlue(context);
    final border = ThemeColors.border(context, 0.14);
    final isDark = ThemeColors.isDark(context);

    return AlertDialog(
      backgroundColor: ThemeColors.elevated(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: border),
      ),
      title: Text(
        'Practice Schedule',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: ThemeColors.onSurface(context),
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Wait intervals (days) after each correct review:',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: ThemeColors.muted(context),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: ThemeColors.inputFill(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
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
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    backgroundColor: accent,
                    deleteIconColor: Colors.white,
                    side: BorderSide.none,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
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
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  backgroundColor:
                      accent.withValues(alpha: isDark ? 0.16 : 0.10),
                  side: BorderSide(color: accent.withValues(alpha: 0.45)),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onPressed: () => _editOrAddDay(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Tap a chip to edit or remove. Changes apply to upcoming reviews.',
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
            side: BorderSide(color: border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          child: const Text('Reset Default'),
        ),
        ElevatedButton(
          onPressed: _intervals.isEmpty
              ? null
              : () => Navigator.pop(context, _intervals),
          style: ElevatedButton.styleFrom(
            backgroundColor: blue,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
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
    final border = ThemeColors.border(context, 0.14);
    return AlertDialog(
      backgroundColor: ThemeColors.elevated(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: border),
      ),
      title: Text(
        widget.isEditing ? 'Edit Wait Interval' : 'Add Wait Interval',
        style: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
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
          fillColor: ThemeColors.inputFill(context),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: accent, width: 1.4),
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
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          onPressed: _submit,
          child: Text(widget.isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
