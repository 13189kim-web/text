import 'package:flutter/material.dart';
import '../../../core/utils/korean_josa_utils.dart';

class JosaTypeSelector extends StatelessWidget {
  final Set<JosaType> selectedTypes;
  final ValueChanged<JosaType> onToggle;
  final VoidCallback? onSelectAll;
  final VoidCallback? onDeselectAll;

  const JosaTypeSelector({
    super.key,
    required this.selectedTypes,
    required this.onToggle,
    this.onSelectAll,
    this.onDeselectAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Josa Types',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: onSelectAll,
                    child: const Text('All'),
                  ),
                  TextButton(
                    onPressed: onDeselectAll,
                    child: const Text('None'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: JosaType.values.length,
            itemBuilder: (context, index) {
              final type = JosaType.values[index];
              final isSelected = selectedTypes.contains(type);

              return CheckboxListTile(
                value: isSelected,
                onChanged: (_) => onToggle(type),
                title: Text(type.displayName),
                subtitle: Text(
                  _getJosaDescription(type),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                dense: true,
              );
            },
          ),
        ),
      ],
    );
  }

  String _getJosaDescription(JosaType type) {
    switch (type) {
      case JosaType.iGa:
        return 'Subject marker: 철수가/영희가';
      case JosaType.eulReul:
        return 'Object marker: 사과를/책을';
      case JosaType.eunNeun:
        return 'Topic marker: 나는/철수는';
      case JosaType.gwaWa:
        return 'And (with): 사과와/배과';
      case JosaType.irangRang:
        return 'And (casual): 사과랑/배이랑';
      case JosaType.inaNa:
        return 'Or: 사과나/배이나';
      case JosaType.ideunDeun:
        return 'Whether: 가든/오이든';
      case JosaType.iradoRado:
        return 'Even if: 밥이라도/물라도';
      case JosaType.iragoRago:
        return 'Called, named: 철수라고/영희이라고';
      case JosaType.iraRa:
        return 'Is (designation): 학생이라/선생라';
      case JosaType.iranRan:
        return 'Called (topic): 사랑이란/꿈란';
      case JosaType.aYa:
        return 'Vocative: 철수야/영희아';
      case JosaType.euroRo:
        return 'Direction/means: 서울로/차으로';
      case JosaType.iyamalloYamallo:
        return 'Indeed: 이것이야말로/저것야말로';
      case JosaType.ieyoYeyo:
        return 'Copula (polite): 학생이에요/선생예요';
      case JosaType.iraRaQuote:
        return 'Quotative: ~이라/~라 (인용)';
      case JosaType.iGaBogyeok:
        return 'Complement marker: 되다/아니다 with 이/가';
    }
  }
}
