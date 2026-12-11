import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/surface_card.dart';
import '../../care/bloc/care_cubit.dart';
import '../../care/bloc/care_state.dart';
import '../../care/domain/care_event.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<CareCubit, CareState>(
    builder: (context, state) {
      final pending = state.events.where((e) => !e.checked).toList();
      return ListView(
        padding: const EdgeInsets.fromLTRB(18, 7, 18, 22),
        children: [
          Text(
            '${pending.length} alerta${pending.length == 1 ? '' : 's'} aguardando verificação',
            style: const TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 13),
          if (pending.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(38),
                child: Text(
                  'Sem alertas pendentes. Tudo em dia.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            ),
          ...pending.map(
            (event) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AlertDetailScreen(event: event),
                  ),
                ),
                child: SurfaceCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E7),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.orange,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${event.personName} • ${event.time}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 7),
                            Text(
                              event.detail,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: AppColors.muted),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class AlertDetailScreen extends StatelessWidget {
  const AlertDetailScreen({super.key, required this.event});
  final CareEvent event;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Detalhes da ocorrência'),
      actions: [
        IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(18, 7, 18, 24),
      children: [
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFFFF3E5),
                    child: Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.orange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          event.personName,
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  _StatePill(checked: event.checked),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _Meta(label: 'Data e horário', value: event.time),
                  ),
                  Expanded(
                    child: _Meta(label: 'Local', value: event.room),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Descrição do evento',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              const SizedBox(height: 10),
              Text(
                event.detail,
                style: const TextStyle(color: AppColors.muted, height: 1.55),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Linha do tempo',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              const SizedBox(height: 16),
              _TimelineItem(
                title: 'Evento recebido do servidor',
                detail: event.time,
                done: true,
              ),
              _TimelineItem(
                title: event.checked
                    ? 'Verificação concluída'
                    : 'Verificação pendente',
                detail: event.checked
                    ? 'O cuidador confirmou a verificação'
                    : 'Aguardando confirmação do cuidador',
                done: event.checked,
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        if (!event.checked)
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: () async {
                try {
                  await context.read<CareCubit>().confirmEvent(event.id);
                  if (context.mounted) Navigator.pop(context);
                } catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Não foi possível confirmar: $error'),
                      ),
                    );
                  }
                }
              },
              child: const Text('Confirmar verificação'),
            ),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Voltar ao histórico'),
        ),
      ],
    ),
  );
}

class _Meta extends StatelessWidget {
  const _Meta({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
      const SizedBox(height: 5),
      Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
    ],
  );
}

class _StatePill extends StatelessWidget {
  const _StatePill({required this.checked});
  final bool checked;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: checked ? const Color(0xFFEAF7ED) : const Color(0xFFFFF2E2),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      checked ? 'Verificado' : 'Pendente',
      style: TextStyle(
        color: checked ? const Color(0xFF42965B) : AppColors.orange,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.detail,
    required this.done,
  });
  final String title, detail;
  final bool done;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          done ? Icons.check_circle : Icons.pending_outlined,
          color: done ? const Color(0xFF53AA61) : AppColors.orange,
          size: 22,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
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
