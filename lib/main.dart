import 'package:crud_api_app/screens/home_screen.dart';
import 'package:flutter/material.dart';


void main (){
  runApp(CrudApp());
}

class CrudApp extends StatelessWidget {
  const CrudApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
      ),
      title: 'Crud App',
      home: HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
