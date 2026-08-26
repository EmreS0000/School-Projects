import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

/// ============================================
/// API SERVICE - HTTP PACKAGE
/// ============================================

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  /// GET - Kullanıcı listesi
  Future<List<UserHttp>> getUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = jsonDecode(response.body);
        return jsonData.map((json) => UserHttp.fromJson(json)).toList();
      } else {
        throw 'Sunucu hatası: ${response.statusCode}';
      }
    } catch (e) {
      throw 'Veri alınamadı: $e';
    }
  }

  /// GET - Tek kullanıcı
  Future<UserHttp> getUserById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/users/$id'));
    
    if (response.statusCode == 200) {
      return UserHttp.fromJson(jsonDecode(response.body));
    } else {
      throw 'Kullanıcı bulunamadı';
    }
  }

  /// POST - Yeni kullanıcı oluştur
  Future<UserHttp> createUser(UserHttp user) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 201) {
      return UserHttp.fromJson(jsonDecode(response.body));
    } else {
      throw 'Kullanıcı oluşturulamadı';
    }
  }

  /// PUT - Kullanıcı güncelle
  Future<UserHttp> updateUser(UserHttp user) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/${user.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );

    if (response.statusCode == 200) {
      return UserHttp.fromJson(jsonDecode(response.body));
    } else {
      throw 'Kullanıcı güncellenemedi';
    }
  }

  /// DELETE - Kullanıcı sil
  Future<void> deleteUser(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/users/$id'),
    );

    if (response.statusCode != 200) {
      throw 'Kullanıcı silinemedi';
    }
  }

  /// GET - Post listesi
  Future<List<Post>> getPosts() async {
    final response = await http.get(Uri.parse('$baseUrl/posts'));
    
    if (response.statusCode == 200) {
      final List<dynamic> jsonData = jsonDecode(response.body);
      return jsonData.map((json) => Post.fromJson(json)).toList();
    } else {
      throw 'Post listesi alınamadı';
    }
  }

  /// POST - Yeni post oluştur
  Future<Post> createPost(Post post) async {
    final response = await http.post(
      Uri.parse('$baseUrl/posts'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(post.toJson()),
    );

    if (response.statusCode == 201) {
      return Post.fromJson(jsonDecode(response.body));
    } else {
      throw 'Post oluşturulamadı';
    }
  }
}
