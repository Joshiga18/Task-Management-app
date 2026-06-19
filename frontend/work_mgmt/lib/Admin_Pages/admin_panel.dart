import 'package:flutter/material.dart';
import 'package:work_mgmt/Admin_Pages/admin_leave.dart';
import 'package:work_mgmt/Admin_Pages/tasks.dart';
import 'package:work_mgmt/Admin_Pages/user_page.dart';

import 'add_user.dart';
import 'assign_task.dart';
import 'login_admin.dart';

class adminPage extends StatefulWidget {
  const adminPage({super.key});

  @override
  State<adminPage> createState() => _adminPageState();
}

class _adminPageState extends State<adminPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Admin Panel'),
        backgroundColor: Color(0xff090040),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
              );
            },
            icon: Icon(Icons.logout),
          ),
          IconButton(onPressed: () {}, icon: Icon(Icons.notifications)),
          CircleAvatar(
            backgroundColor: Colors.white,
            child: Image.asset('assets/admin.png'),
          ),
        ],
      ),
      backgroundColor: const Color(0xFFF1F4FF),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: GridView.count(
            mainAxisSpacing: 60,
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            children: [
              roleCard(
                title: 'Add user',
                imagePath: 'assets/adduser.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => addUser()),
                  );
                },
              ),
              roleCard(
                title: 'Assign task',
                imagePath: 'assets/assigntask.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AssignTask()),
                  );
                },
              ),
              roleCard(
                title: 'Tasks',
                imagePath: 'assets/loading.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => TaskTabs()),
                  );
                },
              ),

              roleCard(
                title: 'Users',
                imagePath: 'assets/allusers.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AdminUsersScreen()),
                  );
                },
              ),
              roleCard(
                title: "Leave",
                imagePath: 'assets/assigntask.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => AdminLeavePanel()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget roleCard({
    required String title,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      splashColor: Colors.blue.withOpacity(0.2),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(color: Colors.black, blurRadius: 3, offset: Offset(2, 4)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRect(
              child: Image.asset(
                imagePath,
                height: 100,
                width: 100,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
