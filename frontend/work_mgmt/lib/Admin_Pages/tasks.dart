import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:work_mgmt/address.dart';

import '../search_field.dart';

class TaskTabs extends StatefulWidget {
  const TaskTabs({super.key});

  @override
  State<TaskTabs> createState() => _TaskTabsState();
}

class _TaskTabsState extends State<TaskTabs> with TickerProviderStateMixin {
  List<dynamic> completedTasks = [];
  List<dynamic> inProgressTasks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchTasks();
  }

  Future<void> fetchTasks() async {
    try {
      final response = await http.get(
        Uri.parse('http://$host/tasks/alltasks'),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final tasks = data['tasks'] ?? [];

        setState(() {
          completedTasks = tasks
              .where(
                (task) =>
                    task['status'] == 'completed' || task['completed'] == true,
              )
              .toList();

          inProgressTasks = tasks
              .where(
                (task) =>
                    task['status'] == 'in_progress' &&
                    task['completed'] != true,
              )
              .toList();

          isLoading = false;
        });
      } else {
        print("Failed to load tasks");
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Error: $e");
      setState(() => isLoading = false);
    }
  }

  String formatDate(String dateStr) {
    try {
      return DateFormat.yMMMd().format(DateFormat('dd-MM-yyyy').parse(dateStr));
    } catch (e) {
      return dateStr;
    }
  }

  Widget buildTaskCard(
    Map<String, dynamic> task,
    Color iconColor,
    IconData icon,
  ) {
    final user = task['userId'];
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        trailing: Image.asset(
          task['status'] == 'completed'
              ? 'assets/completed.png'
              : 'assets/loading.png',
          width: 40,
          height: 40,
        ),

        title: Column(
          children: [
            Text(
              task['title'] ?? 'No Title',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                Icon(Icons.person),
                const SizedBox(width: 40),
                Text(
                  'Name: ${user is Map && user.containsKey('name') ? user['name'] : 'Unknown'}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),

            Row(
              children: [
                Icon(Icons.person),
                const SizedBox(width: 40),
                Text(
                  'Date: ${formatDate(task['date'] ?? '')}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.person),
                const SizedBox(width: 40),
                Text(
                  'Due: ${formatDate(task['dueDate'] ?? '')}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Icon(Icons.person),
                const SizedBox(width: 40),
                Text(
                  'Summary: ${task['summaries'] ?? ''}',
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final TabController tabController = TabController(length: 2, vsync: this);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tasks'),
          backgroundColor: Color(0xff090040),
          foregroundColor: Colors.white,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TabBar(
                controller: tabController,
                tabs: [
                  Tab(
                    text: "In Progress (${inProgressTasks.length})",
                    icon: Image.asset(
                      "assets/loading.png",
                      width: 28,
                      height: 28,
                    ),
                  ),
                  Tab(
                    text: "Completed (${completedTasks.length})",
                    icon: Image.asset(
                      'assets/completed.png',
                      width: 28,
                      height: 28,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      controller: tabController,
                      children: [
                        inProgressTasks.isEmpty
                            ? const Center(child: Text("No In Progress tasks"))
                            : ListView.builder(
                                itemCount: inProgressTasks.length,
                                itemBuilder: (context, index) => buildTaskCard(
                                  inProgressTasks[index],
                                  Colors.orange,
                                  Icons.timelapse,
                                ),
                              ),
                        completedTasks.isEmpty
                            ? const Center(child: Text("No Completed tasks"))
                            : ListView.builder(
                                itemCount: completedTasks.length,
                                itemBuilder: (context, index) => buildTaskCard(
                                  completedTasks[index],
                                  Colors.green,
                                  Icons.check_circle,
                                ),
                              ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
