import 'package:flutter/material.dart';
import '../models/book.dart';
import '../repository/book_repository.dart';

class AddBookScreen extends StatefulWidget {
  @override
  _AddBookScreenState createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final repo = BookRepository();

  final titleCtrl = TextEditingController();
  final authorCtrl = TextEditingController();
  final pagesCtrl = TextEditingController();
  final genreCtrl = TextEditingController();

  void save() async {
    final book = Book(
      title: titleCtrl.text,
      author: authorCtrl.text,
      pages: int.parse(pagesCtrl.text),
      genre: genreCtrl.text,
      isRead: false,
      addedDate: DateTime.now(),
    );

    await repo.insert(book);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Додати книгу")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: titleCtrl, decoration: InputDecoration(labelText: "Назва")),
            TextField(controller: authorCtrl, decoration: InputDecoration(labelText: "Автор")),
            TextField(controller: pagesCtrl, decoration: InputDecoration(labelText: "Сторінки"), keyboardType: TextInputType.number),
            TextField(controller: genreCtrl, decoration: InputDecoration(labelText: "Жанр")),
            SizedBox(height: 20),
            ElevatedButton(onPressed: save, child: Text("Зберегти"))
          ],
        ),
      ),
    );
  }
}