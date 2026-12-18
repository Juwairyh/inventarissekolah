import 'package:flutter/material.dart';

import 'main.dart';
import 'screens/contact_list_screen.dart';
import 'screens/item_list_screen.dart';

/// Kerangka utama aplikasi: menu bawah Inventaris | Kontak Supplier.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0; // 0 = Inventaris Sekolah (halaman awal)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // key berbeda per tab supaya data dimuat ulang tiap pindah tab
      body: _index == 0
          ? const ItemListScreen(key: ValueKey('tab-items'))
          : const ContactListScreen(key: ValueKey('tab-contacts')),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        backgroundColor: Colors.white,
        indicatorColor: AppColors.lavenderSoft,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon:
                Icon(Icons.inventory_2, color: AppColors.lavenderDark),
            label: 'Inventaris',
          ),
          NavigationDestination(
            icon: Icon(Icons.contacts_outlined),
            selectedIcon: Icon(Icons.contacts, color: AppColors.lavenderDark),
            label: 'Kontak Supplier',
          ),
        ],
      ),
    );
  }
}
