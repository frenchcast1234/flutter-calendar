import 'package:material_ui/material_ui.dart';

import 'package:calendar/l10n/app_localization.dart';

class ColorPickerMenu extends StatefulWidget {
  final AppLocalizations l10n;
  final Color initialColor;
  final Function(Color?) onSelected;
  const new({
    super.key,
    required this.l10n,
    required this.initialColor,
    required this.onSelected,
  });

  @override
  State<ColorPickerMenu> createState() => _ColorPickerMenuState();
}

class _ColorPickerMenuState extends State<ColorPickerMenu> {
  @override
  Widget build(BuildContext context) {
    return DropdownMenu<Color>(
      hintText: widget.l10n.pick_a_color,
      width: double.infinity,
      initialSelection: widget.initialColor,
      dropdownMenuEntries: List.generate(7, (index) {
        Map<String, Color> colors = {
          widget.l10n.red: Colors.red,
          widget.l10n.green: Colors.green,
          widget.l10n.blue: Colors.blue,
          widget.l10n.orange: Colors.orange,
          widget.l10n.yellow: Colors.yellow,
          widget.l10n.purple: Colors.purple,
          widget.l10n.pink: Colors.pink,
        };
        return DropdownMenuEntry(
          value: Color(colors.values.toList()[index].toARGB32()), 
          label: colors.keys.toList()[index],
          leadingIcon: Icon(Icons.circle, color: colors.values.toList()[index])
        );
      }),
      onSelected: (value) => setState(() => widget.onSelected(value)),
    );
  }
}