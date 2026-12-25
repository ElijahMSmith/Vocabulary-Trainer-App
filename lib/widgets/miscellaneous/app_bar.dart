import 'package:material_ui/material_ui.dart';
import 'package:vocab_trainer_app/misc/colors.dart';

class ThemedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final IconButton? actionButton;
  final AppBar appBar = AppBar();

  ThemedAppBar(this.title, {super.key, this.actionButton});

  @override
  Widget build(BuildContext context) {
    final fg = ThemeColors.onSurface(context);
    return AppBar(
      shape: Border(
        bottom: BorderSide(color: ThemeColors.border(context, .2)),
      ),
      elevation: 0,
      leading: ModalRoute.of(context)?.canPop == true
          ? IconButton(
              icon: Icon(
                Icons.arrow_back,
                size: 30,
                color: fg,
              ),
              onPressed: () => Navigator.of(context).pop(),
            )
          : null,
      backgroundColor: ThemeColors.surface(context),
      centerTitle: true,
      title: Text(
        title,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
      actions: actionButton != null ? [actionButton!] : [],
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(appBar.preferredSize.height);
}
