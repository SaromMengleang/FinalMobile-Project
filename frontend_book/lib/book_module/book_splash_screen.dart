import 'package:aub_tue_wed/book_module/book_login_logic.dart';
import 'package:aub_tue_wed/book_module/book_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'logged_user_model.dart';
import 'book_app.dart';
import 'book_login_screen.dart';


class BookSplashScreen extends StatefulWidget {
  const BookSplashScreen({super.key});

  @override
  State<BookSplashScreen> createState() => _BookSplashScreenState();
}

class _BookSplashScreenState extends State<BookSplashScreen> {
  late Future<int> _futureData;

  @override
  void initState() {
    super.initState();
    _futureData = _testLoggedUser();
  }

  Future<int> _testLoggedUser() async {
    LoggedUserModel loggedUser =
        await context.read<BookLoginLogic>().readLoggedUser();
    return BookService.testToken(loggedUser.token);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(brightness: Brightness.dark),
      home: FutureBuilder<int>(
        future: _futureData,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _buildError(snapshot.error);
          }

          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.data == 200) {
              return BookApp();
            } else {
              return BookLoginScreen();
            }
          } else {
            return _loadingScreen();
          }
        },
      ),
    );
  }

  Widget _loadingScreen() {
    return Container(
      alignment: Alignment.center,
      color: Colors.blueGrey,
      child: Icon(Icons.settings, color: Colors.white, size: 100),
    );
  }

  Widget _buildError(Object? error) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error),
            Text(error.toString()),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _futureData = _testLoggedUser();
                });
              },
              icon: Icon(Icons.refresh),
              label: Text("RETRY"),
            ),
            error.toString().contains("401")
                ? ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      CupertinoPageRoute(
                        builder: (context) => BookLoginScreen(),
                      ),
                    );
                  },
                  icon: Icon(Icons.refresh),
                  label: Text("Login"),
                )
                : SizedBox(),
          ],
        ),
      ),
    );
  }
}
