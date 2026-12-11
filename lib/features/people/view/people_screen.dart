import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/person_avatar.dart';
import '../../../shared/widgets/surface_card.dart';
import '../../care/bloc/care_cubit.dart';
import '../../care/bloc/care_state.dart';
import '../../care/domain/person.dart';
import '../../monitoring/view/monitor_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocBuilder<CareCubit, CareState>(
    builder: (context, state) => ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pessoas que você acompanha',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _addPerson(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Adicionar'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...state.people.map(
          (person) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SurfaceCard(
              padding: const EdgeInsets.all(15),
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MonitorScreen(person: person),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        PersonAvatar(person: person, size: 43),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                person.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${person.age} anos • ${person.relation}',
                                style: const TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        _StatusPill(attention: person.attention),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _MiniStatus(
                            icon: person.attention
                                ? Icons.videocam_off_outlined
                                : Icons.favorite_border,
                            label: 'STATUS',
                            value: person.status,
                            warning: person.attention,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: _MiniStatus(
                            icon: Icons.location_on_outlined,
                            label: 'LOCALIZAÇÃO',
                            value: person.room,
                          ),
                        ),
                      ],
                    ),
                    if (person.attention) ...[
                      const SizedBox(height: 11),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF5EB),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.videocam_off_outlined,
                              color: AppColors.orange,
                              size: 19,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Verifique a conexão da câmera',
                                style: TextStyle(
                                  color: Color(0xFF9C632A),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (state.people.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Text(
                'Cadastre a primeira pessoa para começar.',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
          ),
      ],
    ),
  );

  void _addPerson(BuildContext context) {
    final name = TextEditingController(),
        age = TextEditingController(),
        relation = TextEditingController(),
        room = TextEditingController(text: 'Quarto');
    Future<void> savePerson(BuildContext sheetContext) async {
      final parsedAge = int.tryParse(age.text.trim());
      if (name.text.trim().isEmpty ||
          parsedAge == null ||
          parsedAge < 0 ||
          parsedAge > 130) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Informe um nome e uma idade válida.')),
        );
        return;
      }
      try {
        await context.read<CareCubit>().addPerson(
          Person(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: name.text.trim(),
            age: parsedAge,
            relation: relation.text.trim().isEmpty
                ? 'Familiar'
                : relation.text.trim(),
            room: room.text.trim().isEmpty ? 'Não informado' : room.text.trim(),
            status: 'Aguardando câmera',
            attention: false,
          ),
        );
        if (sheetContext.mounted) Navigator.pop(sheetContext);
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Não foi possível cadastrar a pessoa: $error'),
            ),
          );
        }
      }
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          22,
          20,
          MediaQuery.of(sheetContext).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Adicionar pessoa',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nome completo'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: age,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Idade'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: relation,
              decoration: const InputDecoration(labelText: 'Relação'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: room,
              decoration: const InputDecoration(labelText: 'Ambiente'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => savePerson(sheetContext),
                child: const Text('Salvar cadastro'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.attention});
  final bool attention;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: attention ? const Color(0xFFFFF1E2) : const Color(0xFFE8F9EE),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      attention ? '● ATENÇÃO' : '● ATIVO',
      style: TextStyle(
        color: attention ? AppColors.orange : const Color(0xFF27995D),
        fontSize: 9,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _MiniStatus extends StatelessWidget {
  const _MiniStatus({
    required this.icon,
    required this.label,
    required this.value,
    this.warning = false,
  });
  final IconData icon;
  final String label, value;
  final bool warning;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color(0xFFF7F9FA),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Row(
      children: [
        Icon(
          icon,
          size: 15,
          color: warning ? AppColors.orange : AppColors.teal,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: warning ? AppColors.orange : AppColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
