import 'package:flutter/material.dart';
import 'views/home_page.dart';

void main() => runApp(const LikelembaApp());


class LikelembaApp extends StatelessWidget {
  const LikelembaApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Likelemba', debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff087e70)), useMaterial3: true, scaffoldBackgroundColor: const Color(0xfff5f7f6)),
    home: const HomePage(),
  );
}
