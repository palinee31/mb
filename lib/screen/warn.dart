import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyCgFbI1knDNRtYE0a05nZd755HgQkTWssU",
      authDomain: "project-79330.firebaseapp.com",
      projectId: "project-79330",
      storageBucket: "project-79330.appspot.com",
      messagingSenderId: "459168539094",
      appId: "1:459168539094:web:68e84abc123456789def",
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: WarnScreen(),
    );
  }
}

class WarnScreen extends StatefulWidget {
  const WarnScreen({super.key});

  @override
  State<WarnScreen> createState() => _WarnScreenState();
}

class _WarnScreenState extends State<WarnScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เตือนการทำงานที่ครบกำหนด'),
        backgroundColor: Colors.blue,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('goals').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('ไม่มีงานที่ครบกำหนดหรือเตือนล่วงหน้า'));
          }

          var tasks = snapshot.data!.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .where((data) {
                // ตรวจสอบว่า dueDate ไม่เป็น null และสามารถแปลงได้เป็น DateTime
                if (data['dueDate'] != null && data['status'] != 'เสร็จแล้ว') {
                  DateTime dueDate = DateTime.parse(data['dueDate']);
                  // กำหนดเงื่อนไขสำหรับ dueTasks (ครบกำหนดวันนี้) และ upcomingTasks (ครบกำหนดใน 2 วัน)
                  if (DateTime.now().difference(dueDate).inDays == 0) {
                    data['type'] = 'due'; // หมายถึงครบกำหนดวันนี้
                  } else if (DateTime.now().add(Duration(days: 2)).difference(dueDate).inDays == 0) {
                    data['type'] = 'upcoming'; // หมายถึงครบกำหนดใน 2 วัน
                  }
                  return true;
                }
                return false;  // หากไม่มี dueDate หรือสถานะเป็น "เสร็จแล้ว" ให้ข้าม
              }).toList();

          // เรียงลำดับ tasks ตาม type ('due' มาก่อน 'upcoming')
          tasks.sort((a, b) {
            if (a['type'] == 'due' && b['type'] == 'upcoming') return -1;
            if (a['type'] == 'upcoming' && b['type'] == 'due') return 1;
            return 0;
          });

          if (tasks.isEmpty) {
            return const Center(child: Text('ไม่มีงานที่ครบกำหนดหรือเตือนล่วงหน้า'));
          }

          return ListView(
            children: [
              ...tasks.map((task) {
                return ListTile(
                  title: Text(task['title']),
                  subtitle: Text(
                    task['type'] == 'due'
                        ? 'ครบกำหนด: ${DateFormat('yyyy-MM-dd').format(DateTime.parse(task['dueDate']))}'
                        : 'ครบกำหนดใน 2 วัน: ${DateFormat('yyyy-MM-dd').format(DateTime.parse(task['dueDate']))}',
                  ),
                  trailing: Icon(
                    task['type'] == 'due' ? Icons.warning : Icons.access_alarm,
                    color: task['type'] == 'due' ? Colors.red : Colors.orange,
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(task['type'] == 'due' ? 'เตือน!' : 'เตือนล่วงหน้า!'),
                        content: Text('งาน "${task['title']}" ${task['type'] == 'due' ? 'ครบกำหนดวันนี้' : 'ครบกำหนดในอีก 2 วัน'}'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('ยกเลิก'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('ดำเนินการ'),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }).toList(),
            ],
          );
        },
      ),
    );
  }
}
