import 'dart:convert';

class ImageModel {
  final String id;
  final String author;
  final int width;
  final int height;
  final String url;
  final String downloadUrl;

  ImageModel({
    required this.id,
    required this.author,
    required this.width,
    required this.height,
    required this.url,
    required this.downloadUrl,
  });

  factory ImageModel.fromJson(Map<String, dynamic> json) => ImageModel(
    id: json["id"].toString(),
    author: json["author"].toString(),
    width: json["width"] is int ? json["width"] : int.parse(json["width"].toString()),
    height: json["height"] is int ? json["height"] : int.parse(json["height"].toString()),
    url: json["url"].toString(),
    downloadUrl: json["download_url"].toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "author": author,
    "width": width,
    "height": height,
    "url": url,
    "download_url": downloadUrl,
  };
}

class ImageModelList {
  static List<ImageModel> fromJson(String str) {
    final List<dynamic> jsonList = json.decode(str);
    return jsonList.map((json) => ImageModel.fromJson(json)).toList();
  }

  static List<String> getUniqueAuthors(List<ImageModel> images) {
    final authors = images.map((img) => img.author).toSet().toList();
    authors.sort();
    return authors;
  }
  
  static List<ImageModel> filterByAuthor(List<ImageModel> images, String author) {
    return images.where((img) => img.author == author).toList();
  }
}