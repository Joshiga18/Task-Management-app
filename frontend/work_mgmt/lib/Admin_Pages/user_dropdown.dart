import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:work_mgmt/address.dart'; // adjust import path if needed

class UserDropdown extends StatefulWidget {
  const UserDropdown({super.key});

  @override
  State<UserDropdown> createState() => _UserDropdownState();
}

class _UserDropdownState extends State<UserDropdown> {
  String? selectedUser;
  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      final response = await http.get(Uri.parse('http://$host/admin/allusers'));
      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        if (jsonData['status'] == true) {
          setState(() {
            users = List<Map<String, dynamic>>.from(jsonData['users']);
            print("Fetched users: $users");
          });
        } else {
          print("API returned status false: ${jsonData['message']}");
        }
      } else {
        print("Failed to fetch users: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching users: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select User")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: users.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : DropdownButtonFormField<String>(
                value: selectedUser,
                onChanged: (value) {
                  setState(() {
                    selectedUser = value;
                    print("Selected User ID: $value");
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
                  labelText: "Select User",
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null ? 'Please select a user' : null,
              ),
      ),
    );
  }
}
