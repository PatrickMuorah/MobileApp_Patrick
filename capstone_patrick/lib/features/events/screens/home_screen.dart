import 'package:capstone_patrick/features/users/providers/event_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../common/widgets/custom_app_bar.dart';
import '../../users/providers/auth_provider.dart';
import '../models/event_model.dart';
import 'create_event_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = context.read<AuthProvider>().user?.uid ?? '';
      context.read<EventProvider>().loadEvents(userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final eventProvider = context.watch<EventProvider>();
    final filteredEvents = eventProvider.events.where((e) {
      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Events') return e.type == 'event';
      if (_selectedFilter == 'Appointments') return e.type == 'appointment';
      if (_selectedFilter == 'Deadlines') return e.type == 'deadline';
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: CustomAppBar(title: 'Home'),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF4A6B53)),
              child: Text('Menu', style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Log out'),
              onTap: () => context.read<AuthProvider>().signOut(),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildCalendarStrip(),
          _buildFilterTabs(),
          Expanded(
            child: eventProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredEvents.isEmpty
                    ? const Center(child: Text("No items, Add one!"))
                    : _buildEventList(filteredEvents),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4A6B53),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Add", style: TextStyle(color: Colors.white)),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateEventScreen()),
        ),
      ),
    );
  }

  Widget _buildCalendarStrip() {
    final now = DateTime.now();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      color: const Color(0xFFF5F5F5),
      child: SizedBox(
        height: 80,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: 7,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemBuilder: (context, index) {
            final date = now.add(Duration(days: index));
            final isToday = index == 0;
            return Container(
              width: 60,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isToday ? const Color(0xFF4A6B53) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('E').format(date).toUpperCase(),
                    style: TextStyle(
                      color: isToday ? Colors.white70 : Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    date.day.toString(),
                    style: TextStyle(
                      color: isToday ? Colors.white : Colors.black,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['All', 'Events', 'Appointments', 'Deadlines'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: filters.map((f) {
          final isSelected = _selectedFilter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f),
              selected: isSelected,
              selectedColor: const Color(0xFF4A6B53),
              backgroundColor: Colors.white,
              labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
              onSelected: (val) => setState(() => _selectedFilter = f),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEventList(List<EventModel> events) {
    final todayEvents = events.where((e) => e.timeInfo.day == DateTime.now().day).toList();
    final tomorrowEvents = events.where((e) => e.timeInfo.day == DateTime.now().add(const Duration(days: 1)).day).toList();
    final otherEvents = events.where((e) => e.timeInfo.day != DateTime.now().day && e.timeInfo.day != DateTime.now().add(const Duration(days: 1)).day).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (todayEvents.isNotEmpty) ...[
          const Text("TODAY", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          ...todayEvents.map((e) => _buildEventCard(e)),
        ],
        if (tomorrowEvents.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text("TOMORROW", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          ...tomorrowEvents.map((e) => _buildEventCard(e)),
        ],
        if (otherEvents.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text("UPCOMING", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 8),
          ...otherEvents.map((e) => _buildEventCard(e)),
        ],
      ],
    );
  }

  Widget _buildEventCard(EventModel event) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.grey),
            onPressed: () {
              final userId = context.read<AuthProvider>().user?.uid ?? '';
              context.read<EventProvider>().removeEvent(event.eventId, userId);
            },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  "${DateFormat.jm().format(event.timeInfo)} • ${event.location.isNotEmpty ? event.location : event.type}",
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.notifications_none, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}