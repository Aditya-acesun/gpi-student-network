import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../auth/data/auth_service.dart';
import '../../feed/presentation/feed_view.dart';
import '../../network/data/connection.dart';
import '../../network/data/connection_service.dart';
import '../../network/presentation/discover_view.dart';
import '../../network/presentation/network_view.dart';
import '../../opportunities/presentation/opportunities_view.dart';
import '../../profile/presentation/profile_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user});

  final User user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  static const _titles = [
    'Home',
    'Discover',
    'Network',
    'Opportunities',
    'Profile',
  ];

  late final Stream<List<Connection>> _connections = ConnectionService()
      .watchMine(widget.user.uid);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      FeedView(user: widget.user),
      DiscoverView(user: widget.user),
      NetworkView(user: widget.user, connections: _connections),
      OpportunitiesView(user: widget.user),
      ProfileView(user: widget.user),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService().signOut(),
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: StreamBuilder<List<Connection>>(
        stream: _connections,
        builder: (context, snapshot) {
          final pending = (snapshot.data ?? const <Connection>[])
              .where((c) => !c.isAccepted && c.receiverId == widget.user.uid)
              .length;
          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.search),
                label: 'Discover',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: pending > 0,
                  label: Text('$pending'),
                  child: const Icon(Icons.people_outline),
                ),
                selectedIcon: Badge(
                  isLabelVisible: pending > 0,
                  label: Text('$pending'),
                  child: const Icon(Icons.people),
                ),
                label: 'Network',
              ),
              const NavigationDestination(
                icon: Icon(Icons.work_outline),
                selectedIcon: Icon(Icons.work),
                label: 'Careers',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }
}
