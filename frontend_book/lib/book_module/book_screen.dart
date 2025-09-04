import 'package:aub_tue_wed/book_module/book_login_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // Add this import for debugPrint

import 'logged_user_model.dart';
import 'message_util.dart';
import 'book_form.dart';
import 'book_model.dart';
import 'book_service.dart';

class BookScreen extends StatefulWidget {
  final LoggedUserModel loggedUser;
  BookScreen(this.loggedUser);

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  late Future<BookModel> _futureBook;

  @override
  void initState() {
    super.initState();
    _futureBook = BookService.read(widget.loggedUser.token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Book Screen"),
        actions: [
          IconButton(
            onPressed: () async {
              bool? edited = await Navigator.of(context).push<bool>(
                CupertinoPageRoute(
                  builder: (context) => BookForm(),
                ),
              );
              if (edited == true) {
                setState(() {
                  _futureBook = BookService.read(widget.loggedUser.token);
                });
              }
            },
            icon: Icon(Icons.add),
          ),
          IconButton(
            onPressed: () async {
              try {
                await BookService.logout(widget.loggedUser.token);

                Navigator.of(context).pushAndRemoveUntil(
                  CupertinoPageRoute(
                    builder: (context) => BookLoginScreen(),
                  ),
                  (Route<dynamic> route) => false,
                );
              } catch (e) {
                debugPrint(e.toString());
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to logout: ${e.toString()}')),
                );
              }
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return Center(
      child: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _futureBook = BookService.read(widget.loggedUser.token);
          });
        },
        child: FutureBuilder<BookModel>(
          future: _futureBook,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasError) {
                return _buildError(snapshot.error);
              }
              if (snapshot.hasData) {
                return _buildDataModel(snapshot.data);
              }
            }
            return Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  Widget _buildDataModel(BookModel? model) {
    if (model == null || model.data.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("No books found."),
            _buildRetryButton(),
          ],
        ),
      );
    }
    return _buildListView(model.data);
  }

  Widget _buildError(Object? error) {
    debugPrint("Error in FutureBuilder: $error");
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error, size: 40, color: Colors.red),
          SizedBox(height: 10),
          Text(error.toString(), textAlign: TextAlign.center),
          SizedBox(height: 10),
          _buildRetryButton(),
        ],
      ),
    );
  }

  Widget _buildRetryButton() {
    return ElevatedButton.icon(
      onPressed: () {
        setState(() {
          _futureBook = BookService.read(widget.loggedUser.token);
        });
      },
      icon: Icon(Icons.refresh),
      label: Text("RETRY"),
    );
  }

  void _deleteItem(Datum item) async {
    bool? deleted = await showDeleteDialog(context);
    if (deleted == true) {
      try {
        await BookService.delete(item.id, widget.loggedUser.token);
        setState(() {
          _futureBook = BookService.read(widget.loggedUser.token);
        });
      } catch (e) {
        debugPrint(e.toString());
      }
    }
  }

Widget _buildListView(List<Datum> items) {
  return ListView.builder(
    physics: BouncingScrollPhysics(),
    itemCount: items.length,
    itemBuilder: (context, index) {
      final item = items[index];

      return Card(
        margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 200,
              child: item.imageUrl != null
                  ? Image.network(
                      item.imageUrl!,
                      fit: BoxFit.contain, 
                    )
                  : Image.asset(
                      'assets/images/default.jpg',
                      fit: BoxFit.contain, 
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      item.title ?? 'No Title',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text('Author: ${item.author ?? 'N/A'}'),
                  Text('Category: ${item.category ?? 'N/A'}'),
                  Text('Published Year: ${item.publishedYear ?? 'N/A'}'),
                  Text('Price: \$${item.price ?? 'N/A'}'),
                  Text('Stock: ${item.stock ?? 'N/A'}'),
                  Text('Language: ${item.language ?? 'N/A'}'),
                ],
              ),
            ),
            Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: () async {
                    bool? edited = await Navigator.of(context).push<bool>(
                      CupertinoPageRoute(
                        builder: (context) => BookForm(
                          item: item,
                          editMode: true,
                        ),
                      ),
                    );
                    if (edited == true) {
                      setState(() {
                        _futureBook =
                            BookService.read(widget.loggedUser.token);
                      });
                    }
                  },
                  icon: Icon(Icons.edit, color: Colors.blue),
                ),
                IconButton(
                  onPressed: () => _deleteItem(item),
                  icon: Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}
}