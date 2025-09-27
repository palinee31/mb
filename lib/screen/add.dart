import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart'; // Import the rating bar package
import 'package:confetti/confetti.dart'; //

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  // Existing variables
  final TextEditingController titleController = TextEditingController();
  final TextEditingController encouragementMessageController =
      TextEditingController();
  final TextEditingController rewardSystemController = TextEditingController();
  DateTime? _startDate;
  DateTime? _dueDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  String _goalType = 'ระยะสั้น';
  List<String> _milestones = [];
  bool _isPrivate = false;
  int _priorityLevel = 1;
  String _selectedCategory = "สุขภาพ";
  String _goalStatus = 'งานที่ต้องทำ'; // Add the status variable
  double _rating = 0; // Rating variable
  final ConfettiController _confettiController =
      ConfettiController(duration: const Duration(seconds: 1));

  final List<String> _categories = [
    "สุขภาพ",
    "การเงิน",
    "การศึกษา",
    "ครอบครัว",
    "งานอดิเรก",
    "อื่นๆ"
  ];

  final List<String> _statuses = [
    "งานที่ต้องทำ", // To-Do
    "กำลังดำเนินการ", // In Progress
    "เสร็จแล้ว" // Completed
  ];

 void _submitData() async {
  if (titleController.text.isEmpty || _startDate == null || _dueDate == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('กรุณากรอกข้อมูลให้ครบถ้วน!'),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  // เช็คว่าผู้ใช้ล็อกอินหรือยัง
  User? user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('No user is signed in.'),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }
Future<void> addData(String userId, String goal) async {
  try {
    await FirebaseFirestore.instance.collection('goals').doc(userId).collection('user_goals').add({
      'goal': goal,
      'timestamp': FieldValue.serverTimestamp(),
    });
    print('Goal saved successfully!');
  } catch (e) {
    print("Error adding data: $e");
  }
}

  // ฟังก์ชัน addData ถูกเรียกเฉพาะเมื่อผู้ใช้ล็อกอินแล้ว
  try {
    await addData(user.uid, titleController.text);

    // บันทึกข้อมูลเป้าหมายใน Firestore
    DocumentReference docRef = await FirebaseFirestore.instance.collection('goals').add({
      'title': titleController.text,
      'category': _selectedCategory,
      'startDate': _startDate!.toIso8601String(),
      'dueDate': _dueDate!.toIso8601String(),
      'startTime': _startTime != null ? '${_startTime!.hour}:${_startTime!.minute}' : null,
      'endTime': _endTime != null ? '${_endTime!.hour}:${_endTime!.minute}' : null,
      'goalType': _goalType,
      'milestones': _milestones,
      'priorityLevel': _priorityLevel,
      'encouragementMessage': encouragementMessageController.text,
      'rewardSystem': rewardSystemController.text,
      'isPrivate': _isPrivate,
      'status': _goalStatus,
      'rating': _rating,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('บันทึกเป้าหมายเรียบร้อยแล้ว!'),
        backgroundColor: Colors.black,
      ),
    );

    Future.delayed(Duration(seconds: 1), () {
      Navigator.of(context).pop();
    });
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('เกิดข้อผิดพลาด: ${e.toString()}'),
        backgroundColor: Colors.red,
      ),
    );
  }
}



  // Add the function to build the status icon
  Widget _buildStatusIcon(String status) {
    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case 'เสร็จแล้ว':
        statusColor = Colors.green;
        statusIcon = Icons.favorite; // สัญลักษณ์รักสีเขียว
        break;
      case 'งานที่ต้องทำ':
        statusColor = Colors.yellow;
        statusIcon = Icons.access_time; // สัญลักษณ์นาฬิกาสีเหลือง
        break;
      case 'กำลังดำเนินการ':
        statusColor = Colors.blue;
        statusIcon = Icons.work; // สัญลักษณ์การทำงานสีน้ำเงิน
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help_outline; // สัญลักษณ์คำถามสีเทา
        break;
    }

    return Row(
      children: [
        Icon(statusIcon, color: statusColor),
        SizedBox(width: 8),
        Text(status, style: TextStyle(color: statusColor, fontSize: 16)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('สร้างเป้าหมาย',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        backgroundColor: Color.fromARGB(255, 53, 142, 251),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField('ชื่อเป้าหมาย', titleController),
              SizedBox(height: 16),
              _buildDropdown('หมวดหมู่', _categories, _selectedCategory,
                  (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              }),
              SizedBox(height: 16),
              _buildDropdown('ระดับความสำคัญ', ['1', '2', '3', '4', '5'],
                  _priorityLevel.toString(), (value) {
                setState(() {
                  _priorityLevel = int.parse(value!);
                });
              }),
              SizedBox(height: 16),
              _buildDatePicker('วันที่เริ่ม', _startDate, (pickedDate) {
                setState(() {
                  _startDate = pickedDate;
                });
              }),
              SizedBox(height: 16),
              _buildTimePicker('เวลาเริ่ม', _startTime, (pickedTime) {
                setState(() {
                  _startTime = pickedTime;
                });
              }),
              SizedBox(height: 16),
              _buildTimePicker('เวลาสิ้นสุด', _endTime, (pickedTime) {
                setState(() {
                  _endTime = pickedTime;
                });
              }),
              SizedBox(height: 16),
              _buildDatePicker('วันที่สิ้นสุด', _dueDate, (pickedDate) {
                setState(() {
                  _dueDate = pickedDate;
                });
              }),
              SizedBox(height: 16),
              _buildDropdown(
                  'ประเภทของเป้าหมาย', ['ระยะสั้น', 'ระยะยาว'], _goalType,
                  (value) {
                setState(() {
                  _goalType = value!;
                });
              }),
              SizedBox(height: 16),
              _buildSwitch('เป้าหมายส่วนตัว', _isPrivate, (value) {
                setState(() {
                  _isPrivate = value;
                });
              }),
              if (_isPrivate)
                Column(
                  children: [
                    QrImageView(
                      data: _generateQRCodeData(),
                      size: 200.0,
                    ),
                    SizedBox(height: 16),
                    Text('สแกน QR code เพื่อแชร์ข้อมูล',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
              SizedBox(height: 16),
              _buildTextField('ข้อความส่งเสริม', encouragementMessageController,
                  maxLines: 3),
              SizedBox(height: 16),
              _buildTextField('ระบบรางวัล', rewardSystemController,
                  maxLines: 3),
              SizedBox(height: 16),
              _buildDropdown('สถานะของเป้าหมาย', _statuses, _goalStatus,
                  (value) {
                setState(() {
                  _goalStatus = value!;
                });
              }),
              SizedBox(height: 16),
              // Call the function to build the status icon based on current goal status
              _buildStatusIcon(_goalStatus),
              SizedBox(height: 20),

              // Show the RatingBar when the status is "เสร็จแล้ว"
              if (_goalStatus == 'เสร็จแล้ว') ...[
                Text('ให้คะแนนเป้าหมายนี้:',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                RatingBar.builder(
                  initialRating: _rating,
                  minRating: 1,
                  itemSize: 30,
                  itemCount: 5,
                  direction: Axis.horizontal,
                  itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                  itemBuilder: (context, _) => Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (rating) {
                    setState(() {
                      _rating = rating;
                    });

                    // Start confetti after rating
                    _confettiController.play();
                  },
                ),
              ],

              // Display confetti when status is "เสร็จแล้ว"
              if (_goalStatus == 'เสร็จแล้ว') ...[
                ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirectionality:
                      BlastDirectionality.explosive, // Confetti direction
                  numberOfParticles: 30, // Number of confetti pieces
                  gravity: 0.1, // Gravity strength
                ),
              ],

              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitData,
                child: Text('บันทึกเป้าหมาย'),
                style: ElevatedButton.styleFrom(
                    primary: Color.fromARGB(255, 53, 142, 251)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQRCode() {
    String qrData = _generateQRCodeData();
    return Center(
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(
              data: qrData,
              size: 200.0,
              backgroundColor: Colors.white,
              version: QrVersions.auto,
              errorCorrectionLevel: QrErrorCorrectLevel.H,
            ),
            SizedBox(height: 10),
            Text(
              'สแกน QR เพื่อดูข้อมูล',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  String _generateQRCodeData() {
    return '''
ชื่อเป้าหมาย: ${titleController.text.isNotEmpty ? titleController.text : 'N/A'}
หมวดหมู่: $_selectedCategory
วันที่เริ่ม: ${_startDate != null ? DateFormat('yyyy-MM-dd').format(_startDate!) : 'N/A'}
วันที่สิ้นสุด: ${_dueDate != null ? DateFormat('yyyy-MM-dd').format(_dueDate!) : 'N/A'}
เวลาเริ่ม: ${_startTime != null ? '${_startTime!.hour}:${_startTime!.minute}' : 'N/A'}
เวลาสิ้นสุด: ${_endTime != null ? '${_endTime!.hour}:${_endTime!.minute}' : 'N/A'}
ประเภทเป้าหมาย: $_goalType
ระดับความสำคัญ: $_priorityLevel
ข้อความส่งเสริม: ${encouragementMessageController.text.isNotEmpty ? encouragementMessageController.text : 'N/A'}
สถานะ: $_goalStatus
จำนวนดาว: $_rating
''';
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration:
          InputDecoration(labelText: label, border: OutlineInputBorder()),
    );
  }

  Widget _buildDropdown(String label, List<String> options, String value,
      Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      items: options
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      decoration:
          InputDecoration(labelText: label, border: OutlineInputBorder()),
    );
  }

  Widget _buildDatePicker(
      String label, DateTime? selectedDate, Function(DateTime?) onChanged) {
    return ListTile(
      title: Text(selectedDate == null
          ? label
          : DateFormat('yyyy-MM-dd').format(selectedDate)),
      trailing: Icon(Icons.calendar_today),
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        );
        if (pickedDate != null) {
          onChanged(pickedDate);
        }
      },
    );
  }

  Widget _buildTimePicker(
      String label, TimeOfDay? selectedTime, Function(TimeOfDay?) onChanged) {
    return ListTile(
      title: Text(selectedTime == null ? label : selectedTime.format(context)),
      trailing: Icon(Icons.access_time),
      onTap: () async {
        TimeOfDay? pickedTime = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        );
        if (pickedTime != null) {
          onChanged(pickedTime);
        }
      },
    );
  }

  Widget _buildSwitch(String label, bool value, Function(bool) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}
