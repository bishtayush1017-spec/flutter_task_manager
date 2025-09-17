import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_project/add_new_task.dart';
import 'package:task_manager/utils.dart';
import 'package:task_manager/widgets/task_card.dart';
import 'package:intl/intl.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  @override
  Widget build(BuildContext context) {
  
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddNewTask(),
                ),
              );
            },
            icon: const Icon(
              CupertinoIcons.add,
            ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          children: [
          

            // getting data from firebase
            StreamBuilder(
              stream: FirebaseFirestore.instance.collection("tasks")
              .where("creator", isEqualTo: FirebaseAuth.instance.currentUser!.uid).snapshots(),
              builder: (context, snapshot) {
                if(snapshot.connectionState == ConnectionState.waiting){
                  return const Center(child: CircularProgressIndicator(),);
                }
                if(!snapshot.hasData){
                  return const Text('No data here');
                }
                return Expanded(
                child: ListView.builder(
                  itemCount: snapshot.data!.docs.length,
                  itemBuilder: (context, index) {
                      // Inside your TaskCard
                    Timestamp timestamp = snapshot.data!.docs[index].data()['date'];
                    DateTime date = timestamp.toDate();
                    String formattedDate = DateFormat('dd MMM yyyy').format(date);
                    return Dismissible(
                      key: ValueKey(snapshot.data!.docs[index].id),
                      direction: DismissDirection.startToEnd,
                      onDismissed: (direction) async{
                        if(direction == DismissDirection.startToEnd){

                           // Deleting the data from firestore
                         await FirebaseFirestore.instance
                          .collection("tasks")
                          .doc(snapshot.data!.docs[index].id)
                          .delete();
                        }
                      },
                      child: Row(
                        children: [
                           Expanded(
                            child: TaskCard(
                              color: hexToColor(snapshot.data!.docs[index].data()['color']),
                              headerText: snapshot.data!.docs[index].data()['title'],
                              descriptionText: snapshot.data!.docs[index].data()['description'],
                              scheduledDate: formattedDate
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
              },
            ),
          ],
        ),
      ),
    );
  }
}