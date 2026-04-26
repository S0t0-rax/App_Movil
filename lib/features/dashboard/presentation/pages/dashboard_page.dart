import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:movil_app/features/auth/presentation/pages/login_page.dart';
import 'package:movil_app/features/auth/providers/auth_provider.dart';
import 'package:movil_app/features/profile/presentation/widgets/profile_tab.dart';
import 'package:movil_app/features/vehicles/presentation/widgets/vehicles_tab.dart';
import 'package:movil_app/features/incidents/presentation/widgets/incidents_tab.dart';
import 'package:movil_app/features/incidents/presentation/widgets/history_tab.dart';


class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final user = authState.user;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blue.shade900,
          foregroundColor: Colors.white,
          title: Text(
            'Hola, ${user?.fullName.split(' ').first ?? 'Cliente'} 👋',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Cerrar Sesión',
              onPressed: () {
                ref.read(authStateProvider.notifier).logout();
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
                );
              },
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Colors.blueAccent,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white60,
            tabs: [
              Tab(icon: Icon(Icons.person), text: 'Datos'),
              Tab(icon: Icon(Icons.directions_car), text: 'Vehículos'),
              Tab(icon: Icon(Icons.assignment), text: 'Solicitudes'),
              Tab(icon: Icon(Icons.history), text: 'Historial'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            ProfileTab(),
            VehiclesTab(),
            IncidentsTab(),
            HistoryTab(),
          ],
        ),

      ),
    );
  }
}
