import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:work_mgmt/address.dart';

class AdminLeavePanel extends StatefulWidget {
  const AdminLeavePanel({super.key});

  @override
  State<AdminLeavePanel> createState() => _AdminLeavePanelState();
}

class _AdminLeavePanelState extends State<AdminLeavePanel> {
  List<dynamic> leaveRequests = [];

  Future<void> fetchLeaves() async {
    final url = Uri.parse('http://$host/leave/getAllLeaves');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          leaveRequests = data;
        });
      } else {
        print("Failed to load leaves: ${response.statusCode}");
        // Optional: Show error to user
      }
    } catch (e) {
      print("Error fetching leaves: $e");
      // Optional: Show error to user
    }
  }

  Future<void> updateLeaveStatus(String id, String status) async {
    final url = Uri.parse('http://$host/leave/updateLeaveStatus/$id');

    final response = await http.put(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id': id, 'status': status}),
    );

    if (response.statusCode == 200) {
      fetchLeaves(); // Refresh list
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to update')));
    }
  }

  @override
  void initState() {
    super.initState();
    fetchLeaves();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Admin Leave Panel"),
        backgroundColor: Color(0xff090040),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: leaveRequests.length,
        itemBuilder: (context, index) {
          final leave = leaveRequests[index];
          return Card(
            color: Color(0xFFF1F4FF),
            margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(
                leave['name'],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Date: ${leave['date']}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    "Reason: ${leave['reason']}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    "Status: ${leave['status'] ?? 'Pending'}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              trailing: leave['status'] == 'Pending'
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.check_circle, color: Colors.green),
                          onPressed: () =>
                              updateLeaveStatus(leave['_id'], 'Approved'),
                        ),
                        IconButton(
                          icon: Icon(Icons.cancel, color: Colors.red),
                          onPressed: () =>
                              updateLeaveStatus(leave['_id'], 'Rejected'),
                        ),
                      ],
                    )
                  : Icon(
                      leave['status'] == 'Approved'
                          ? Icons.check_circle
                          : Icons.cancel,
                      color: leave['status'] == 'Approved'
                          ? Colors.green
                          : Colors.red,
                    ),
            ),
          );
        },
      ),
    );
  }
}
