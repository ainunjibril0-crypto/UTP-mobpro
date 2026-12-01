import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'goal_form_screen.dart';
import 'goal_list_screen.dart';
import 'statistics_screen.dart';

/// Kerangka utama dengan Bottom Navigation Bar untuk 4 halaman.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  // Diubah setiap kali target tersimpan agar form di tab "Tambah" ter-reset.
  int _formVersion = 0;

  void _goTo(int index) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _index = index);
  }

  void _onGoalSaved() {
    setState(() {
      _formVersion++;
      _index = 2; // setelah menyimpan, tampilkan Daftar Target
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          DashboardScreen(onNavigate: _goTo),
          GoalFormScreen(key: ValueKey(_formVersion), onSaved: _onGoalSaved),
          GoalListScreen(onAddTap: () => _goTo(1)),
          StatisticsScreen(onAddTap: () => _goTo(1)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Tambah',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            selectedIcon: Icon(Icons.checklist_rtl_rounded),
            label: 'Target',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Statistik',
          ),
        ],
      ),
    );
  }
}
