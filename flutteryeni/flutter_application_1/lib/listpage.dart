import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class listpage extends StatefulWidget {
  const listpage({super.key});
  
@override
  State<listpage> createState() => _listpageState();
}
  
  class _listpageState extends State<listpage> {
    @override
    void initState() {
      super.initState();
      _usesFuture=FetchData();
    }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('List Page'),
      ),
      body: Center(
        child: FutureBuilder<List<User>>(
          future: _usesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            } else if (snapshot.hasError) {
              return Text('Error: ${snapshot.error}');
            } else if (snapshot.hasData) {
              final users = snapshot.data!;
              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return ListTile(
                    title: Text(user.name),
                    subtitle: Text(user.email),
                  );
                },
              );
            } else {
              return const Text('No data found');
            }
          },
        ),
      ),
    );
  }
  
  Future<List<User>> FetchData() async {
    await Future.delayed(const Duration(seconds: 2));
    return http.get(Uri.parse('https://jsonplaceholder.typicode.com/users'))
      .then((response) {
        if (response.statusCode == 200) {
          List jsonResponse = json.decode(response.body);
          return jsonResponse.map((data) => User.fromJson(data)).toList();
        } else {
          throw Exception('Unexpected error occured!');
        }
      });
  }

 
}
  class User {
    final int id;
    final String name;
    final String username;
    final String email;

    User({
      required this.id,
      required this.name,
      required this.username,
      required this.email,
    });

    factory User.fromJson(Map<String, dynamic> json) {
      return User(
        id: json['id'],
        name: json['name'],
        username: json['username'],
        email: json['email'],
      );
    }
  }