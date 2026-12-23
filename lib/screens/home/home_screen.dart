import '../events/my_events_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_colors.dart';
import '../../models/event_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/event_service.dart';
import '../../utils/routes.dart';
import '../events/create_event_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _events = EventService().events();
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    AuthService().currentProfile().then((u) {
      if (mounted) setState(() => _user = u);
    });
  }

  Future<void> _join(EventModel e) async {
    String message = 'Joined ${e.title}';
    try {
      await EventService().join(e.id);
    } catch (error) {
      message = '$error';
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_user == null ? 'EventHub' : 'Hi, ${_user!.name}'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          if (_user?.role == 'Student')
            IconButton(
              icon: const Icon(Icons.event_available),
              tooltip: 'My Events',
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const MyEventsScreen())),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
          ),
        ],
      ),
      floatingActionButton: _user?.isOrganizer == true
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CreateEventScreen())),
              icon: const Icon(Icons.add),
              label: const Text('Add Event'),
            )
          : null,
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
            return const Center(child: Text('No events yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: events.length,
            itemBuilder: (context, i) {
              final e = events[i];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(e.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${DateFormat('d MMM, h:mm a').format(e.dateTime)}\n'
                      '${e.venue} • ${e.registeredCount}/${e.capacity} joined\n'
                      '${e.description}'),
                  trailing: _user?.role == 'Student'
                      ? FilledButton(
                          onPressed: e.isFull ? null : () => _join(e),
                          child: Text(e.isFull ? 'Full' : 'Join'),
                        )
                      : null,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
