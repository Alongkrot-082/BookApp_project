import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../services/api_service.dart';

class BookingFormPage extends StatefulWidget {
  final Booking? editBooking;
  const BookingFormPage({super.key, this.editBooking});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final roomController = TextEditingController();
  DateTime? start;
  DateTime? end;
  bool isEdit = false;

  @override
  void initState() {
    super.initState();
    if (widget.editBooking != null) {
      isEdit = true;
      roomController.text = widget.editBooking!.roomName;
      start = widget.editBooking!.startTime;
      end = widget.editBooking!.endTime;
    }
  }

  void saveBooking() async {
    if (roomController.text.isEmpty || start == null || end == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("กรุณากรอกข้อมูลให้ครบ")));
      return;
    }

    bool ok;
    if (isEdit) {
      ok = await ApiService.updateBooking(
        widget.editBooking!.id,
        roomController.text,
        start!,
        end!,
      );
    } else {
      ok = await ApiService.createBooking(roomController.text, start!, end!);
    }

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEdit ? "แก้ไขสำเร็จ" : "เพิ่มสำเร็จ")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("เกิดข้อผิดพลาด")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white.withOpacity(0.9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A5298),
        title: Text(isEdit ? "แก้ไขการจอง" : "เพิ่มการจอง"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: roomController,
              decoration: InputDecoration(
                labelText: "ชื่อห้อง",
                prefixIcon: const Icon(Icons.meeting_room),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_month),
                    label: Text(
                      start == null
                          ? "วันเริ่ม"
                          : start!.toLocal().toString().split(' ')[0],
                    ),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: start ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) setState(() => start = date);
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      end == null
                          ? "วันสิ้นสุด"
                          : end!.toLocal().toString().split(' ')[0],
                    ),
                    onPressed: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: end ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (date != null) setState(() => end = date);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: Text(isEdit ? "บันทึกการแก้ไข" : "เพิ่มการจอง"),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 55),
                backgroundColor: const Color(0xFF2A5298),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: saveBooking,
            ),
          ],
        ),
      ),
    );
  }
}
