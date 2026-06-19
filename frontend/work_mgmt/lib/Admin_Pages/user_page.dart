import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

import '../address.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  List<Map<String, dynamic>> users = [];

  Future<void> fetchUsersWithTasks() async {
    final response = await http.get(
      Uri.parse('http://$host/admin/users-with-tasks'),
    );

    if (response.statusCode == 200) {
      setState(() {
        users = List<Map<String, dynamic>>.from(jsonDecode(response.body));
      });
    } else {
      print('Failed to load user task stats');
    }
  }

  @override
  void initState() {
    super.initState();
    fetchUsersWithTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Users & Their Tasks"),
        backgroundColor: Color(0xff090040),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return Card(
            color: Color(0xFFF1F4FF),
            margin: const EdgeInsets.all(12),
            elevation: 4,
            child: ListTile(
              //title: Text(user['name']),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // const SizedBox(width: 38),
                      const SizedBox(width: 6),
                      Text(
                        user['name'],
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 7),
                  Row(
                    children: [
                      // const SizedBox(width: 38),
                      const Icon(
                        Icons.email_outlined,
                        size: 16,
                        color: Colors.black87,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "Email: ${user['email']}",
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      //const SizedBox(width: 38),
                      const Icon(Icons.task, size: 16, color: Colors.black87),
                      const SizedBox(width: 6),
                      Text(
                        "Total Tasks: ${user['totalTasks']}",
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // const SizedBox(width: 38),
                      const Icon(
                        Icons.task_alt,
                        size: 16,
                        color: Colors.black87,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "Completed Tasks: ${user['completedTasks']}",
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
