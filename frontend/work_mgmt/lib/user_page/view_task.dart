import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:work_mgmt/user_page/leave.dart';
import 'package:work_mgmt/user_page/otheruser_task.dart';
import 'package:work_mgmt/user_page/todotile.dart';
import 'package:work_mgmt/user_page/user_login.dart';
import 'package:http/http.dart' as http;
import 'package:jwt_decoder/jwt_decoder.dart';

import '../address.dart';

class viewTasks extends StatefulWidget {
  final String userId;
  final String token;
  final dynamic taskList; // remove if not used
  const viewTasks({
    super.key,
    required this.userId,
    required this.token,
    required this.taskList, // can be removed unless used elsewhere
  });

  @override
  State<viewTasks> createState() => _viewTasksState();
}

class _viewTasksState extends State<viewTasks> {
  bool Todo = true, In_Progress = false, Completed = false;
  late String userId;

  List<Map<String, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    Map<String, dynamic> jwtDecodedToken = JwtDecoder.decode(widget.token);
    userId = jwtDecodedToken['_id'];
    viewTodoList(userId);
  }

  void updateItem(
    String id,
    String summary,
    String date,
    bool completed,
    String status,
  ) async {
    var regBody = {
      "id": id,
      "summary": summary,
      "date": date,
      "completed": completed,
      "status": status,
    };

    final response = await http.post(
      Uri.parse("http://$host/tasks/addSummary"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(regBody),
    );

    if (response.statusCode == 200) {
      print("✅ Summary added successfully");
    } else {
      print("❌ Failed to add summary: ${response.body}");
    }
  }

  void viewTodoList(String userId) async {
    try {
      var response = await http.get(
        Uri.parse('http://$host/tasks/user/${widget.userId}'),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        var jsonResponse = jsonDecode(response.body);
        setState(() {
          items = List<Map<String, dynamic>>.from(jsonResponse['tasks']);
        });
      } else {
        print('Failed to load tasks: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching tasks: $e');
    }
  }

  void checkBoxChanged(bool? value, int index) {
    bool isNowCompleted = !(items[index]['completed'] ?? false);

    setState(() {
      items[index]['completed'] = isNowCompleted;
      items[index]['status'] = isNowCompleted ? 'completed' : 'todo';
    });

    updateItem(
      items[index]['_id'],
      items[index]['date'],
      items[index]['summaries'] ?? '',
      isNowCompleted,
      items[index]['status'], // now has 'completed' or 'todo'
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isNowCompleted ? 'Task  completed!' : 'Marked as todo'),
        backgroundColor: Colors.blue,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void summaryTask(int index) {
    final summaryController = TextEditingController();
    final dateController = TextEditingController();
    DateTime? selectedDate;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Task Summary & Notes'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add your summary notes:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: summaryController,
                maxLines: 5,
                decoration: const InputDecoration(
                  hintText: 'Enter your progress summary...',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: dateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Pick Date',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );

                  if (pickedDate != null) {
                    selectedDate = pickedDate;
                    dateController.text = DateFormat(
                      'dd-MM-yyyy',
                    ).format(pickedDate);
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (summaryController.text.isNotEmpty) {
                setState(() {
                  items[index]['summaries'] ??= []; // Initialize if null
                  items[index]['summaries'].add({
                    'date': dateController.text,
                    'text': summaryController.text,
                  });

                  items[index]['status'] = 'in_progress';
                });
                updateItem(
                  items[index]['_id'],
                  summaryController.text,
                  dateController.text,
                  items[index]['completed'] ?? false,
                  'in_progress',
                );

                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Summary saved!')));
              }
            },
            child: const Text('Save Summary'),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> getFilteredTasks() {
    // final task = filteredTasks[index];

    if (Todo) {
      return items
          .where(
            (task) =>
                (task['status'] == null || task['status'] == 'todo') &&
                !(task['completed'] ?? false),
          )
          .toList();
    } else if (In_Progress) {
      return items
          .where(
            (task) =>
                task['status'] == 'in_progress' &&
                !(task['completed'] ?? false),
          )
          .toList();
    } else if (Completed) {
      return items
          .where(
            (task) =>
                task['completed'] == true || task['status'] == 'completed',
          )
          .toList();
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = getFilteredTasks();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Tasks'),
        backgroundColor: Color(0xff090040),
        foregroundColor: Colors.white,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset('assets/logo.png', height: 40),
        ),

        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => Alltasks()),
              );
            },
            icon: Icon(Icons.supervised_user_circle_sharp),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => userlogin()),
              );
            },
            icon: Icon(Icons.logout),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      LeavePage(token: widget.token, userId: widget.userId),
                ),
              );
            },
            icon: Icon(Icons.holiday_village),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              buildFilterTab('Todo', Todo, () {
                setState(() {
                  Todo = true;
                  In_Progress = false;
                  Completed = false;
                });
              }),
              buildFilterTab('In Progress', In_Progress, () {
                setState(() {
                  Todo = false;
                  In_Progress = true;
                  Completed = false;
                });
              }),
              buildFilterTab('Completed', Completed, () {
                setState(() {
                  Todo = false;
                  In_Progress = false;
                  Completed = true;
                });
              }),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: items.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filteredTasks.isEmpty
                ? Center(
                    child: Text(
                      Todo
                          ? "No tasks to do"
                          : Completed
                          ? "No completed tasks"
                          : "No tasks In Progress",
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = filteredTasks[index];
                      final originalIndex = items.indexWhere(
                        (t) => t['title'] == task['title'],
                      );

                      return TodoTile(
                        task: task,
                        taskcompleted: task['completed'] ?? false,
                        onChanged: (value) {
                          if (originalIndex != -1) {
                            Future.delayed(
                              const Duration(milliseconds: 300),
                              () {
                                checkBoxChanged(value, originalIndex);
                              },
                            );
                          }
                        },

                        summary: () {
                          final itemIndex = items.indexWhere(
                            (t) => t['_id'] == task['_id'],
                          );
                          if (itemIndex != -1) {
                            summaryTask(itemIndex);
                          }
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget buildFilterTab(String title, bool isActive, VoidCallback onTap) {
    return isActive
        ? Material(
            elevation: 5,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 5.0,
              ),
              decoration: BoxDecoration(
                color: Colors.greenAccent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          )
        : GestureDetector(
            onTap: onTap,
            child: Text(
              title,
              style: const TextStyle(fontSize: 20, color: Colors.black54),
            ),
          );
  }
}
