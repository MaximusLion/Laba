import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/image_model.dart';

class ApiClient {
  static const String _baseUrl = 'https://picsum.photos/v2';

  Future<List<ImageModel>> fetchImages({int page = 1, int limit = 100}) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/list?page=$page&limit=$limit'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(utf8.decode(response.bodyBytes));
      return _parseImageList(data);
    } else {
      throw Exception('Failed to load images. Status code: ${response.statusCode}');
    }
  }

  List<ImageModel> _parseImageList(dynamic data) {
    if (data is List) {
      return data.map((item) => ImageModel.fromJson(item)).toList();
    }
    return [];
  }
}
