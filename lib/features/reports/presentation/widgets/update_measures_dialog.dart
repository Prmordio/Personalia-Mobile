import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/telemetry/app_telemetry.dart';
import '../../../home/data/app_api.dart';
import '../../data/reports_api.dart';

/// Abre o [UpdateMeasuresDialog], salva e atualiza os relatórios. Devolve `true` se algo foi
/// salvo. Medidas são dado de saúde: o evento de analytics leva só a origem, nunca valores.
Future<bool> showUpdateMeasuresDialog(
  BuildContext context,
  WidgetRef ref, {
  num? weight,
  num? height,
  String source = 'body_report',
}) async {
  final measures = await showDialog<UpdatedMeasures>(
    context: context,
    builder: (_) => UpdateMeasuresDialog(weight: weight, height: height),
  );
  if (measures == null || !context.mounted) return false;
  try {
    await ref
        .read(appApiProvider)
        .updateProgress(weight: measures.weight, height: measures.height);
    AppTelemetry.instance.event('measures_updated', {'source': source});
    ref.invalidate(bodyReportProvider);
    ref.invalidate(progressProvider);
    return true;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.errSaveMeasures)));
    }
    return false;
  }
}

/// Peso e/ou altura informados (ao menos um).
typedef UpdatedMeasures = ({double? weight, double? height});

/// Diálogo de peso/altura, extraído do antigo card "Sua Evolução" da Home.
class UpdateMeasuresDialog extends StatefulWidget {
  const UpdateMeasuresDialog({super.key, this.weight, this.height});
  final num? weight;
  final num? height;

  @override
  State<UpdateMeasuresDialog> createState() => _UpdateMeasuresDialogState();
}

class _UpdateMeasuresDialogState extends State<UpdateMeasuresDialog> {
  late final _weight = TextEditingController(
    text: widget.weight != null ? '${widget.weight}' : '',
  );
  late final _height = TextEditingController(
    text: widget.height != null ? '${widget.height}' : '',
  );

  @override
  void dispose() {
    _weight.dispose();
    _height.dispose();
    super.dispose();
  }

  static double? _parse(String text) =>
      double.tryParse(text.trim().replaceAll(',', '.'));

  void _save() {
    final weight = _parse(_weight.text);
    final height = _parse(_height.text);
    Navigator.of(context).pop<UpdatedMeasures>(
      weight == null && height == null
          ? null
          : (weight: weight, height: height),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.updateMeasuresTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.measuresPurposeNote,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _weight,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l.weightLabel,
                hintText: l.weightHint,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _height,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l.heightLabel,
                hintText: l.heightHint,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancelar),
        ),
        FilledButton(onPressed: _save, child: Text(l.salvar)),
      ],
    );
  }
}
