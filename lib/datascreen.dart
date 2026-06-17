import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:untitled10/Datalistview.dart';
class DataScreen extends StatefulWidget {
  @override
  _DataScreenStat createState() => _DataScreenStat();

}

class _DataScreenStat extends State<DataScreen>{
  final _namecontroller = TextEditingController();
  final _emailcontroller = TextEditingController();
  final databaseRefernce = FirebaseDatabase.instanceFor(
    databaseURL: "https://appfirebase-979f5-default-rtdb.firebaseio.com/",
    app:Firebase.app(),
  ).ref();

  void _addData(){
    final name = _namecontroller.text;
    final email = _emailcontroller.text;
    if(name.isNotEmpty && email.isNotEmpty){
      databaseRefernce.child("items").push().set({
        'name':name,
        'email': email,
      }).then((_){
        _namecontroller.clear();
        _emailcontroller.clear();
      });
    }
  }

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: Text("Add Data"),),
    body: Padding(padding: const EdgeInsets.all(16),
      child: Column(
          children:[
            TextField(controller: _namecontroller, keyboardType: TextInputType.text,
              decoration: InputDecoration (labelText: "Enter Name"),
            ),
            SizedBox(height: 10),

            TextField(controller: _emailcontroller, keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration (labelText: "Enter Email"),
            ),
            SizedBox(height: 50),

            ElevatedButton (onPressed: _addData,child: Text("Add Item")),
            Expanded(child: Datalistview()),
      ],
    ),
    ),
   ); // Scaffold
}
}