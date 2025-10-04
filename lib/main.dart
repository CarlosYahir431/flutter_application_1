import 'package:flutter/material.dart';
// Update the import path if the file exists elsewhere, for example:
import 'package:flutter_application_1/presentation/screens/ferry/ferry.dart';
//import 'package: flutter_counter/presentation/screens/counter/counter_screen.dart';
 
//import 'package:hello_world_app/presentation/screens/counter/counter_functions_screen.dart';
// import 'package:hello_world_app/presentation/screens/counter/counter_screen.dart';
 
void main() {
  runApp(const MyApp());
}
 
class MyApp extends StatelessWidget {
  const MyApp({super.key});
 
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
        home: const ControlAforoPage());
  }
}