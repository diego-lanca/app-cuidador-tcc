import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/surface_card.dart';
import '../../care/bloc/care_state.dart';
import '../../care/bloc/care_cubit.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<CareCubit, CareState>(
    builder: (context, state) {
      final events = state.events;
      return ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Um resumo dos registros do monitoramento',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Atividade recente',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
                const SizedBox(height: 15),
                if (events.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: Text(
                        'Os eventos enviados pelo servidor aparecerão aqui.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ),
                  )
                else
                  ...events
                      .take(20)
                      .map(
                        (event) => _RoutineItem(
                          time: event.time,
                          title: event.title,
                          detail:
                              '${event.personName} • ${event.room} • ${event.checked ? 'Verificado' : 'Pendente'}',
                          critical: event.critical && !event.checked,
                        ),
                      ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const SurfaceCard(
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline, color: AppColors.teal),
                SizedBox(width: 11),
                Expanded(
                  child: Text(
                    'Os registros são sincronizados com o servidor e atualizados automaticamente pelo Firebase.',
                    style: TextStyle(
                      color: AppColors.muted,
                      height: 1.4,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

class _RoutineItem extends StatelessWidget {
  const _RoutineItem({
    required this.time,
    required this.title,
    required this.detail,
    required this.critical,
  });
  final String time, title, detail;
  final bool critical;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 17),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 92,
          child: Text(
            time,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Icon(
          critical ? Icons.warning_amber_rounded : Icons.check_circle_outline,
          size: 20,
          color: critical ? AppColors.orange : const Color(0xFF55A96A),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                detail,
                style: const TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
