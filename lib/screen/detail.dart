import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

class DetailScreen extends StatelessWidget {
  final String goalId;

  DetailScreen({required this.goalId});

  String _generateQRCodeData(Map<String, dynamic> goal) {
    return '''
ชื่อเป้าหมาย: ${goal['title'] ?? 'N/A'}
หมวดหมู่: ${goal['category'] ?? 'N/A'}
วันที่เริ่ม: ${_formatDate(goal['startDate'])}
วันที่สิ้นสุด: ${_formatDate(goal['dueDate'])}
เวลาเริ่ม: ${_safeSubstring(goal['startTime'])}
เวลาสิ้นสุด: ${_safeSubstring(goal['endTime'])}
ประเภทเป้าหมาย: ${goal['goalType'] ?? 'N/A'}
ระดับความสำคัญ: ${goal['priorityLevel'] ?? 'N/A'}
ข้อความส่งเสริม: ${goal['encouragementMessage'] ?? 'N/A'}
สถานะ: ${goal['status'] ?? 'N/A'}
จำนวนดาว: ${goal['rating'] ?? 'N/A'}
''';
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'ไม่ระบุ';
    if (date is Timestamp) {
      return DateFormat('yyyy-MM-dd').format(date.toDate());
    } else if (date is String) {
      try {
        return DateFormat('yyyy-MM-dd').format(DateTime.parse(date));
      } catch (e) {
        return 'วันที่ไม่ถูกต้อง';
      }
    }
    return 'ไม่ระบุ';
  }

  String _safeSubstring(String? time) {
    return (time != null && time.length >= 5) ? time.substring(0, 5) : 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('รายละเอียดเป้าหมาย'),
        backgroundColor: Colors.blueAccent,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('goals').doc(goalId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('เกิดข้อผิดพลาด'));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('ไม่พบข้อมูล'));
          }

          final goal = snapshot.data!.data() as Map<String, dynamic>;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoTile('ชื่อเป้าหมาย', goal['title']),
                _buildInfoTile('หมวดหมู่', goal['category']),
                _buildInfoTile('วันที่เริ่ม', _formatDate(goal['startDate'])),
                _buildInfoTile('วันที่สิ้นสุด', _formatDate(goal['dueDate'])),
                _buildInfoTile('เวลาเริ่ม', _safeSubstring(goal['startTime'])),
                _buildInfoTile('เวลาสิ้นสุด', _safeSubstring(goal['endTime'])),
                _buildInfoTile('ประเภทเป้าหมาย', goal['goalType']),
                _buildInfoTile('ระดับความสำคัญ', goal['priorityLevel']),
                _buildInfoTile('ข้อความส่งเสริม', goal['encouragementMessage']),
                _buildInfoTile('สถานะ', goal['status']),
                _buildInfoTile('จำนวนดาว', goal['rating']),
                SizedBox(height: 20),
                if (goal['isPrivate'] == true)
                  Column(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.3),
                              spreadRadius: 3,
                              blurRadius: 5,
                              offset: Offset(0, 3), // changes position of shadow
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: QrImageView(
                            data: _generateQRCodeData(goal),
                            size: 200.0,
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'สแกน QR code เพื่อแชร์ข้อมูล',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.blueAccent,
                        ),
                      ),
                    ],
                  ),
                SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                      primary: Colors.blueAccent,
                    ),
                    child: Text(
                      'กลับ',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoTile(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueAccent),
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              value?.toString() ?? 'ไม่ระบุ',
              style: TextStyle(fontSize: 16, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }
}
