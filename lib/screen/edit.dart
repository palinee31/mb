import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:confetti/confetti.dart';

class EditScreen extends StatefulWidget {
  final String goalId;

  const EditScreen({super.key, required this.goalId});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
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
  String _goalStatus = "งานที่ต้องทำ"; // Default status
  final List<String> _categories = [
    "สุขภาพ",
    "การเงิน",
    "การศึกษา",
    "ครอบครัว",
    "งานอดิเรก",
    "อื่นๆ"
  ];
  final List<String> _statuses = [
    "งานที่ต้องทำ",
    "กำลังดำเนินการ",
    "เสร็จแล้ว"
  ];
  double _rating = 3.0; // Default rating
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _fetchGoalData();
    _confettiController = ConfettiController(duration: const Duration(seconds: 1));
  }

  void _fetchGoalData() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('goals')
          .doc(widget.goalId)
          .get();
      if (doc.exists) {
        var data = doc.data() as Map<String, dynamic>;
        print("Firestore Data: $data"); // Debugging
        setState(() {
          titleController.text = data['title'] ?? '';
          _selectedCategory = data['category'] ?? 'สุขภาพ';
          _goalType = data['goalType'] ?? 'ระยะสั้น';
          _priorityLevel = data['priorityLevel'] ?? 1;
          encouragementMessageController.text =
              data['encouragementMessage'] ?? '';
          rewardSystemController.text = data['rewardSystem'] ?? '';
          _isPrivate = data['isPrivate'] ?? false;
          _startDate = data['startDate'] != null
              ? DateTime.parse(data['startDate'])
              : null;
          _dueDate =
              data['dueDate'] != null ? DateTime.parse(data['dueDate']) : null;
          _startTime = _parseTime(data['startTime']);
          _endTime = _parseTime(data['endTime']);
          _rating = (data['rating'] != null)
              ? (data['rating'] as num).toDouble()
              : 3.0;

          if (data.containsKey('goalStatus') && data['goalStatus'] != null) {
            _goalStatus = data['goalStatus'];
          }
        });
      }
    } catch (e) {
      print("Error fetching goal data: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('เกิดข้อผิดพลาด: ${e.toString()}'),
            backgroundColor: Colors.red),
      );
    }
  }

  TimeOfDay? _parseTime(String? timeString) {
    if (timeString == null) return null;
    List<String> parts = timeString.split(':');
    if (parts.length == 2) {
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);
      return TimeOfDay(hour: hour, minute: minute);
    }
    return null;
  }

  void _submitData() async {
    if (titleController.text.isEmpty ||
        _startDate == null ||
        _dueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('กรุณากรอกข้อมูลให้ครบถ้วน!'),
            backgroundColor: Colors.red),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('goals')
          .doc(widget.goalId)
          .update({
        'title': titleController.text,
        'category': _selectedCategory,
        'startDate': _startDate!.toIso8601String(),
        'dueDate': _dueDate!.toIso8601String(),
        'startTime': _startTime != null
            ? '${_startTime!.hour}:${_startTime!.minute}'
            : null,
        'endTime':
            _endTime != null ? '${_endTime!.hour}:${_endTime!.minute}' : null,
        'goalType': _goalType,
        'priorityLevel': _priorityLevel,
        'encouragementMessage': encouragementMessageController.text,
        'rewardSystem': rewardSystemController.text,
        'isPrivate': _isPrivate,
        'rating': _rating,
        'goalStatus': _goalStatus,
      });

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('อัปเดตเป้าหมายเรียบร้อยแล้ว!'),
          backgroundColor: Colors.green));

      Future.delayed(Duration(seconds: 1), () {
        Navigator.of(context).pop();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('เกิดข้อผิดพลาด: ${e.toString()}'),
          backgroundColor: Colors.red));
    }
  }

  Widget _buildStatusIcon(String status) {
    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case 'เสร็จแล้ว':
        statusColor = Colors.green;
        statusIcon = Icons.favorite;
        break;
      case 'งานที่ต้องทำ':
        statusColor = Colors.yellow;
        statusIcon = Icons.access_time;
        break;
      case 'กำลังดำเนินการ':
        statusColor = Colors.blue;
        statusIcon = Icons.work;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help_outline;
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
        title: Text('แก้ไขเป้าหมาย', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        backgroundColor:  Color.fromARGB(255, 53, 142, 251),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTextField('ชื่อเป้าหมาย', titleController),
                  SizedBox(height: 16),
                  _buildDropdown('หมวดหมู่', _categories, _selectedCategory, (value) {
                    setState(() {
                      _selectedCategory = value!;
                    });
                  }),
                  SizedBox(height: 16),
                  _buildDropdown('ระดับความสำคัญ', ['1', '2', '3', '4', '5'], _priorityLevel.toString(), (value) {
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
                  _buildDropdown('ประเภทของเป้าหมาย', ['ระยะสั้น', 'ระยะยาว'], _goalType, (value) {
                    setState(() {
                      _goalType = value!;
                    });
                  }),
                  SizedBox(height: 16),
                  _buildSwitch('เป้าหมายส่วนตัว', _isPrivate, (value) {
                    setState(() {
                      _isPrivate = value!;
                    });
                  }),
                  if (_isPrivate)
                    Column(
                      children: [
                        QrImageView(data: _generateQRCodeData(), size: 200.0),
                        SizedBox(height: 16),
                        Text('สแกน QR code เพื่อแชร์ข้อมูล', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  SizedBox(height: 16),
                  _buildTextField('ข้อความส่งเสริม', encouragementMessageController, maxLines: 3),
                  SizedBox(height: 16),
                  _buildTextField('ระบบรางวัล', rewardSystemController, maxLines: 3),
                  SizedBox(height: 16),
                  _buildDropdown('สถานะเป้าหมาย', _statuses, _goalStatus, (value) {
                    setState(() {
                      _goalStatus = value!;
                    });
                  }),
                  SizedBox(height: 16),
                  _buildStatusIcon(_goalStatus),
                  SizedBox(height: 20),
                  if (_goalStatus == "เสร็จแล้ว")
                    Column(
                      children: [
                        RatingBar.builder(
                          initialRating: _rating,
                          minRating: 1,
                          direction: Axis.horizontal,
                          allowHalfRating: true,
                          itemCount: 5,
                          itemSize: 40,
                          itemBuilder: (context, index) => Icon(Icons.star, color: index < _rating ? Colors.amber : Colors.grey),
                          onRatingUpdate: (rating) {
                            setState(() {
                              _rating = rating;
                            });
                            _confettiController.play();  // Start confetti animation after rating
                          },
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  _buildSaveButton(),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              blastDirection: 3.14,  // Angle in radians
              gravity: 0.1,
            ),
          ),
        ],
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
ระบบรางวัล: ${rewardSystemController.text.isNotEmpty ? rewardSystemController.text : 'N/A'}
    ''';
  }

  Widget _buildTextField(String label, TextEditingController controller, {int maxLines = 1}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      maxLines: maxLines,
    );
  }

  Widget _buildDropdown(String label, List<String> items, String value, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(),
      ),
      items: items.map((item) {
        return DropdownMenuItem<String>(
          value: item,
          child: Text(item),
        );
      }).toList(),
    );
  }

  Widget _buildDatePicker(String label, DateTime? date, Function(DateTime?) onChanged) {
    return GestureDetector(
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2101),
        );
        onChanged(pickedDate);
      },
      child: AbsorbPointer(
        child: TextField(
          controller: TextEditingController(
              text: date != null ? DateFormat('yyyy-MM-dd').format(date) : ''),
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  Widget _buildTimePicker(String label, TimeOfDay? time, Function(TimeOfDay?) onChanged) {
    return GestureDetector(
      onTap: () async {
        TimeOfDay? pickedTime = await showTimePicker(
          context: context,
          initialTime: time ?? TimeOfDay.now(),
        );
        onChanged(pickedTime);
      },
      child: AbsorbPointer(
        child: TextField(
          controller: TextEditingController(
              text: time != null ? time.format(context) : ''),
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitch(String label, bool value, Function(bool?) onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _submitData,
      child: Text('อัปเดตข้อมูล'),
    );
  }
}
