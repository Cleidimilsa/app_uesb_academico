import 'package:flutter/material.dart';

void main() {
  runApp(const AppUesbAcademico());
}

class AppUesbAcademico extends StatelessWidget {
  const AppUesbAcademico({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Text('app_uesb_academico'),
        ),
      ),
    );
  }
}