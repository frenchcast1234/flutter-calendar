import 'package:material_ui/material_ui.dart';

import 'package:calendar/l10n/app_localization.dart';
import 'package:calendar/util/storage.dart';

class EditCategoryDialog extends StatefulWidget {
  final AppLocalizations l10n;
  final Color color;
  final String title;
  final int id;
  const new({
    super.key,
    required this.l10n,
    required this.color,
    required this.title,
    required this.id,
  });

  @override
  State<EditCategoryDialog> createState() => _EditCategoryDialogState();
}

class _EditCategoryDialogState extends State<EditCategoryDialog> {
  late Color color = widget.color;
  late TextEditingController controller = TextEditingController(text: widget.title);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title.isEmpty ? widget.l10n.categories_new : widget.l10n.category_edit),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            decoration: InputDecoration(label: Text(widget.l10n.categories_name)),
          ),
          SizedBox(height: 16),
          DropdownMenu<Color>(
            hintText: widget.l10n.pick_a_color,
            width: double.infinity,
            initialSelection: color,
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
            onSelected: (value) => color = Color((value ?? Colors.blue).toARGB32()),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.l10n.navigation_cancel),
        ),
        TextButton(
          onPressed: () => setState(() {
            Navigator.pop(context);
            if (controller.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(widget.l10n.category_snackbar1)
                )
              );
              return;
            }
            save("categories", {
              "color": color.toARGB32(),
              "title": controller.text,
            }, widget.id);
          }), 
          child: Text(widget.l10n.navigation_ok)
        ),
      ],
    );
  }
}