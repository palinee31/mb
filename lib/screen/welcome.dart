import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:project/screen/add.dart';
import 'package:project/screen/calendar.dart';
import 'package:project/screen/profile.dart';

import 'package:project/screen/save.dart';
import 'package:project/screen/home.dart';
import 'package:project/screen/warn.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: WelcomeScreen(),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  @override
  _WelcomeScreenState createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final FirebaseAuth auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    User? user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text('แอปบริหารเวลา'),
        backgroundColor: Color.fromARGB(253, 18, 145, 248),
      ),
      drawer: AppDrawer(auth: auth),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'สวัสดี, ${user?.displayName ?? 'ผู้ใช้'}!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              '“ความสำเร็จเริ่มต้นจากก้าวแรก”',
              style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
            ),
            SizedBox(height: 20),

            // Summary card
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('goals').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return buildSummaryCard('เป้าหมายทั้งหมด', Icons.list, Colors.blue, 'กำลังโหลด...');
                }
                if (snapshot.hasError) {
                  return buildSummaryCard('เป้าหมายทั้งหมด', Icons.list, Colors.blue, 'เกิดข้อผิดพลาด');
                }
                int totalGoals = snapshot.data?.docs.length ?? 0;
                return buildSummaryCard('เป้าหมายทั้งหมด', Icons.list, Colors.blue, totalGoals.toString());
              },
            ),

            SizedBox(height: 30),

            Text(
              '📌 งานที่ใกล้ครบกำหนด',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),

            Container(
              constraints: BoxConstraints(maxHeight: 400),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('goals').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('เกิดข้อผิดพลาด: ${snapshot.error}'));
                  }

                  var goals = snapshot.data!.docs
                      .map((doc) => doc.data() as Map<String, dynamic>)
                      .toList();
                  var dueTasks = goals.where((task) {
                    if (task['dueDate'] != null && task['status'] != 'เสร็จแล้ว') {
                      DateTime? dueDate = DateTime.tryParse(task['dueDate']);
                      if (dueDate == null) return false;
                      int daysLeft = dueDate.difference(DateTime.now()).inDays;
                      return daysLeft == 0 || daysLeft == 2;
                    }
                    return false;
                  }).toList();

                  dueTasks.sort((a, b) => a['dueDate'].compareTo(b['dueDate']));

                  if (dueTasks.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text("🎉 ไม่มีงานใกล้ครบกำหนดในตอนนี้"),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: dueTasks.length,
                    separatorBuilder: (context, index) => Divider(),
                    itemBuilder: (context, index) {
                      var task = dueTasks[index];
                      DateTime dueDate = DateTime.parse(task['dueDate']);
                      int daysLeft = dueDate.difference(DateTime.now()).inDays;

                      return ListTile(
                        tileColor: Colors.grey.shade100,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        title: Text(task['title'] ?? 'ไม่มีชื่อเรื่อง'),
                        subtitle: Text(
                          daysLeft == 0
                              ? '📅 ครบกำหนดวันนี้: ${DateFormat('yyyy-MM-dd').format(dueDate)}'
                              : '⏳ ครบกำหนดใน 2 วัน: ${DateFormat('yyyy-MM-dd').format(dueDate)}',
                        ),
                        trailing: Icon(
                          daysLeft == 0 ? Icons.warning : Icons.access_alarm,
                          color: daysLeft == 0 ? Colors.red : Colors.orange,
                        ),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(daysLeft == 0 ? 'เตือน!' : 'เตือนล่วงหน้า!'),
                              content: Text('งาน "${task['title']}" ${daysLeft == 0 ? 'ครบกำหนดวันนี้' : 'ครบกำหนดในอีก 2 วัน'}'),
                              actions: [
                                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('ยกเลิก')),
                                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text('ดำเนินการ')),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSummaryCard(String title, IconData icon, Color color, String count) {
    return Card(
      color: color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 5, // เพิ่มเงาให้การ์ด
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 30.0, horizontal: 20.0), // เพิ่มพื้นที่ในแนวตั้ง
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 50, color: Colors.white), // ขยายขนาดของไอคอน
            SizedBox(height: 15), // เพิ่มระยะห่างระหว่างไอคอนและข้อความ
            Text(title, style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text(count, style: TextStyle(color: Colors.white, fontSize: 18)), // ขยายขนาดของข้อความ
          ],
        ),
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  final FirebaseAuth auth;
  AppDrawer({required this.auth});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: Color.fromARGB(253, 18, 145, 248)),
            child: Text('เมนู', style: TextStyle(color: Colors.white, fontSize: 24)),
          ),
          buildDrawerItem(Icons.person, 'บัญชีผู้ใช้', () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProfileScreen()))),
          buildDrawerItem(Icons.task, 'สร้างเป้าหมาย', () => Navigator.push(context, MaterialPageRoute(builder: (context) => AddScreen()))),
          buildDrawerItem(Icons.calendar_today, 'รายการเป้าหมาย', () => Navigator.push(context, MaterialPageRoute(builder: (context) => SaveScreen()))),
          buildDrawerItem(Icons.calendar_month, 'ตารางงาน', () => Navigator.push(context, MaterialPageRoute(builder: (context) => CalendarScreen()))),
          buildDrawerItem(Icons.notifications, 'การแจ้งเตือน', () => Navigator.push(context, MaterialPageRoute(builder: (context) => WarnScreen()))),
          buildDrawerItem(Icons.exit_to_app, 'ออกจากระบบ', () => _signOut(context)),
        ],
      ),
    );
  }

  Widget buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(leading: Icon(icon, color: Colors.black54), title: Text(title), onTap: onTap);
  }

  void _signOut(BuildContext context) async {
    bool confirmLogout = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text("ยืนยันการออกจากระบบ"),
          content: Text("คุณแน่ใจหรือไม่ว่าต้องการออกจากระบบ?"),
          actions: [
            TextButton(child: Text("ยกเลิก"), onPressed: () => Navigator.of(context).pop(false)),
            TextButton(
              child: Text("ตกลง"),
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    if (confirmLogout == true) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen()));
    }
  }
}
