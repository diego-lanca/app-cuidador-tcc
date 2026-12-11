import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/person_avatar.dart';
import '../../../shared/widgets/surface_card.dart';
import '../../care/bloc/care_cubit.dart';
import '../../care/bloc/care_state.dart';
import '../../monitoring/view/monitor_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<CareCubit, CareState>(
    builder: (context, state) {
      final people = state.people;
      final open = state.events.where((event) => !event.checked).toList();
      final activeCameras = state.cameras
          .where((camera) => camera.active)
          .length;
      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 5, 18, 22),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Visão geral do monitoramento',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: activeCameras > 0
                            ? AppColors.green
                            : AppColors.muted,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${people.length} pessoa${people.length == 1 ? '' : 's'} acompanhada${people.length == 1 ? '' : 's'} • $activeCameras câmera${activeCameras == 1 ? '' : 's'} ativa${activeCameras == 1 ? '' : 's'} • ${open.length} evento${open.length == 1 ? '' : 's'} pendente${open.length == 1 ? '' : 's'}.',
                  style: const TextStyle(color: AppColors.muted, height: 1.5),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: activeCameras > 0
                            ? const Color(0xFFE8F9EE)
                            : const Color(0xFFF0F2F3),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 14,
                            color: activeCameras > 0
                                ? const Color(0xFF27A85F)
                                : AppColors.muted,
                          ),
                          SizedBox(width: 6),
                          Text(
                            activeCameras > 0
                                ? 'CÂMERAS CADASTRADAS'
                                : 'AGUARDANDO CÂMERAS',
                            style: TextStyle(
                              color: activeCameras > 0
                                  ? const Color(0xFF26844F)
                                  : AppColors.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    const SizedBox.shrink(),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pessoas monitoradas',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    _Tag(
                      '${people.length} ${people.length == 1 ? 'pessoa' : 'pessoas'}',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (people.isNotEmpty)
                  InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MonitorScreen(person: people.first),
                      ),
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F9FA),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Row(
                        children: [
                          PersonAvatar(person: people.first, size: 42),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  people.first.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${people.first.age} anos • ${people.first.room}',
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AppColors.muted,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  const Text(
                    'Cadastre uma pessoa para começar.',
                    style: TextStyle(color: AppColors.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Último alerta',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Icon(Icons.schedule, size: 18, color: AppColors.muted),
                  ],
                ),
                const SizedBox(height: 12),
                if (open.isEmpty)
                  const Text(
                    'Tudo tranquilo por aqui.',
                    style: TextStyle(color: AppColors.muted),
                  )
                else
                  InkWell(
                    onTap: () => context.read<CareCubit>().selectTab(2),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8F1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.circle,
                            size: 9,
                            color: AppColors.orange,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  open.first.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  'Detectado ${open.first.time.toLowerCase()}',
                                  style: const TextStyle(
                                    color: AppColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Acompanhar agora',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...people
              .skip(1)
              .take(2)
              .map(
                (person) => ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                  leading: PersonAvatar(person: person, size: 40),
                  title: Text(person.name),
                  subtitle: Text(
                    person.status,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MonitorScreen(person: person),
                    ),
                  ),
                ),
              ),
        ],
      );
    },
  );
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFE8F9EE),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: const TextStyle(
        color: Color(0xFF26844F),
        fontSize: 9,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
