import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/event_model.dart';

class MyEventsScreen extends StatefulWidget {
  const MyEventsScreen({super.key});

  @override
  State<MyEventsScreen> createState() => _MyEventsScreenState();
}

class _MyEventsScreenState extends State<MyEventsScreen> {
  late final Stream<List<EventModel>> _events = _myEvents();

  Stream<List<EventModel>> _myEvents() {
    final db = FirebaseFirestore.instance;
    return db
        .collection('registrations')
        .where('userId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
        .snapshots()
        .asyncMap((regs) async {
      final docs = await Future.wait(regs.docs.map(
          (r) => db.collection('events').doc(r['eventId'] as String).get()));
      final events = docs
          .where((d) => d.exists)
          .map((d) => EventModel.fromMap(d.data()!, d.id))
          .toList();
      events.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      return events;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Events')),
      body: StreamBuilder<List<EventModel>>(
        stream: _events,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final events = snapshot.data!;
          if (events.isEmpty) {
            return const Center(child: Text('You have not joined any events'));
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final e in events)
                Card(
                  child: ListTile(
                    title: Text(e.title),
                    subtitle: Text(
                        '${DateFormat('d MMM, h:mm a').format(e.dateTime)}\n'
                        '${e.venue}'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}