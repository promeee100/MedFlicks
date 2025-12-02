
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../models/medicine_type.dart';
import '../../models/errors.dart';
import '../../constants.dart';
import 'new_entry_bloc.dart';

class NewEntryPage extends StatefulWidget {
const NewEntryPage({Key? key}) : super(key: key);

@override
State<NewEntryPage> createState() => _NewEntryPageState();
}

class _NewEntryPageState extends State<NewEntryPage> {
late TextEditingController nameController;
late TextEditingController dosageController;
late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;
late NewEntryBloc _newEntryBloc;

@override
void initState() {
super.initState();
tzdata.initializeTimeZones();
nameController = TextEditingController();
dosageController = TextEditingController();
flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
_newEntryBloc = NewEntryBloc();
initializeNotifications();
initializeErrorListen();
}

@override
void dispose() {
nameController.dispose();
dosageController.dispose();
_newEntryBloc.dispose();
super.dispose();
}

void initializeErrorListen() {
_newEntryBloc.errorState.listen((EntryError? error) {
if (error == null) return;
displayError(error);
});
}

void displayError(EntryError error) {
final scaffold = ScaffoldMessenger.of(context);
String message = '';
switch (error) {
case EntryError.nameNull:
message = "Please enter the medicine's name";
break;
case EntryError.nameDuplicate:
message = "Medicine name already exists";
break;
case EntryError.dosage:
message = "Please enter the dosage required";
break;
case EntryError.interval:
message = "Please select the reminder's interval";
break;
case EntryError.startTime:
message = "Please select the reminder's starting time";
break;
default:
message = "Unknown error";
break;
}
scaffold.showSnackBar(SnackBar(content: Text(message)));
}

Future<void> initializeNotifications() async {
var androidSettings = const AndroidInitializationSettings('@mipmap/ic_launcher');
var iosSettings = const DarwinInitializationSettings();
var initSettings = InitializationSettings(android: androidSettings, iOS: iosSettings);
await flutterLocalNotificationsPlugin.initialize(initSettings);
}

@override
Widget build(BuildContext context) {
return Provider<NewEntryBloc>.value(
value: _newEntryBloc,
child: Scaffold(
backgroundColor: Colors.blueGrey,
appBar: AppBar(
title: const Text('Add Your Medication'),
backgroundColor: kPrimaryColor,
centerTitle: true,
elevation: 0,
),
body: SingleChildScrollView(
padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const PanelTitle(title: 'Medication Name', isRequired: true),
Card(
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
elevation: 4,
shadowColor: kPrimaryColor.withAlpha((0.2 * 255).round()),
child: Padding(
padding: EdgeInsets.symmetric(horizontal: 4.w),
child: TextFormField(
controller: nameController,
maxLength: 18,
textCapitalization: TextCapitalization.words,
decoration: const InputDecoration(
border: InputBorder.none,
counterText: "",
hintText: 'Enter medicine name',
),
style: Theme.of(context).textTheme.titleMedium!.copyWith(color: kOtherColor),
),
),
),
SizedBox(height: 2.h),
const PanelTitle(title: 'Dosage (mg/ml)', isRequired: false),
Card(
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
elevation: 4,
shadowColor: kPrimaryColor.withAlpha((0.2 * 255).round()),
child: Padding(
padding: EdgeInsets.symmetric(horizontal: 4.w),
child: TextFormField(
controller: dosageController,
maxLength: 18,
keyboardType: TextInputType.number,
decoration: const InputDecoration(
border: InputBorder.none,
counterText: "",
hintText: 'Enter dosage',
),
style: Theme.of(context).textTheme.titleMedium!.copyWith(color: kOtherColor),
),
),
),
SizedBox(height: 2.h),
const PanelTitle(title: 'Medicine Type', isRequired: false),
Padding(
padding: EdgeInsets.symmetric(vertical: 1.h),
child: StreamBuilder<MedicineType>(
stream: _newEntryBloc.selectedMedicineType,
builder: (context, snapshot) {
final selectedType = snapshot.data ?? MedicineType.None;
return Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
MedicineTypeColumn(
medicineType: MedicineType.Bottle,
name: 'Syrup',
iconValue: 'assets/icons/bottle.svg',
isSelected: selectedType == MedicineType.Bottle),
MedicineTypeColumn(
medicineType: MedicineType.Pill,
name: 'Capsule',
iconValue: 'assets/icons/pill.svg',
isSelected: selectedType == MedicineType.Pill),
MedicineTypeColumn(
medicineType: MedicineType.Syringe,
name: 'Syringe',
iconValue: 'assets/icons/syringe.svg',
isSelected: selectedType == MedicineType.Syringe),
MedicineTypeColumn(
medicineType: MedicineType.Tablet,
name: 'Tablet',
iconValue: 'assets/icons/tablet.svg',
isSelected: selectedType == MedicineType.Tablet),
],
);
},
),
),
SizedBox(height: 2.h),
const PanelTitle(title: 'Interval Selection', isRequired: true),
const IntervalSelection(),
SizedBox(height: 2.h),
const PanelTitle(title: 'Starting Time', isRequired: true),
const SelectTime(),
SizedBox(height: 4.h),
Center(
child: SizedBox(
width: 80.w,
height: 7.h,
child: ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: kPrimaryColor,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
elevation: 6,
shadowColor: kPrimaryColor.withAlpha((0.3 * 255).round()),
),
onPressed: () async {
final scaffold = ScaffoldMessenger.of(context);

final name = nameController.text.trim();
final dosage = int.tryParse(dosageController.text.trim()) ?? 0;
final medicineType = _newEntryBloc.selectedMedicineType.value;
final interval = _newEntryBloc.selectedInterval.value;
final startTime = _newEntryBloc.selectedStartTime.value;

if (name.isEmpty) {
scaffold.showSnackBar(const SnackBar(content: Text("Please enter the medicine's name")));
return;
}
if (dosage <= 0) {
scaffold.showSnackBar(const SnackBar(content: Text("Please enter a valid dosage")));
return;
}
if (interval == 0) {
scaffold.showSnackBar(const SnackBar(content: Text("Please select the reminder's interval")));
return;
}
if (startTime == null) {
scaffold.showSnackBar(const SnackBar(content: Text("Please select the starting time")));
return;
}

try {
await _newEntryBloc.addMedicine(
context,
dosage,
name: name,
type: medicineType,
interval: interval,
startTime: startTime,
);

if (!mounted) return;
scaffold.showSnackBar(const SnackBar(content: Text('Medicine added successfully!')));
Navigator.pop(context);
} catch (e) {
scaffold.showSnackBar(SnackBar(content: Text('Failed to add medicine: $e')));
}
},
child: Text('Confirm', style: Theme.of(context).textTheme.titleLarge!.copyWith(color: kScaffoldColor)),
),
),
),
SizedBox(height: 3.h),
],
),
),
),
);
}
}

