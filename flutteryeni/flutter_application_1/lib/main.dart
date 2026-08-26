import 'package:flutter/material.dart';
import 'package:flutter_application_1/listpage.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyApp(),
    );
  }
  const MyApp({super.key});
}
  class HomePage extends StatelessWidget {
  const HomePage({super.key});
  void _navigatorToList(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const listpage()),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Page'),
        ),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _navigatorToList(context),
          child: const Text('Go to List Page'),
        ),
    ),
   );
  }
}


