part of 'widgets.dart';

class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.title,
    required this.icon,
    this.onTap,
  });

  final String title;
  final Icon icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      mouseCursor: SystemMouseCursors.click,
      splashColor: icon.color?.withAlpha(160),
      borderRadius: BorderRadius.circular(8.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white70,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[icon, Text(title)],
        ),
      ),
    );
  }
}
