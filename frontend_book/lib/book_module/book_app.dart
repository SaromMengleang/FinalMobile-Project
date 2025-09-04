
import 'package:aub_tue_wed/book_module/book_login_logic.dart';
import 'package:aub_tue_wed/book_module/book_screen.dart';
import 'package:aub_tue_wed/book_module/logged_user_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';




class BookApp extends StatelessWidget {
  const BookApp({super.key});

  @override
  Widget build(BuildContext context) {

    LoggedUserModel user = context.watch<BookLoginLogic>().loggedUser;
    debugPrint(user.toJson().toString());

    return MaterialApp(
      home: BookScreen(user),
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
      ),
    );
  }
}