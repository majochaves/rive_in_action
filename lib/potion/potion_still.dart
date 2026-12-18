import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rive_in_action/potion/potion_state.dart';

/// The potion standing still: the same drawing as the Rive file, at the
/// artboard's exact size, in the same colour and level, so swapping it for
/// the animation doesn't jump.
class PotionStill extends StatelessWidget {
  const new({
    required this.size,
    super.key,
    this.color = PotionColor.purple,
    this.level = 0.6,
  });

  final double size;
  final PotionColor color;
  final double level;

  /// The liquid and its surface, as the file's colour poses key them.
  static const Map<PotionColor, (String, String)> _paints = {
    PotionColor.purple: ('#9B6BFF', '#C6A8FF'),
    PotionColor.teal: ('#3FD6C6', '#9CEDE4'),
    PotionColor.amber: ('#FFB347', '#FFD79A'),
    PotionColor.rose: ('#FF6B9A', '#FFA8C4'),
  };

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(_svg(), width: size, height: size);
  }

  String _svg() {
    final (liquid, surface) = _paints[color]!;
    // The bottle's inside is a circle of radius 58 centred at (120, 150).
    // The same formulas as the file's converters for the liquid's top and
    // the surface's width.
    final l = level.clamp(0.0, 1.0);
    final top = (208 - 116 * l).toStringAsFixed(2);
    final offset = 58 - 116 * l;
    final halfWidth = math.sqrt(math.max(0, 3364 - offset * offset));
    final rx = halfWidth.toStringAsFixed(2);
    const flask =
        'M 102.00 52.00 L 102.00 88.58 C 71.45 97.54 52.13 127.58 56.65 159.09 '
        'C 61.17 190.60 88.17 214.00 120.00 214.00 C 151.83 214.00 178.83 '
        '190.60 183.35 159.09 C 187.87 127.58 168.55 97.54 138.00 88.58 '
        'L 138.00 52.00 Z';
    return '''
<svg xmlns="http://www.w3.org/2000/svg" width="240" height="240" viewBox="0 0 240 240">
  <defs>
    <filter id="glow" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="18"/></filter>
    <clipPath id="inside"><circle cx="120" cy="150" r="58"/></clipPath>
  </defs>
  <circle cx="120" cy="150" r="75" fill="$liquid" fill-opacity="0.45" filter="url(#glow)"/>
  <path d="$flask" fill="#FFFFFF" fill-opacity="0.08"/>
  <g clip-path="url(#inside)">
    <rect x="0" y="$top" width="240" height="120" fill="$liquid"/>
    <ellipse cx="120" cy="$top" rx="$rx" ry="4" fill="$surface"/>
    <circle cx="106" cy="180" r="4" fill="#FFFFFF" fill-opacity="0.45"/>
    <circle cx="128" cy="192" r="3" fill="#FFFFFF" fill-opacity="0.45"/>
    <circle cx="140" cy="170" r="5" fill="#FFFFFF" fill-opacity="0.45"/>
  </g>
  <path d="$flask" fill="none" stroke="#E8E4FF" stroke-width="4" stroke-linejoin="round"/>
  <path d="M 73.02 132.90 C 77.55 120.44 86.85 110.29 98.87 104.68" fill="none" stroke="#FFFFFF" stroke-opacity="0.5" stroke-width="5" stroke-linecap="round"/>
  <rect x="96" y="51" width="48" height="10" rx="5" fill="#E8E4FF"/>
  <rect x="105" y="30" width="30" height="22" rx="4" fill="#B98A5E"/>
</svg>''';
  }
}
