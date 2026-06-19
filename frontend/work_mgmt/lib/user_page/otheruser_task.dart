import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:work_mgmt/address.dart'; // make sure this contains `host`

class Alltasks extends StatefulWidget {
  const Alltasks({super.key});

  @override
  State<Alltasks> createState() => _AlltasksState();
}

class _AlltasksState extends State<Alltasks> {
  List<dynamic> allTasks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchAllTasks();
  }

  Future<void> fetchAllTasks() async {
    final url = Uri.parse(
      'http://$host/tasks/alltasks',
    ); // your backend endpoint
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        setState(() {
          allTasks = jsonData['tasks'] ?? [];
          isLoading = false;
        });
      } else {
        print("Error loading tasks: ${response.statusCode}");
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Exception: $e");
      setState(() => isLoading = false);
    }
  }

  DateTime parseCustomDate(String? dateStr) {
    try {
      if (dateStr == null) return DateTime.now();
      return DateFormat('dd-MM-yyyy').parse(dateStr);
    } catch (e) {
      return DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Users Tasks'),
        backgroundColor: Color(0xFF2A1458),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(padding: const EdgeInsets.all(8.0)),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : allTasks.isEmpty
                ? const Center(child: Text('No tasks found'))
                : ListView.builder(
                    itemCount: allTasks.length,
                    itemBuilder: (context, index) {
                      final task = allTasks[index];
                      final user = task['userId'];

                      return Card(
                        margin: const EdgeInsets.all(10),
                        elevation: 2,
                        child: ListTile(
                          title: Text(task['title'] ?? 'No Title'),
                          subtitle: Text(
                            'User: ${user is Map && user.containsKey('name') ? user['name'] : 'Unknown'}\n'
                            'Date: ${DateFormat.yMMMd().format(parseCustomDate(task['date']))}\n'
                            'Time: ${task['time'] ?? 'N/A'}\n'
                            'Due Date: ${DateFormat.yMMMd().format(parseCustomDate(task['dueDate']))}',
                          ),
                          trailing: Icon(
                            Icons.check_circle, // or Icons.timelapse
                            color: task['status'] == 'completed'
                                ? Colors.green
                                : task['status'] == 'in_progress'
                                ? Colors.orange
                                : Colors.black87,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
