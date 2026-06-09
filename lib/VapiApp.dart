import "package:flutter/material.dart";
import 'package:vapi/screens/MainSrceen.dart';


class VapiApp extends StatelessWidget {
  const VapiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Vapi Music",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.dark(
          primary:  Color(0xFF90E9F5),
          secondary:  Color(0xFF43B6CC),
          surface: Color(0xFF282828),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFF121212),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF43B6CC),
            foregroundColor: Colors.black,
            shape: StadiumBorder(),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF282828),
          hintStyle: TextStyle(color: Colors.grey[500]),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(30),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const MainScreen(),
    );
  }
}