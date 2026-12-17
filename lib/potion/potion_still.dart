import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The potion's first frame as a still image: the same drawing, at the
/// artboard's exact size, so swapping it for the animation doesn't jump.
class PotionStill extends StatelessWidget {
  const new({required this.size, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/images/potion_still.svg',
      width: size,
      height: size,
    );
  }
}
