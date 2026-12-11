import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../bloc/care_cubit.dart';
import '../bloc/care_state.dart';
import '../../home/view/home_screen.dart';
import '../../people/view/people_screen.dart';
import '../../alerts/view/alerts_screen.dart';
import '../../routine/view/routine_screen.dart';
import '../../profile/view/profile_screen.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key});
  static const _titles = [
    'Início',
    'Monitorados',
    'Alertas',
    'Rotina',
    'Perfil',
  ];
  @override
  Widget build(BuildContext context) => BlocBuilder<CareCubit, CareState>(
    builder: (context, state) => Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _titles[state.tab],
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            if (state.tab == 0)
              const Text(
                'Bem-vindo de volta',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.read<CareCubit>().selectTab(2),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          if (state.tab == 0)
            IconButton(
              onPressed: () => context.read<CareCubit>().selectTab(4),
              icon: const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFFEAF0F3),
                child: Icon(Icons.person, size: 20, color: AppColors.muted),
              ),
            ),
        ],
      ),
      body: IndexedStack(
        index: state.tab,
        children: const [
          HomeScreen(),
          PeopleScreen(),
          AlertsScreen(),
          RoutineScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        height: 69,
        selectedIndex: state.tab,
        onDestinationSelected: context.read<CareCubit>().selectTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_filled), label: 'Início'),
          NavigationDestination(
            icon: Icon(Icons.people_alt_outlined),
            label: 'Pessoas',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none_rounded),
            label: 'Alertas',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_available_outlined),
            label: 'Rotina',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Perfil',
          ),
        ],
      ),
    ),
  );
}
