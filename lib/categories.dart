import 'package:calendar/l10n/app_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'storage.dart';

class CategoriesPage extends StatefulWidget {
  const new({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  late Map categories;
  late List dismissibleKeys;
  
  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    categories = getCategories();
    dismissibleKeys = List.generate(categories.length, (int index) => index);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.categories_title,
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: l10n.categories_title,
            onPressed: () async {
              Color color = Colors.blue;
              TextEditingController controller = TextEditingController();
              await showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(l10n.categories_new),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: controller,
                        decoration: InputDecoration(label: Text(l10n.categories_name)),
                      ),
                      SizedBox(height: 16),
                      DropdownMenu<Color>(
                        hintText: l10n.pick_a_color,
                        width: double.infinity,
                        initialSelection: color,
                        dropdownMenuEntries: [
                          DropdownMenuEntry<Color>(
                            value: Colors.red,
                            label: l10n.red,
                            trailingIcon: const Icon(Icons.circle, color: Colors.red)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.green,
                            label: l10n.green,
                            trailingIcon: const Icon(Icons.circle, color: Colors.green)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.blue,
                            label: l10n.blue,
                            trailingIcon: const Icon(Icons.circle, color: Colors.blue)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.orange,
                            label: l10n.orange,
                            trailingIcon: const Icon(Icons.circle, color: Colors.orange)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.yellow,
                            label: l10n.yellow,
                            trailingIcon: const Icon(Icons.circle, color: Colors.yellow)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.purple,
                            label: l10n.purple,
                            trailingIcon: const Icon(Icons.circle, color: Colors.purple)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.pink,
                            label: l10n.pink,
                            trailingIcon: const Icon(Icons.circle, color: Colors.pink)
                          ),
                        ],
                        onSelected: (value) => color = value ?? Colors.blue,
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(l10n.navigation_cancel),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        if (controller.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.category_snackbar1)
                            )
                          );
                          return;
                        }
                        save("categories", {
                          "color": color.toARGB32(),
                          "title": controller.text,
                        }, newId());
                      }, 
                      child: Text(l10n.navigation_ok)
                    ),
                  ],
                )
              );
              setState(() {});
            },
          ),
          SizedBox(width: 8),
        ],
      ),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          return Dismissible(
            key: ValueKey(dismissibleKeys[index]),
            background: Container(color: Theme.of(context).colorScheme.errorContainer),
            onDismissed: (DismissDirection direction) => setState(() {
              String id = categories.keys.toList()[index];
              Map events = getValue("events");
              for (var key in events.keys.toList()) {
                if (events[key]["category"] == id) {
                  save("events", {
                    "title": events[key]["title"],
                    "description": events[key]["description"],
                    "start": events[key]["start"],
                    "end": events[key]["end"],
                    "color": events[key]["color"],
                    "category": null,
                  }, int.parse(key));
                }
              }
              remove("categories", int.parse(id));
            }),
            child: ListTile(
              title: Text(categories.values.toList()[index]["title"]),
              leading: Icon(Icons.circle, color: Color(categories.values.toList()[index]["color"])),
              trailing: IconButton(
                onPressed: () async {
                  Color color = Color(categories.values.toList()[index]["color"]);
                  TextEditingController controller = TextEditingController(text: categories.values.toList()[index]["title"]);
                  await showDialog(
                    context: context, 
                    builder: (builder) => AlertDialog(
                      title: Text(l10n.category_edit),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: controller,
                            decoration: InputDecoration(label: Text(l10n.categories_name)),
                          ),
                          SizedBox(height: 16),
                          DropdownMenu<Color>(
                            hintText: l10n.pick_a_color,
                            width: double.infinity,
                            initialSelection: color,
                            dropdownMenuEntries: [
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.red).toARGB32()),
                                label: l10n.red,
                                leadingIcon: const Icon(Icons.circle, color: Colors.red)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.green).toARGB32()),
                                label: l10n.green,
                                leadingIcon: const Icon(Icons.circle, color: Colors.green)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.blue).toARGB32()),
                                label: l10n.blue,
                                leadingIcon: const Icon(Icons.circle, color: Colors.blue)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.orange).toARGB32()),
                                label: l10n.orange,
                                leadingIcon: const Icon(Icons.circle, color: Colors.orange)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.yellow).toARGB32()),
                                label: l10n.yellow,
                                leadingIcon: const Icon(Icons.circle, color: Colors.yellow)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.purple).toARGB32()),
                                label: l10n.purple,
                                leadingIcon: const Icon(Icons.circle, color: Colors.purple)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.pink).toARGB32()),
                                label: l10n.pink,
                                leadingIcon: const Icon(Icons.circle, color: Colors.pink)
                              ),
                            ],
                            onSelected: (value) => color = Color((value ?? Colors.blue).toARGB32()),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(l10n.navigation_cancel),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            if (controller.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(l10n.category_snackbar1)
                                )
                              );
                              return;
                            }
                            save("categories", {
                              "color": color.toARGB32(),
                              "title": controller.text,
                            }, int.parse(categories.keys.toList()[index]));
                            setState(() {});
                          }, 
                          child: Text(l10n.navigation_ok)
                        ),
                      ],
                    ),
                  );
                }, 
                icon: const Icon(Icons.edit),
              ),
            ),
          );
        }
      ),
    );
  }
}