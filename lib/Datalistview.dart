import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

class Datalistview extends StatefulWidget {
  @override
  _DatalistviewState createState() => _DatalistviewState();
}

class _DatalistviewState extends State<Datalistview> {
  final databaseRefernce = FirebaseDatabase.instanceFor(
    databaseURL: "https://appfirebase-979f5-default-rtdb.firebaseio.com/",
    app: Firebase.app(),
  ).ref();
  List<Map<dynamic, dynamic>> items = [];

  @override
  void initState() {
    super.initState();
    databaseRefernce.child('items').onChildAdded.listen((event) {
      final value = Map<String, dynamic>.from(event.snapshot.value as Map);
      setState(() { items.add({ 'key': event.snapshot.key, 'name': value['name'], 'email': value['email'] }); });
    });

    databaseRefernce.child('items').onChildChanged.listen((event) {
      var index = items.indexWhere((item) => item['key'] == event.snapshot.key);
      if (index != -1) {
        final value = Map<String, dynamic>.from(event.snapshot.value as Map);
        setState(() {
          items[index]['name'] = value['name'];
          items[index]['email'] = value['email'];
        });
      }
    });
    databaseRefernce.child('items').onChildRemoved.listen((event) {
      setState(() {
        items.removeWhere((item) => item['key'] == event.snapshot.key);
      });
    });
  }

    void _editData(String key, String name, String email) {
      TextEditingController namecontroller = TextEditingController(text: name);
      TextEditingController emailcontroller = TextEditingController(
          text: email);
      showDialog(context: context,
          builder: (BuildContext context) {
            return AlertDialog(
                title: Text('Edit Item'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: namecontroller,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(labelText: "Enter Name"),
                    ), // TextField

                    SizedBox(height: 10), // SizedBox
                    TextField(
                      controller: emailcontroller,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(labelText: "Enter email"),
                    ),
                  ],
                ),
                actions: [
                  TextButton(onPressed: () {
                    final newName = namecontroller.text;
                    final newEmail = emailcontroller.text;
                    if (newName.isNotEmpty && newEmail.isNotEmpty) {
                      databaseRefernce.child('items').child(key).update({
                        'name': newName,
                        'email': newEmail,
                      });
                      Navigator.pop(context);
                    }
                  }, child: Text('Save'),
                  ), // TextButton
                  TextButton(onPressed: () { Navigator.pop(context);}
                    , child: Text('cancel'),)
                ]
            ); // Column// AlertDialog
          });
    }

    void _deletedData(String key) {
      databaseRefernce.child('items').child(key).remove();
    }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            margin: EdgeInsets.symmetric(vertical: 8),
            child: ListTile(title: Text(item['name']),
              subtitle: Text(item['email']),
              trailing: Row(mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(onPressed: (){ _editData(item['key'],item['name'], item['email']);},
                      icon: Icon(Icons.edit)), // IconButton T
                  IconButton(onPressed: (){_deletedData(item['key']);},
                      icon: Icon(Icons.delete)) ,
                ],
              ),
            ),
          ); // IconButton
        });
  }
}