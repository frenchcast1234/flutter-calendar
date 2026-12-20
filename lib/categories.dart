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
    categories = getCategories();
    dismissibleKeys = List.generate(categories.length, (int index) => index);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Categories",
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        iconTheme: IconThemeData(
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: "New category",
            onPressed: () async {
              Color color = Colors.blue;
              TextEditingController controller = TextEditingController();
              await showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("New category"),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: controller,
                        decoration: const InputDecoration(label: Text("Category name")),
                      ),
                      SizedBox(height: 16),
                      DropdownMenu<Color>(
                        hintText: "Select a color",
                        width: double.infinity,
                        initialSelection: color,
                        dropdownMenuEntries: [
                          DropdownMenuEntry<Color>(
                            value: Colors.red,
                            label: "Red",
                            trailingIcon: const Icon(Icons.circle, color: Colors.red)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.green,
                            label: "Green",
                            trailingIcon: const Icon(Icons.circle, color: Colors.green)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.blue,
                            label: "Blue",
                            trailingIcon: const Icon(Icons.circle, color: Colors.blue)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.orange,
                            label: "Orange",
                            trailingIcon: const Icon(Icons.circle, color: Colors.orange)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.yellow,
                            label: "Yellow",
                            trailingIcon: const Icon(Icons.circle, color: Colors.yellow)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.purple,
                            label: "Purple",
                            trailingIcon: const Icon(Icons.circle, color: Colors.purple)
                          ),
                          DropdownMenuEntry<Color>(
                            value: Colors.pink,
                            label: "Pink",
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
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        if (controller.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Categories must have a name.")
                            )
                          );
                          return;
                        }
                        save("categories", {
                          "color": color.toARGB32(),
                          "title": controller.text,
                        }, newId());
                      }, 
                      child: const Text("OK")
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
                      title: const Text("Edit"),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: controller,
                            decoration: const InputDecoration(label: Text("Category name")),
                          ),
                          SizedBox(height: 16),
                          DropdownMenu<Color>(
                            hintText: "Select a color",
                            width: double.infinity,
                            initialSelection: color,
                            dropdownMenuEntries: [
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.red).toARGB32()),
                                label: "Red",
                                leadingIcon: const Icon(Icons.circle, color: Colors.red)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.green).toARGB32()),
                                label: "Green",
                                leadingIcon: const Icon(Icons.circle, color: Colors.green)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.blue).toARGB32()),
                                label: "Blue",
                                leadingIcon: const Icon(Icons.circle, color: Colors.blue)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.orange).toARGB32()),
                                label: "Orange",
                                leadingIcon: const Icon(Icons.circle, color: Colors.orange)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.yellow).toARGB32()),
                                label: "Yellow",
                                leadingIcon: const Icon(Icons.circle, color: Colors.yellow)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.purple).toARGB32()),
                                label: "Purple",
                                leadingIcon: const Icon(Icons.circle, color: Colors.purple)
                              ),
                              DropdownMenuEntry<Color>(
                                value: Color((Colors.pink).toARGB32()),
                                label: "Pink",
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
                          child: const Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            if (controller.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Categories must have a name.")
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
                          child: const Text("OK")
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