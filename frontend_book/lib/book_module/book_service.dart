import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'book_model.dart';
import 'image_book_model.dart'; // Import the new model
import 'logged_user_model.dart';

const base = "http://10.0.2.2:8000/api";

class BookService {
  static Future<int> testToken(String token) async {
    final String url = "$base/books?page=1";
    try {
      http.Response response = await http.get(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );
      return response.statusCode;
    } catch (e) {
      throw Exception("Network error: ${e.toString()}");
    }
  }

  static Future<BookModel> read(String token, {int page = 1}) async {
    final String url = "$base/books?page=$page";
    try {
      http.Response response = await http.get(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $token",
          "Accept": "application/json",
        },
      );
      if (response.statusCode == 200) {
        return compute(bookModelFromJson, response.body);
      } else {
        throw Exception("Error status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network error: ${e.toString()}");
    }
  }

  static Future<bool> insert(ImageBookModel item, String token) async {
    final String url = "$base/books";
    try {
      var request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll({
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      });

      // Add all other book data as fields
      request.fields['title'] = item.title;
      request.fields['author'] = item.author;
      request.fields['category'] = item.category;
      request.fields['published_year'] = item.publishedYear.toString();
      request.fields['pages'] = item.pages.toString();
      request.fields['language'] = item.language;
      request.fields['description'] = item.description;
      request.fields['stock'] = item.stock.toString();
      request.fields['price'] = item.price;
      request.fields['created_at'] = item.createdAt;
      request.fields['updated_at'] = item.updatedAt;

      // Add the image file to the request
      if (item.imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('image', item.imageFile!.path));
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        debugPrint(responseBody);
        throw Exception("Error status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network error: ${e.toString()}");
    }
  }

  static Future<bool> update(ImageBookModel item, String token) async {
    final String url = "$base/books/${item.id}";
    try {
      var request = http.MultipartRequest('POST', Uri.parse(url));
      
      // Add a method override for Laravel to handle PUT requests with multipart data
      request.fields['_method'] = 'PUT'; 

      request.headers.addAll({
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      });

      // Add all other book data as fields
      request.fields['title'] = item.title;
      request.fields['author'] = item.author;
      request.fields['category'] = item.category;
      request.fields['published_year'] = item.publishedYear.toString();
      request.fields['pages'] = item.pages.toString();
      request.fields['language'] = item.language;
      request.fields['description'] = item.description;
      request.fields['stock'] = item.stock.toString();
      request.fields['price'] = item.price;
      request.fields['created_at'] = item.createdAt;
      request.fields['updated_at'] = item.updatedAt;

      // Add the image file if it's new
      if (item.imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('image', item.imageFile!.path));
      }

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        debugPrint(responseBody);
        throw Exception("Error status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network error: ${e.toString()}");
    }
  }

  static Future<bool> delete(int id, String token) async {
    final String url = "$base/books/$id";
    try {
      http.Response response = await http.delete(
        Uri.parse(url),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        throw Exception("Error status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network error: ${e.toString()}");
    }
  }

  static Future<LoggedUserModel> login(String email, String password) async {
    final String url = "$base/login";
    try {
      http.Response response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"email": email, "password": password}),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint(response.body);
        return loggedUserModelFromJson(response.body);
      } else {
        throw Exception("Error status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network error: ${e.toString()}");
    }
  }

  static Future<String> logout(String token) async {
    final String url = "$base/logout";
    try {
      http.Response response = await http.post(
        Uri.parse(url),
        headers: {"Authorization": "Bearer $token"},
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint(response.body);
        return response.body;
      } else {
        throw Exception("Error status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network error: ${e.toString()}");
    }
  }

  static Future<bool> register(String name, String email, String password, String confirmPassword) async {
    final String url = "$base/register";
    try {
      http.Response response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
        body: jsonEncode({
          "name": name,
          "email": email,
          "password": password,
          "password_confirmation": confirmPassword,
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        debugPrint(response.body);
        throw Exception("Error status code: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network error: ${e.toString()}");
    }
  }
}