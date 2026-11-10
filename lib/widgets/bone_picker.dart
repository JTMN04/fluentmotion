import 'package:flutter/material.dart';
import 'pressable_label.dart';

class BonePicker extends StatelessWidget {
  const BonePicker({
    super.key,
    required this.parts,
    required this.selected,
    required this.onSelected,
  });

  final List<String> parts;
  final String selected;
  final ValueChanged<String> onSelected;

  static String _pretty(String part) => part
      .replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
      .toUpperCase();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final part in parts) ...[
            PressableLabel(
              text: _pretty(part),
              selected: part == selected,
              onTap: () => onSelected(part),
            ),
            const SizedBox(width: 22),
          ],
        ],
      ),
    );
  }
}
