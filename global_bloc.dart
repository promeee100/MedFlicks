import 'dart:convert';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/medicine.dart';
import 'notification_helper.dart';

class GlobalBloc {
  final BehaviorSubject<List<Medicine>> _medicineList$ =
  BehaviorSubject<List<Medicine>>.seeded([]);
  BehaviorSubject<List<Medicine>> get medicineList$ => _medicineList$;

  GlobalBloc() {
    _loadMedicines();
  }

  // Add new medicine
  Future<void> addMedicine(Medicine newMedicine) async {
    List<Medicine> currentList = List.from(_medicineList$.value);
    currentList.add(newMedicine);

    // Schedule notifications
    await _scheduleNotifications(newMedicine);

    _medicineList$.add(currentList);
    await _saveToPrefs(currentList);
  }

  // Remove medicine
  Future<void> removeMedicine(Medicine medicine) async {
    List<Medicine> currentList = List.from(_medicineList$.value);
    currentList.removeWhere((m) => m.medicineName == medicine.medicineName);

    // Cancel notifications
    if (medicine.notificationIDs != null) {
      for (var idStr in medicine.notificationIDs!) {
        final id = int.tryParse(idStr);
        if (id != null) {
          await NotificationHelper.flutterLocalNotificationsPlugin.cancel(id);
        }
      }
    }

    _medicineList$.add(currentList);
    await _saveToPrefs(currentList);
  }

  // Schedule notifications for a medicine
  Future<void> _scheduleNotifications(Medicine med) async {
    if (med.interval == null || med.startTime == null) return;

    DateTime start = DateTime.parse(med.startTime!);
    int totalPerDay = (24 / med.interval!).floor();
    med.notificationIDs = [];

    for (int i = 0; i < totalPerDay; i++) {
      int id = DateTime.now().millisecondsSinceEpoch + i;
      med.notificationIDs!.add(id.toString());

      await NotificationHelper.scheduleNotification(
        id: id,
        title: "Time to take ${med.medicineName}",
        body: "Dosage: ${med.dosage}",
        scheduledTime: start.add(Duration(hours: med.interval! * i)),
      );
    }
  }

  // Load medicines from SharedPreferences
  Future<void> _loadMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList('medicines');
    if (jsonList != null) {
      final medicines =
      jsonList.map((s) => Medicine.fromJson(jsonDecode(s))).toList();
      _medicineList$.add(medicines);
    }
  }

  // Save medicines to SharedPreferences
  Future<void> _saveToPrefs(List<Medicine> meds) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = meds.map((m) => jsonEncode(m.toJson())).toList();
    await prefs.setStringList('medicines', jsonList);
  }

  void dispose() {
    _medicineList$.close();
  }
}
