// To parse this JSON data, do
//
//     final bookModel = bookModelFromJson(jsonString);

import 'dart:convert';

BookModel bookModelFromJson(String str) => BookModel.fromJson(json.decode(str));

String bookModelToJson(BookModel data) => json.encode(data.toJson());

class BookModel {
  int currentPage;
  List<Datum> data;
  String firstPageUrl;
  int from;
  int lastPage;
  String lastPageUrl;
  List<Link> links;
  String? nextPageUrl;
  String path;
  int perPage;
  String? prevPageUrl;
  int to;
  int total;

  BookModel({
    required this.currentPage,
    required this.data,
    required this.firstPageUrl,
    required this.from,
    required this.lastPage,
    required this.lastPageUrl,
    required this.links,
    this.nextPageUrl,
    required this.path,
    required this.perPage,
    this.prevPageUrl,
    required this.to,
    required this.total,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) => BookModel(
    currentPage: json["current_page"],
    data: List<Datum>.from(json["data"].map((x) => Datum.fromJson(x))),
    firstPageUrl: json["first_page_url"],
    from: json["from"],
    lastPage: json["last_page"],
    lastPageUrl: json["last_page_url"],
    links: List<Link>.from(json["links"].map((x) => Link.fromJson(x))),
    nextPageUrl: json["next_page_url"],
    path: json["path"],
    perPage: json["per_page"],
    prevPageUrl: json["prev_page_url"],
    to: json["to"],
    total: json["total"],
  );

  Map<String, dynamic> toJson() => {
    "current_page": currentPage,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
    "first_page_url": firstPageUrl,
    "from": from,
    "last_page": lastPage,
    "last_page_url": lastPageUrl,
    "links": List<dynamic>.from(links.map((x) => x.toJson())),
    "next_page_url": nextPageUrl,
    "path": path,
    "per_page": perPage,
    "prev_page_url": prevPageUrl,
    "to": to,
    "total": total,
  };
}

class Datum {
  int id;
  String? title;
  String? author;
  String? category;
  int? publishedYear;
  int? pages;
  String? language;
  String? image;
  String? description;
  int? stock;
  String? price;
  String? createdAt;
  String? updatedAt;
  String? imageUrl; // This is the new field for the full URL

  Datum({
    required this.id,
    this.title,
    this.author,
    this.category,
    this.publishedYear,
    this.pages,
    this.language,
    this.image,
    this.description,
    this.stock,
    this.price,
    this.createdAt,
    this.updatedAt,
    this.imageUrl, // Also added to the constructor
  });

  factory Datum.fromJson(Map<String, dynamic> json) => Datum(
    id: json["id"],
    title: json["title"],
    author: json["author"],
    category: json["category"],
    publishedYear: json["published_year"],
    pages: json["pages"],
    language: json["language"],
    image: json["image"],
    description: json["description"],
    stock: json["stock"],
    price: json["price"],
    createdAt: json["created_at"],
    updatedAt: json["updated_at"],
    // IMPORTANT: Check for image, if it exists build the full URL.
    // Otherwise, assign a path for the default image.
    imageUrl: json["image"] != null 
        ? "http://10.0.2.2:8000/storage/${json["image"]}"
        : null, // The view will handle the default asset image
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "author": author,
    "category": category,
    "published_year": publishedYear,
    "pages": pages,
    "language": language,
    "image": image,
    "description": description,
    "stock": stock,
    "price": price,
    "created_at": createdAt,
    "updated_at": updatedAt,
    "image_url": imageUrl, // Correct key for the frontend
  };
}

class Link {
  String? url;
  String label;
  int? page;
  bool active;

  Link({
    this.url,
    required this.label,
    this.page,
    required this.active,
  });

  factory Link.fromJson(Map<String, dynamic> json) => Link(
    url: json["url"],
    label: json["label"],
    page: json["page"],
    active: json["active"],
  );

  Map<String, dynamic> toJson() => {
    "url": url,
    "label": label,
    "page": page,
    "active": active,
  };
}
