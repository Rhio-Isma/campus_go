import 'package:flutter/material.dart';
import './pages/home_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  await Supabase.initialize(
    url: 'https://uhwwxslpinxibqmkzkvv.supabase.co',
    publishableKey: 'sb_publishable_E-V8Pad0U_-s79tTIzbwBw_FGEaU6jF',
  );
  runApp(const CampusGoApp());
}

class CampusGoApp extends StatelessWidget {
  const CampusGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CampusGo',
      home: CampusGoHomePage(),
    );
  }
}

