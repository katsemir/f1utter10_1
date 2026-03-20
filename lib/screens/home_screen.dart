import 'package:flutter/material.dart';
import '../models/book.dart';
import '../repository/book_repository.dart';
import 'add_book_screen.dart';

enum FilterStatus { all, read, unread }
enum SortOrder { newest, oldest }

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final repo = BookRepository();

  List<Book> books = [];
  String search = "";

  FilterStatus filter = FilterStatus.all;
  SortOrder sort = SortOrder.newest;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future load() async {
    List<Book> list;

    if (search.isEmpty) {
      list = await repo.getAll();
    } else {
      list = await repo.searchByAuthor(search);
    }

    if (filter == FilterStatus.read) {
      list = list.where((b) => b.isRead).toList();
    } else if (filter == FilterStatus.unread) {
      list = list.where((b) => !b.isRead).toList();
    }

    list.sort((a, b) {
      if (sort == SortOrder.newest) {
        return b.addedDate.compareTo(a.addedDate);
      } else {
        return a.addedDate.compareTo(b.addedDate);
      }
    });

    setState(() {
      books = list;
    });
  }

  void toggle(Book b) async {
    await repo.updateReadStatus(b.id!, !b.isRead);
    load();
  }

  void delete(int id) async {
    await repo.delete(id);
    load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Бібліотека"),
        actions: [
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddBookScreen()),
              );
              load();
            },
          ),
        ],
      ),
      body: Column(
        children: [

          Padding(
            padding: EdgeInsets.all(8),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Пошук за автором",
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                search = val;
                load();
              },
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              DropdownButton<FilterStatus>(
                value: filter,
                items: [
                  DropdownMenuItem(
                      value: FilterStatus.all, child: Text("Всі")),
                  DropdownMenuItem(
                      value: FilterStatus.read,
                      child: Text("Прочитані")),
                  DropdownMenuItem(
                      value: FilterStatus.unread,
                      child: Text("Непрочитані")),
                ],
                onChanged: (val) {
                  filter = val!;
                  load();
                },
              ),

              DropdownButton<SortOrder>(
                value: sort,
                items: [
                  DropdownMenuItem(
                      value: SortOrder.newest, child: Text("Нові")),
                  DropdownMenuItem(
                      value: SortOrder.oldest, child: Text("Старі")),
                ],
                onChanged: (val) {
                  sort = val!;
                  load();
                },
              ),
            ],
          ),

          Expanded(
            child: ListView.builder(
              itemCount: books.length,
              itemBuilder: (_, i) {
                final b = books[i];
                return ListTile(
                  title: Text(b.title),
                  subtitle: Text("${b.author} • ${b.genre}"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          b.isRead
                              ? Icons.check_box
                              : Icons.check_box_outline_blank,
                        ),
                        onPressed: () => toggle(b),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete),
                        onPressed: () => delete(b.id!),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          FutureBuilder(
            future: repo.getStats(),
            builder: (_, snapshot) {
              if (!snapshot.hasData) return SizedBox();
              final data = snapshot.data as Map<String, int>;

              return Padding(
                padding: EdgeInsets.all(8),
                child: Text(
                  "Всього: ${data['total']} | Прочитано: ${data['read']}",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}