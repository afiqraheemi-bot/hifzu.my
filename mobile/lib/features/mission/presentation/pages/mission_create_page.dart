import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hifzu_mobile/app/router/app_routes.dart';
import 'package:hifzu_mobile/core/navigation/hifzu_navigation.dart';
import 'package:hifzu_mobile/core/network/api_exception.dart';
import 'package:hifzu_mobile/core/theme/hifzu_palette.dart';
import 'package:hifzu_mobile/core/theme/hifzu_spacing.dart';
import 'package:hifzu_mobile/core/widgets/async_value_view.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_card.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_page.dart';
import 'package:hifzu_mobile/core/widgets/hifzu_status_pill.dart';
import 'package:hifzu_mobile/features/child/application/child_providers.dart';
import 'package:hifzu_mobile/features/mission/application/mission_providers.dart';
import 'package:hifzu_mobile/features/mission/domain/entities/mission_surah_option.dart';

class MissionCreatePage extends ConsumerStatefulWidget {
  const MissionCreatePage({super.key});

  @override
  ConsumerState<MissionCreatePage> createState() => _MissionCreatePageState();
}

class _MissionCreatePageState extends ConsumerState<MissionCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _startAyah = TextEditingController(text: '1');
  final _endAyah = TextEditingController();
  MissionSurahOption? _option;
  DateTime? _dueDate;

  @override
  void dispose() {
    _startAyah.dispose();
    _endAyah.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final childId = ref.watch(selectedChildProvider);
    final selection = ref.watch(missionSelectionControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Misi Baharu'),
        actions: const [HifzuHomeButton()],
      ),
      body: childId == null
          ? const Center(child: Text('Pilih pelajar dahulu.'))
          : AsyncValueView(
              value: ref.watch(missionSurahOptionsProvider(childId)),
              onRetry: () =>
                  ref.invalidate(missionSurahOptionsProvider(childId)),
              data: (options) => HifzuPage(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: HifzuPageInsets.list,
                    children: [
                      HifzuHeroCard(
                        padding: const EdgeInsets.all(HifzuSpacing.xl),
                        child: Row(
                          children: [
                            const Icon(Icons.flag_rounded, size: 34),
                            const SizedBox(width: HifzuSpacing.lg),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tetapkan sasaran baru',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                  const Text(
                                    'Pilih surah, julat ayat dan tarikh sasaran.',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: HifzuSpacing.lg),
                      HifzuCard(
                        padding: const EdgeInsets.all(HifzuSpacing.xl),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Butiran misi',
                              style: TextStyle(
                                color: HifzuPalette.ink,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: HifzuSpacing.lg),
                            DropdownButtonFormField<MissionSurahOption>(
                              key: const ValueKey('mission-surah-picker'),
                              initialValue: _option,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Surah',
                                prefixIcon: Icon(Icons.auto_stories_outlined),
                              ),
                              selectedItemBuilder: (context) => options
                                  .map(
                                    (option) => Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        '${option.surah.number}. ${option.surah.name} '
                                        '(${option.surah.ayahCount} ayah)',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              items: options
                                  .map(
                                    (option) => DropdownMenuItem(
                                      value: option,
                                      enabled:
                                          option.firstAvailableRange != null,
                                      child: _SurahOptionLabel(option: option),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _selectSurah,
                              validator: (value) =>
                                  value == null ? 'Pilih surah.' : null,
                            ),
                            const SizedBox(height: HifzuSpacing.lg),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _startAyah,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Ayat mula',
                                    ),
                                    validator: _validateStart,
                                  ),
                                ),
                                const SizedBox(width: HifzuSpacing.md),
                                Expanded(
                                  child: TextFormField(
                                    controller: _endAyah,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      labelText: 'Ayat akhir',
                                    ),
                                    validator: _validateEnd,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: HifzuSpacing.lg),
                            OutlinedButton.icon(
                              onPressed: _pickDueDate,
                              icon: const Icon(Icons.calendar_month_outlined),
                              label: Text(
                                _dueDate == null
                                    ? 'Tarikh sasaran (pilihan)'
                                    : 'Sasaran: ${_formatDate(_dueDate!)}',
                              ),
                            ),
                            if (_dueDate != null)
                              TextButton(
                                onPressed: () =>
                                    setState(() => _dueDate = null),
                                child: const Text('Buang tarikh sasaran'),
                              ),
                          ],
                        ),
                      ),
                      if (selection.hasError) ...[
                        const SizedBox(height: HifzuSpacing.md),
                        Text(
                          _errorMessage(selection.error),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                      const SizedBox(height: HifzuSpacing.lg),
                      FilledButton.icon(
                        onPressed: selection.isLoading
                            ? null
                            : () => _create(childId),
                        icon: selection.isLoading
                            ? const SizedBox.square(
                                dimension: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.flag_rounded),
                        label: const Text('Cipta misi hafazan'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  String? _validateStart(String? value) {
    final number = int.tryParse(value ?? '');
    if (number == null || number < 1) return 'Ayat tidak sah.';
    if (_option != null && number > _option!.surah.ayahCount) {
      return 'Ayat melebihi had.';
    }
    return null;
  }

  String? _validateEnd(String? value) {
    final number = int.tryParse(value ?? '');
    final start = int.tryParse(_startAyah.text);
    if (number == null || start == null || number < start) {
      return 'Julat tidak sah.';
    }
    if (_option != null && number > _option!.surah.ayahCount) {
      return 'Ayat melebihi had.';
    }
    return _option?.rangeError(start, number);
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 10),
    );
    if (selected != null) setState(() => _dueDate = selected);
  }

  Future<void> _create(String childId) async {
    if (!_formKey.currentState!.validate()) return;
    final surah = _option!.surah;
    final mission = await ref
        .read(missionSelectionControllerProvider.notifier)
        .create(
          childId: childId,
          surahId: surah.id,
          surahName: surah.name,
          startAyah: int.parse(_startAyah.text),
          endAyah: int.parse(_endAyah.text),
          dueDate: _dueDate,
        );
    if (mission != null && mounted) context.go(AppRoutes.missions);
  }

  String _errorMessage(Object? error) {
    if (error is DioException && error.error is ApiException) {
      final apiError = error.error! as ApiException;
      final validationMessages = apiError.errors?.values
          .expand((messages) => messages)
          .toList();
      final validationMessage = validationMessages?.isNotEmpty == true
          ? validationMessages!.first
          : null;
      return validationMessage ?? apiError.message;
    }
    return error?.toString() ?? 'Gagal mencipta misi.';
  }

  static String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  void _selectSurah(MissionSurahOption? option) {
    if (option == null) return;
    final range = option.firstAvailableRange;
    if (range == null) return;
    setState(() {
      _option = option;
      _startAyah.text = range.start.toString();
      _endAyah.text = range.end.toString();
    });
  }
}

class _SurahOptionLabel extends StatelessWidget {
  const _SurahOptionLabel({required this.option});

  final MissionSurahOption option;

  @override
  Widget build(BuildContext context) {
    final badge = switch (option.status) {
      MissionSurahStatus.activeMission => const HifzuStatusPill(
        label: 'Dalam Misi',
        tone: HifzuPillTone.warning,
      ),
      MissionSurahStatus.fullyMemorized => const HifzuStatusPill(
        label: 'Sudah Hafal',
        tone: HifzuPillTone.success,
      ),
      MissionSurahStatus.partiallyMemorized => const HifzuStatusPill(
        label: 'Sebahagian Hafal',
      ),
      MissionSurahStatus.available => null,
    };

    return Row(
      key: ValueKey('surah-option-${option.surah.id}'),
      children: [
        Expanded(
          child: Text(
            '${option.surah.number}. ${option.surah.name} '
            '(${option.surah.ayahCount} ayah)',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (badge != null) ...[const SizedBox(width: HifzuSpacing.sm), badge],
      ],
    );
  }
}
