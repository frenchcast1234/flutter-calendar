import 'package:calendar/l10n/app_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:calendar/storage.dart';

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
        centerTitle: true,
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
                        dropdownMenuEntries: List.generate(7, (index) {
                          Map<String, Color> colors = {
                            l10n.red: Colors.red,
                            l10n.green: Colors.green,
                            l10n.blue: Colors.blue,
                            l10n.orange: Colors.orange,
                            l10n.yellow: Colors.yellow,
                            l10n.purple: Colors.purple,
                            l10n.pink: Colors.pink,
                          };
                          return DropdownMenuEntry<Color>(
                            value: colors.values.toList()[index],
                            label: colors.keys.toList()[index],
                            leadingIcon: Icon(Icons.circle, color: colors.values.toList()[index])
                          );
                        }),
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
                            dropdownMenuEntries: List.generate(7, (index) {
                              Map<String, Color> colors = {
                                l10n.red: Colors.red,
                                l10n.green: Colors.green,
                                l10n.blue: Colors.blue,
                                l10n.orange: Colors.orange,
                                l10n.yellow: Colors.yellow,
                                l10n.purple: Colors.purple,
                                l10n.pink: Colors.pink,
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