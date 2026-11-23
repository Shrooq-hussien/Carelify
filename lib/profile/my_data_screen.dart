import 'package:flutter/material.dart';

class MyDataScreen extends StatelessWidget {
  const MyDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1B365D), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Data',
          style: TextStyle(color: Color(0xFF1B365D), fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.download_for_offline_outlined, color: Color(0xFF3B82F6)),
                    title: const Text('Export My Data (PDF/JSON)', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1B365D))),
                    subtitle: const Text('Download a copy of your journal & activity history', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF94A3B8)),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Preparing your data export...'), backgroundColor: Color(0xFF139A9A)),
                      );
                    },
                  ),
                  const Divider(height: 1, color: Color(0xFFF1F5F9)),
                  ListTile(
                    leading: const Icon(Icons.delete_forever_outlined, color: Colors.redAccent),
                    title: const Text('Delete Account & Data', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.redAccent)),
                    subtitle: const Text('Permanently remove all your personal history', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}