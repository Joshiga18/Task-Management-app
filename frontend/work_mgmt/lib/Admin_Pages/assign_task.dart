import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:work_mgmt/address.dart';

import '../search_field.dart';

class AssignTask extends StatefulWidget {
  const AssignTask({super.key});

  @override
  State<AssignTask> createState() => _AssignTaskState();
}

class _AssignTaskState extends State<AssignTask> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController dateController = TextEditingController();
  TextEditingController dueDateController = TextEditingController();
  TextEditingController timeController = TextEditingController();
  TextEditingController taskController = TextEditingController();

  List<dynamic> assignedTasks = [];
  List<dynamic> filteredTasks = [];
  bool isSearching = false;

  String? selectedUser;
  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    fetchUsers();
    viewTasks();
  }

  Future<void> postTask(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      final taskData = {
        "userId": selectedUser,
        "title": taskController.text,
        "date": dateController.text,
        "dueDate": dueDateController.text,
        "time": timeController.text,
      };

      var response = await http.post(
        Uri.parse('http://$host/tasks/add'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(taskData),
      );

      var jsonResponse = jsonDecode(response.body);

      if (jsonResponse['status'] == true) {
        Navigator.pop(context);
        await viewTasks();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Task Assigned Successfully")),
        );
        taskController.clear();
        dateController.clear();
        dueDateController.clear();
        timeController.clear();
        selectedUser = null;
      }
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2222),
    );

    if (picked != null) {
      String formattedDate = DateFormat('dd-MM-yyyy').format(picked);
      setState(() {
        controller.text = formattedDate;
      });
    }
  }

  Future<void> _pickTime(TextEditingController controller) async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      controller.text = picked.format(context);
    }
  }

  Future<void> fetchUsers() async {
    final response = await http.get(Uri.parse('http://$host/admin/allusers'));

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      if (jsonData['status']) {
        setState(() {
          users = List<Map<String, dynamic>>.from(jsonData['users']);
        });
      }
    }
  }

  Future<void> viewTasks() async {
    final response = await http.get(Uri.parse('http://$host/tasks/alltasks'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status']) {
        setState(() {
          assignedTasks = data['tasks'];
        });
      }
    }
  }

  DateTime parseCustomDate(String dateString) {
    return DateFormat('dd-MM-yyyy').parse(dateString);
  }

  void filterTasksByDate(String searchDate) {
    if (searchDate.isEmpty) {
      setState(() {
        isSearching = false;
      });
      return;
    }

    try {
      final searchDateObj = DateFormat('dd-MM-yyyy').parse(searchDate);
      setState(() {
        filteredTasks = assignedTasks.where((task) {
          final taskDate = parseCustomDate(task['date']);
          return DateFormat('dd-MM-yyyy').format(taskDate) ==
              DateFormat('dd-MM-yyyy').format(searchDateObj);
        }).toList();
        isSearching = true;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter date in DD-MM-YYYY format')),
      );
    }
  }

  void clearSearch() {
    setState(() {
      isSearching = false;
    });
  }

  void editTask(int index) {
    TextEditingController editController = TextEditingController(
      text: assignedTasks[index]['title'],
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Task'),
        content: TextField(
          controller: editController,
          decoration: const InputDecoration(labelText: 'Task Name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final update = editController.text;
              final response = await http.post(
                Uri.parse('http://$host/tasks/updateTodo'),
                headers: {"Content-Type": "application/json"},
                body: jsonEncode({
                  "id": assignedTasks[index]['_id'],
                  "title": update,
                }),
              );
              final jsonResponse = jsonDecode(response.body);
              if (jsonResponse['status'] == true) {
                setState(() {
                  assignedTasks[index]['title'] = editController.text;
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Task updated!'),
                    backgroundColor: Colors.blue,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void deleteitem(String id, int itemIndex) async {
    var regBody = {"id": id};

    var response = await http.post(
      Uri.parse('http://$host/tasks/deleteTodo'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(regBody),
    );

    var jsonResponse = jsonDecode(response.body);
    if (jsonResponse['status']) {
      setState(() {
        assignedTasks.removeAt(itemIndex);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xff090040),
        foregroundColor: Colors.white,
        title: const Text('ASSIGN TASK'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: DateSearchField(
              onDateSelected: filterTasksByDate,
              onClear: clearSearch,
              isSearching: isSearching,
            ),
          ),
          Expanded(
            child: (isSearching ? filteredTasks : assignedTasks).isEmpty
                ? const Center(child: Text("No tasks found"))
                : ListView.builder(
                    itemCount: isSearching
                        ? filteredTasks.length
                        : assignedTasks.length,
                    itemBuilder: (context, index) {
                      final task = isSearching
                          ? filteredTasks[index]
                          : assignedTasks[index];
                      final user = task['userId'];
                      return Card(
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            color: Color(0xFF4A4A58), // ✅ Border color here
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        color: Color(0xff8CCDEB),
                        margin: const EdgeInsets.all(10),
                        elevation: 2,
                        child: ListTile(
                          title: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // ✅ Tick icon + Task name in one line
                              Row(
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: task['status'] == 'completed'
                                        ? Colors.green
                                        : task['status'] == 'in_progress'
                                        ? Colors.orange
                                        : Colors.black87,
                                  ),
                                  const SizedBox(width: 40),
                                  Text(
                                    task['title'] ?? 'No Title',
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 15),
                              Row(
                                children: [
                                  const SizedBox(width: 38),
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 16,
                                    color: Colors.black87,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    ' ${DateFormat.yMMMd().format(parseCustomDate(task['date']))}',
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 4),

                              // 👤 User Name
                              Row(
                                children: [
                                  const SizedBox(width: 38),
                                  const Icon(
                                    Icons.person,
                                    size: 16,
                                    color: Colors.black87,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    ' ${user is Map && user.containsKey('name') ? user['name'] : 'Unknown'}',
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 4),

                              // 📌 Due Date
                              Row(
                                children: [
                                  const SizedBox(width: 38),
                                  const Icon(
                                    Icons.event,
                                    size: 16,
                                    color: Colors.black87,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    ' ${DateFormat.yMMMd().format(parseCustomDate(task['dueDate']))}',
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),

                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () {
                                  final itemIndex =
                                      (isSearching
                                              ? filteredTasks
                                              : assignedTasks)
                                          .indexOf(task);
                                  if (itemIndex != -1) {
                                    editTask(itemIndex);
                                  }
                                },
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.black,
                                ),
                              ),
                              IconButton(
                                onPressed: () {
                                  final itemIndex =
                                      (isSearching
                                              ? filteredTasks
                                              : assignedTasks)
                                          .indexOf(task);
                                  if (itemIndex != -1) {
                                    String taskId = (isSearching
                                        ? filteredTasks
                                        : assignedTasks)[itemIndex]['_id'];
                                    deleteitem(taskId, itemIndex);
                                  }
                                },
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            barrierColor: Colors.transparent,
            context: context,
            builder: (BuildContext context) {
              return _addTask(context);
            },
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _addTask(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SizedBox(
        width: 350,
        height: 500,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: dateController,
                  readOnly: true,
                  onTap: () => _pickDate(dateController),
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_month_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: dueDateController,
                  readOnly: true,
                  onTap: () => _pickDate(dueDateController),
                  decoration: const InputDecoration(
                    labelText: 'Due Date',
                    prefixIcon: Icon(Icons.date_range),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: timeController,
                  readOnly: true,
                  onTap: () => _pickTime(timeController),
                  decoration: const InputDecoration(
                    labelText: 'Time',
                    prefixIcon: Icon(Icons.access_time),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: taskController,
                  decoration: const InputDecoration(
                    labelText: 'Task',
                    prefixIcon: Icon(Icons.task),
                  ),
                ),
                const SizedBox(height: 10),
                users.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : DropdownButtonFormField<String>(
                        value: selectedUser,
                        onChanged: (value) {
                          setState(() {
                            selectedUser = value;
                          });
                        },
                        items: users.map((user) {
                          return DropdownMenuItem<String>(
                            value: user['_id'],
                            child: Text(
                              user['name'],
                              style: const TextStyle(color: Colors.black),
                            ),
                          );
                        }).toList(),
                        decoration: const InputDecoration(
                          labelText: 'Select User',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            value == null ? 'Please select a user' : null,
                      ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    await postTask(context);
                  },
                  child: const Text('Add task'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
