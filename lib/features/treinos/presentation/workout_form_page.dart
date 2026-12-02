import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../shared/widgets/fitcore_ui.dart';
import '../logic/fitcore_store.dart';
import '../models/fitcore_models.dart';

class WorkoutFormPage extends StatefulWidget {
  const WorkoutFormPage({super.key, this.workout});
  final WorkoutModel? workout;
  @override
  State<WorkoutFormPage> createState() => _WorkoutFormPageState();
}

class _WorkoutFormPageState extends State<WorkoutFormPage> {
  final form = GlobalKey<FormState>();
  late final name = TextEditingController(text: widget.workout?.name ?? '');
  late final description = TextEditingController(text: widget.workout?.description ?? '');
  late final duration = TextEditingController(
    text: widget.workout?.duration?.toString() ?? '');
  DateTime? planned;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.workout?.plannedDate != null) {
      planned = DateTime.tryParse(widget.workout!.plannedDate!);
    }
  }

  @override
  void dispose() {
    name.dispose(); description.dispose(); duration.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!form.currentState!.validate() || saving) return;
    final store = context.read<FitcoreStore>();
    setState(() => saving = true);
    try {
      await store.saveWorkout(id: widget.workout?.id, name: name.text.trim(),
        description: description.text.trim(),
        duration: duration.text.trim().isEmpty ? null : int.parse(duration.text.trim()),
        plannedDate: planned == null ? null :
          '${planned!.year.toString().padLeft(4,'0')}-${planned!.month.toString().padLeft(2,'0')}-${planned!.day.toString().padLeft(2,'0')}');
      if (!mounted) return;
      fitMessage(context, 'Treino salvo no MySQL.');
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) fitMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.workout == null ? 'Criar treino' : 'Editar treino')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650),
      child: ListView(padding: const EdgeInsets.all(22), children: [
        FitSection(child: Form(key: form, child: Column(children: [
          TextFormField(controller: name, maxLength: 120,
            decoration: const InputDecoration(labelText: 'Nome do treino'),
            validator: (v) => (v?.trim().length ?? 0) < 2 ? 'Informe pelo menos 2 caracteres.' : null),
          TextFormField(controller: description, maxLines: 3, maxLength: 2000,
            decoration: const InputDecoration(labelText: 'Descrição (opcional)')),
          TextFormField(controller: duration, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Duração estimada (minutos)'),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return null;
              final n = int.tryParse(v);
              return n == null || n < 1 || n > 1440 ? 'Informe de 1 a 1440 minutos.' : null;
            }),
          const SizedBox(height: 18),
          Row(children: [Expanded(child: Text(planned == null ?
            'Nenhuma data planejada' : 'Planejado: ${fitDate(planned!.toIso8601String())}')),
            IconButton(onPressed: () => setState(() => planned = null),
              icon: const Icon(Icons.clear), tooltip: 'Remover data'),
            IconButton(icon: const Icon(Icons.calendar_month), onPressed: () async {
              final day = await showDatePicker(context: context,
                initialDate: planned ?? DateTime.now(), firstDate: DateTime(2020),
                lastDate: DateTime(2100));
              if (day != null && mounted) setState(() => planned = day);
            }),
          ]), const SizedBox(height: 22),
          FitButton(saving ? 'Salvando...' : 'Salvar treino',
            onPressed: saving ? null : save),
        ]))),
      ]))),
  );
}
