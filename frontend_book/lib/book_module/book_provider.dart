import 'package:aub_tue_wed/book_module/book_login_logic.dart';
import 'package:aub_tue_wed/book_module/book_splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';




Widget BookProvider() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (context) => BookLoginLogic())
      ],
    child: BookSplashScreen(),
  );
}
