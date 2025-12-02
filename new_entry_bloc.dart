// new_entry_bloc.dart
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';
import '../../models/medicine_type.dart';
import '../../models/errors.dart';

class NewEntryBloc {
  // Streams with default values
  final selectedMedicineType = BehaviorSubject<MedicineType>.seeded(MedicineType.None);
  final selectedInterval = BehaviorSubject<int>.seeded(0);
  final selectedStartTime = BehaviorSubject<TimeOfDay?>.seeded(null);

  // Error stream
  final errorState = BehaviorSubject<EntryError?>.seeded(null);

  // Update methods
  void updateSelectedMedicine(MedicineType type) => selectedMedicineType.add(type);
  void updateInterval(int interval) => selectedInterval.add(interval);
  void updateStartTime(TimeOfDay time) => selectedStartTime.add(time);

  // Simulated Add Medicine logic (replace with DB logic)
  Future<void> addMedicine(
      BuildContext context,
      int dosage, {
        required String name,
        required MedicineType type,
        required int interval,
        required TimeOfDay startTime,
      }) async {
    try {
      // Replace with your database or shared preferences logic
      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      errorState.add(EntryError.nameDuplicate);
    }
  }

  // Dispose all streams
  void dispose() {
    selectedMedicineType.close();
    selectedInterval.close();
    selectedStartTime.close();
    errorState.close();
  }
}
