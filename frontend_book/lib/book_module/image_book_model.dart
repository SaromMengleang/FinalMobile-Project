import 'dart:io';

class ImageBookModel {
  int? id;
  late String title;
  late String author;
  late String category;
  late int publishedYear;
  late int pages;
  late String language;
  File? imageFile;
  late String description;
  late int stock;
  late String price;
  late String createdAt;
  late String updatedAt;

  ImageBookModel({
    this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.publishedYear,
    required this.pages,
    required this.language,
    this.imageFile,
    required this.description,
    required this.stock,
    required this.price,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'category': category,
    'published_year': publishedYear,
    'pages': pages,
    'language': language,
    // The image file itself is not serialized to JSON.
    // It will be handled as a separate part of the multipart form data request.
    // 'imageFile': imageFile.toString(), // Removed as per standard file upload practice
    'description': description,
    'stock': stock,
    'price': price,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };
}