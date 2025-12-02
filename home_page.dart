
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:medicine_reminder/pages/medicine_list/medicine_list.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import '../../constants.dart';
import '../../global_bloc.dart';
import '../../models/medicine.dart';
import 'auth/login_screen.dart';
import 'bmi_calculator.dart';
import 'medicine_details/medicine_details.dart';
import 'new_entry/new_entry_page.dart';

class HomePage extends StatefulWidget {
const HomePage({Key? key}) : super(key: key);

@override
State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
@override
Widget build(BuildContext context) {
return Scaffold(
drawer: _buildDrawer(context),
appBar: AppBar(
backgroundColor: kPrimaryColor,
title: const Text("MedFlicks"),
),
body: Container(
decoration: BoxDecoration(
gradient: LinearGradient(
colors: [Colors.deepPurple.shade300, Colors.blue.shade300],
begin: Alignment.topLeft,
end: Alignment.bottomRight,
),
),
padding: EdgeInsets.all(3.w),
child: Column(
children:  [
const TopContainer(),
SizedBox(height: 2.h),
const Expanded(child: BottomContainer()),
],
),
),
floatingActionButton: FloatingActionButton(
backgroundColor: kPrimaryColor,
onPressed: () {
Navigator.push(
context,
MaterialPageRoute(builder: (context) => const NewEntryPage()),
);
},
child: const Icon(Icons.add_outlined, size: 30),
),
);
}

Drawer _buildDrawer(BuildContext context) {
return Drawer(
child: ListView(
padding: EdgeInsets.zero,
children: <Widget>[
DrawerHeader(
decoration: const BoxDecoration(color: kPrimaryColor),
child: Text(
'MedFlicks',
style: TextStyle(color: Colors.white, fontSize: 24.sp),
),
),
_drawerItem(Icons.home, 'Home', () {
Navigator.pop(context); // Close drawer
}),
_drawerItem(Icons.health_and_safety, 'BMI Calculator', () {
Navigator.pop(context);
Navigator.of(context).push(
MaterialPageRoute(builder: (context) => BMICalculatorScreen()),
);
}),
_drawerItem(Icons.medication_outlined, 'Medicine List', () {
Navigator.pop(context);
Navigator.of(context).push(
MaterialPageRoute(builder: (context) => const MedicineListPage()),
);
}),
_drawerItem(Icons.logout, 'Sign Out', () async {
Navigator.pop(context);
await FirebaseAuth.instance.signOut();
if (!context.mounted) return;
Navigator.of(context).pushReplacement(
MaterialPageRoute(builder: (context) => LoginScreen()),
);
}),
],
),
);
}

ListTile _drawerItem(IconData icon, String title, VoidCallback onTap) {
return ListTile(
leading: Icon(icon),
title: Text(title),
onTap: onTap,
);
}
}

// -------------------- TopContainer --------------------
class TopContainer extends StatelessWidget {
const TopContainer({Key? key}) : super(key: key);

@override
Widget build(BuildContext context) {
return Consumer<GlobalBloc>(
builder: (context, globalBloc, _) {
return Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
'Live healthier with MedFlicks.',
style: TextStyle(
fontSize: 20.sp,
fontWeight: FontWeight.bold,
color: Colors.white,
),
),
SizedBox(height: 0.5.h),
Text(
'Your health assistant awaits!',
style: TextStyle(
fontSize: 17.sp,
color: Colors.white70,
),
),
SizedBox(height: 2.h),
StreamBuilder<List<Medicine>>(
stream: globalBloc.medicineList$,
builder: (context, snapshot) {
final count = (snapshot.hasData && snapshot.data != null)
? snapshot.data!.length
    : 0;
return Text(
'$count',
style: TextStyle(
fontSize: 26.sp,
fontWeight: FontWeight.bold,
color: Colors.white,
),
);
},
),
],
);
},
);
}
}

// -------------------- BottomContainer --------------------
class BottomContainer extends StatelessWidget {
const BottomContainer({Key? key}) : super(key: key);

@override
Widget build(BuildContext context) {
return Consumer<GlobalBloc>(
builder: (context, globalBloc, _) {
return StreamBuilder<List<Medicine>>(
stream: globalBloc.medicineList$,
builder: (context, snapshot) {
if (!snapshot.hasData) {
return const Center(child: CircularProgressIndicator());
} else if (snapshot.data!.isEmpty) {
return Center(
child: Text(
'No Medicine Added',
style: TextStyle(fontSize: 14.sp, color: Colors.white70),
),
);
} else {
return GridView.builder(
padding: EdgeInsets.symmetric(vertical: 1.h),
gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
crossAxisCount: 2,
mainAxisSpacing: 2,
crossAxisSpacing: 2,
),
itemCount: snapshot.data!.length,
itemBuilder: (context, index) {
return MedicineCard(medicine: snapshot.data![index]);
},
);
}
},
);
},
);
}
}

// -------------------- MedicineCard --------------------
class MedicineCard extends StatelessWidget {
const MedicineCard({Key? key, required this.medicine}) : super(key: key);
final Medicine medicine;

@override
Widget build(BuildContext context) {
return InkWell(
onTap: () {
Navigator.of(context).push(
MaterialPageRoute(
builder: (context) => MedicineDetails(medicine),
),
);
},
child: Container(
padding: EdgeInsets.all(2.w),
margin: EdgeInsets.all(1.w),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(3.h),
boxShadow: const [
BoxShadow(
color: Colors.black26,
blurRadius: 5,
offset: Offset(2, 3),
),
],
),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Spacer(),
Text(
medicine.medicineName ?? 'Sinamin',
overflow: TextOverflow.ellipsis,
style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.bold),
),
SizedBox(height: 0.5.h),
Text(
"Every ${medicine.interval ?? '?'} hour(s)",
overflow: TextOverflow.ellipsis,
style: TextStyle(fontSize: 10.sp, color: Colors.black87),
),
const Spacer(),
],
),
),
);
}
}
