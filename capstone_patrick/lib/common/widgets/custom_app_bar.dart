import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../features/users/providers/auth_provider.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  const CustomAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final username = auth.user?.email?.split('@').first ?? 'User';
    return AppBar(
      backgroundColor: const Color(0xFFF5F5F5),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.black),
      title: Row(
        children: [
          const Icon(Icons.grid_view, color: Colors.black54), 
          const SizedBox(width: 9),
          const Text(
            "Reminder App", 
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Text(
            username,
            style: const TextStyle(color: Colors.black54, fontSize: 14),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize {
  return const Size.fromHeight(kToolbarHeight);
  }
}