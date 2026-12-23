import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/event_model.dart';
import '../models/registration_model.dart';

class EventService {
  final _db = FirebaseFirestore.instance;

  Stream<List<EventModel>> events() =>
      _db.collection('events').orderBy('dateTime').snapshots().map((s) =>
          s.docs.map((d) => EventModel.fromMap(d.data(), d.id)).toList());

  Future<void> addEvent(EventModel event) =>
      _db.collection('events').add(event.toMap());

  Future<void> join(String eventId) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final eventRef = _db.collection('events').doc(eventId);
    final regRef = _db.collection('registrations').doc('${eventId}_$uid');

    return _db.runTransaction((tx) async {
      if ((await tx.get(regRef)).exists) throw 'You already joined';
      final snap = await tx.get(eventRef);
      final event = EventModel.fromMap(snap.data()!, snap.id);
      if (event.isFull) throw 'Event is full';

      final reg = RegistrationModel(
          id: regRef.id,
          eventId: eventId,
          userId: uid,
          registeredAt: DateTime.now());
      tx.set(regRef, reg.toMap());
      tx.update(eventRef, {'registeredCount': event.registeredCount + 1});
    });
  }
}
