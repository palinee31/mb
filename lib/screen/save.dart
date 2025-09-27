import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:project/screen/edit.dart';
import 'package:project/screen/detail.dart';

class SaveScreen extends StatefulWidget {
  const SaveScreen({super.key});

  @override
  State<SaveScreen> createState() => _SaveScreenState();
}

class _SaveScreenState extends State<SaveScreen> {
  // เพิ่มฟังก์ชัน fetchData
  Future<void> fetchData(String userId) async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance
          .collection('goals')
          .doc(userId)
          .collection('user_goals')
          .get();

      querySnapshot.docs.forEach((doc) {
        print(doc['goal']);
      });
    } catch (e) {
      print("Error fetching data: $e");
    }
  }

  @override
  void initState() {
    super.initState();

    // ดึงข้อมูลโดยใช้ fetchData เมื่อเริ่มต้น
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      fetchData(user.uid); // เรียกใช้ฟังก์ชัน fetchData
    } else {
      print('User not logged in');
    }
  }

  Future<void> _deleteGoal(String goalId) async {
    bool confirmDelete = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text("ยืนยันการลบ",
              style: TextStyle(fontWeight: FontWeight.bold)),
          content: Text("คุณแน่ใจหรือไม่ว่าต้องการลบเป้าหมายนี้?"),
          actions: [
            TextButton(
              child: Text("ยกเลิก", style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text("ตกลง", style: TextStyle(color: Colors.white)),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmDelete == true) {
      try {
        await FirebaseFirestore.instance
            .collection('goals')
            .doc(goalId)
            .delete();
      } catch (error) {
        print("Delete Failed: $error");
      }
    }
  }

  Widget _buildStatusIcon(String status) {
    Map<String, dynamic> statusData = {
      'เสร็จแล้ว': {'color': Colors.green, 'icon': Icons.check_circle},
      'งานที่ต้องทำ': {'color': Colors.orange, 'icon': Icons.schedule},
      'กำลังดำเนินการ': {'color': Colors.blue, 'icon': Icons.work},
    };
    var selected = statusData[status] ??
        {'color': Colors.grey, 'icon': Icons.help_outline};
    return Icon(selected['icon'], color: selected['color']);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ข้อมูลเป้าหมาย',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('goals').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text('เกิดข้อผิดพลาด',
                    style: TextStyle(color: Colors.red)));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
                child: Text('ไม่มีข้อมูล',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)));
          }

          final goals = snapshot.data!.docs;

          return ListView.builder(
            padding: EdgeInsets.all(10),
            itemCount: goals.length,
            itemBuilder: (context, index) {
              final goal = goals[index].data() as Map<String, dynamic>;
              String goalStatus = goal['goalStatus'] ?? 'งานที่ต้องทำ';
              return Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                elevation: 6,
                color: Colors.white,
                margin: EdgeInsets.symmetric(vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue[50]!, Colors.blue[100]!],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.all(15.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(goal['title'] ?? 'ไม่ระบุชื่อเป้าหมาย',
                                style: TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.bold)),
                          ),
                          _buildStatusIcon(goalStatus),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'หมวดหมู่: ${goal['category'] ?? 'ไม่ระบุหมวดหมู่'}',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                      SizedBox(height: 8),
                      Text(
                        goal['startDate'] != null && goal['startDate'] != ''
                            ? 'เริ่มต้น: ${DateFormat('yyyy-MM-dd').format(DateTime.parse(goal['startDate']))}'
                            : 'ไม่ระบุวันที่เริ่มต้น',
                        style: TextStyle(color: Colors.blueGrey),
                      ),
                      SizedBox(height: 12),
                      Divider(color: Colors.grey[300]),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      EditScreen(goalId: goals[index].id),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.visibility, color: Colors.green),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      DetailScreen(goalId: goals[index].id),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteGoal(goals[index].id),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
