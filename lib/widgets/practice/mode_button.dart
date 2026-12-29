import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';

class ModeButton extends StatelessWidget {
  final VoidCallback? onPress;
  final IconData iconData;
  final Color bkgIconColor;
  final String name;
  final String tag;

  const ModeButton({
    super.key,
    required this.iconData,
    required this.name,
    required this.tag,
    this.onPress,
    this.bkgIconColor = ThemeColors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      decoration: BoxDecoration(
        color: ThemeColors.surface(context),
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(color: ThemeColors.border(context, 0.12)),
        boxShadow: [
          BoxShadow(
            blurRadius: 4,
            offset: const Offset(0, 2),
            color: Colors.black.withValues(alpha: .12),
          ),
        ],
      ),
      clipBehavior: Clip.hardEdge,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPress,
          child: Row(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 14, 0),
                padding: const EdgeInsets.all(8),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: bkgIconColor,
                  borderRadius: const BorderRadius.all(Radius.circular(12)),
                ),
                child: Icon(
                  iconData,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: ThemeColors.onSurface(context),
                      ),
                    ),
                    Text(
                      tag,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w300,
                        color: ThemeColors.muted(context, 0.65),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Icon(
                  Icons.chevron_right_rounded,
                  color: ThemeColors.muted(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
