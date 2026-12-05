import 'package:material_ui/material_ui.dart';

/// Phones are narrower than this.
const compactWidth = 600.0;

/// Wide enough for a side rail instead of a bottom bar.
const expandedWidth = 840.0;

/// A side rail suits wide windows, and short ones such as a phone on its side.
bool useSideRail(Size size) =>
    size.width >= expandedWidth ||
    (size.width >= compactWidth && size.height < 500);

/// Fills a phone; on wider screens keeps content centred at a readable width.
class ResponsiveBody extends StatelessWidget {
  const ResponsiveBody({super.key, required this.child, this.maxWidth = 640});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    bottom: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}