// -------------------- PanelTitle --------------------
class PanelTitle extends StatelessWidget {
const PanelTitle({Key? key, required this.title, required this.isRequired}) : super(key: key);
final String title;
final bool isRequired;

@override
Widget build(BuildContext context) {
return Padding(
padding: EdgeInsets.only(top: 2.h, bottom: 1.h),
child: Text.rich(
TextSpan(
children: [
TextSpan(text: title, style: Theme.of(context).textTheme.labelMedium),
TextSpan(text: isRequired ? " *" : "", style: Theme.of(context).textTheme.labelMedium!.copyWith(color: kPrimaryColor)),
],
),
),
);
}
}

// -------------------- MedicineTypeColumn --------------------
class MedicineTypeColumn extends StatelessWidget {
const MedicineTypeColumn({Key? key, required this.medicineType, required this.name, required this.iconValue, required this.isSelected}) : super(key: key);
final MedicineType medicineType;
final String name;
final String iconValue;
final bool isSelected;

@override
Widget build(BuildContext context) {
final NewEntryBloc bloc = Provider.of<NewEntryBloc>(context);
return GestureDetector(
onTap: () => bloc.updateSelectedMedicine(medicineType),
child: Container(
width: 20.w,
padding: EdgeInsets.symmetric(vertical: 1.h),
decoration: BoxDecoration(color: isSelected ? kPrimaryColor : kScaffoldColor, borderRadius: BorderRadius.circular(15)),
child: Column(
children: [
SvgPicture.asset(iconValue, height: 7.h, colorFilter: ColorFilter.mode(isSelected ? kScaffoldColor : kPrimaryColor, BlendMode.srcIn)),
SizedBox(height: 1.h),
Text(name, style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: isSelected ? kScaffoldColor : kPrimaryColor, fontWeight: FontWeight.bold)),
],
),
),
);
}
}

// -------------------- IntervalSelection --------------------
class IntervalSelection extends StatelessWidget {
  const IntervalSelection({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bloc = Provider.of<NewEntryBloc>(context);
    final intervals = [2, 4, 6, 8, 12, 24];

    return StreamBuilder<int>(
      stream: bloc.selectedInterval,
      initialData: bloc.selectedInterval.value,
      builder: (context, snapshot) {
        final selected = snapshot.data ?? 0;
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 1.h),
          child: Wrap(
            spacing: 4.w,
            runSpacing: 2.h,
            children: intervals.map((interval) {
              final isSelected = selected == interval;
              return GestureDetector(
                onTap: () => bloc.updateInterval(interval),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 4.w),
                  decoration: BoxDecoration(
                      color: isSelected ? kPrimaryColor : kScaffoldColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kPrimaryColor)),
                  child: Text('$interval hours',
                      style: TextStyle(
                          color: isSelected ? kScaffoldColor : kPrimaryColor,
                          fontWeight: FontWeight.bold)),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}

// -------------------- SelectTime --------------------
class SelectTime extends StatelessWidget {
  const SelectTime({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final NewEntryBloc bloc = Provider.of(context);

    return StreamBuilder<TimeOfDay?>(
      stream: bloc.selectedStartTime,
      initialData: bloc.selectedStartTime.value,
      builder: (context, snapshot) {
        final selectedTime = snapshot.data;

        return GestureDetector(
          onTap: () async {
            TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: selectedTime ?? TimeOfDay.now(),
            );
            if (picked != null) bloc.updateStartTime(picked);
          },
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 4,
            shadowColor: kPrimaryColor.withAlpha((0.2 * 255).round()),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedTime != null ? selectedTime.format(context) : 'Select starting time',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(color: kOtherColor),
                  ),
                  const Icon(Icons.access_time, color: kPrimaryColor),
                ],
              ),
            ),
          ),
        );
      },
    );

  }
}