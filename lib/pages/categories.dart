import 'package:material_ui/material_ui.dart';

import 'package:calendar/l10n/app_localization.dart';
import 'package:calendar/util/storage.dart';
import 'package:calendar/widget/dialogs/edit_category.dart';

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
              await showDialog<void>(
                context: context,
                builder: (context) => EditCategoryDialog(
                  l10n: l10n, 
                  color: Color(Colors.blue.toARGB32()), 
                  title: "", 
                  id: newId()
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
                  await showDialog(
                    context: context, 
                    builder: (builder) => EditCategoryDialog(
                      l10n: l10n, 
                      color: Color(categories.values.toList()[index]["color"]), 
                      title: categories.values.toList()[index]["title"], 
                      id: int.parse(categories.keys.toList()[index]),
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