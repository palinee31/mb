import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarScreen extends StatefulWidget {
  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  Map<DateTime, List<Map<String, dynamic>>> _events = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadEvents();
  }

  void _loadEvents() async {
    try {
      FirebaseFirestore.instance
          .collection('goals')
          .snapshots()
          .listen((snapshot) {
        Map<DateTime, List<Map<String, dynamic>>> tempEvents = {};

        for (var doc in snapshot.docs) {
          var data = doc.data();
          if (data.containsKey('startDate')) {
            DateTime startDate = _parseDate(data['startDate']);
            DateTime onlyDate = DateTime(
                startDate.year, startDate.month, startDate.day, 0, 0, 0);

            if (!tempEvents.containsKey(onlyDate)) {
              tempEvents[onlyDate] = [];
            }
            tempEvents[onlyDate]!.add({...data, 'startDate': startDate});
          }
        }

        setState(() {
          _events = tempEvents;
          _isLoading = false;
        });
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = "เกิดข้อผิดพลาดในการโหลดข้อมูล";
      });
    }
  }

  DateTime _parseDate(dynamic date) {
    try {
      if (date is Timestamp) return date.toDate();
      if (date is String) return DateTime.parse(date);
    } catch (e) {}
    return DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> selectedEvents = _events[DateTime(
            _selectedDay.year,
            _selectedDay.month,
            _selectedDay.day,
            0,
            0,
            0)] ??
        [];

    return Scaffold(
      appBar: AppBar(
        title: Text("📅 ปฏิทินงาน"),
        backgroundColor: Colors.blue, // เปลี่ยนสีแถบบนเป็นสีน้ำเงิน
      ),
      backgroundColor: Color.fromARGB(255, 255, 255, 255),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Text(_errorMessage!,
                      style: TextStyle(color: Colors.red, fontSize: 18)))
              : Column(
                  children: [
                    TableCalendar(
                      firstDay: DateTime(2020),
                      lastDay: DateTime(2100),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) =>
                          isSameDay(_selectedDay, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                      },
                      eventLoader: (day) =>
                          _events[DateTime(
                              day.year, day.month, day.day, 0, 0, 0)] ??
                          [],
                    ),
                    SizedBox(height: 16),
                    Expanded(
                      child: selectedEvents.isNotEmpty
                          ? ListView.builder(
                              itemCount: selectedEvents.length,
                              itemBuilder: (context, index) {
                                final task = selectedEvents[index];
                                return Card(
                                  margin: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  child: ListTile(
                                    title: Text(
                                        task['title'] ?? "ไม่มีชื่อเป้าหมาย",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    subtitle: Text(task.containsKey('startDate')
                                        ? "📅 เริ่ม: ${DateFormat('dd MMM yyyy').format(task['startDate'])}"
                                        : "📅 ไม่มีวันที่กำหนด"),
                                    leading:
                                        Icon(Icons.event, color: Colors.blue),
                                  ),
                                );
                              },
                            )
                          : Center(
                              child: Text("วันนี้ไม่มีงานที่กำหนดไว้",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500))),
                    ),
                  ],
                ),
    );
  }
}
