import 'package:flutter/material.dart';
import 'package:work_mgmt/Admin_Pages/admin_leave.dart';
import 'package:work_mgmt/Admin_Pages/welcomepage.dart';
import 'package:work_mgmt/user_page/leave.dart';
import 'package:work_mgmt/user_page/user_login.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: admin());
  }
}
