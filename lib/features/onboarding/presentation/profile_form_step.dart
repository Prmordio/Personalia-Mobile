import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/providers.dart';
import '../domain/age_policy.dart';
import '../state/onboarding_controller.dart';
import 'widgets/step_scaffold.dart';

/// Perfil 1/2 (nome, e-mail) e 2/2 (gênero, nascimento, peso, altura e termos). Sem CPF.
/// Para 16–17 anos, um 2º checkbox (ciência dos responsáveis) aparece abaixo dos termos.
class ProfileFormStep extends ConsumerStatefulWidget {
  const ProfileFormStep({super.key});
  @override
  ConsumerState<ProfileFormStep> createState() => _ProfileFormStepState();
}

class _ProfileFormStepState extends ConsumerState<ProfileFormStep> {
  final _forms = [GlobalKey<FormState>(), GlobalKey<FormState>()];
  int _page = 0;
  late final OnboardingState _initial = ref.read(onboardingControllerProvider);
  late final _name = TextEditingController(text: _initial.name);
  late final _birthDate = TextEditingController(
    text: _initial.birthDate == null
        ? ''
        : DateFormat('dd/MM/yyyy').format(_initial.birthDate!),
  );
  late final _weight = TextEditingController(
    text: _initial.weight?.toString() ?? '',
  );
  late final _height = TextEditingController(
    text: _initial.height?.toString() ?? '',
  );
  late final _email = TextEditingController(text: _initial.email);

  /// Email já comprovado no cadastro não pode ser trocado aqui; sessão antiga sem email digita.
  late final bool _emailLocked = _initial.email.isNotEmpty;
  late String? _gender = _initial.gender;
  late bool _accepted = _initial.disclaimerAccepted;
  late bool _guardian = _initial.guardianAcknowledged;
  bool _showValidationHint = false;
  bool _leaving = false;
  bool _logoutFailed = false;

  DateTime? _parseDate() {
    try {
      return DateFormat('dd/MM/yyyy').parseStrict(_birthDate.text.trim());
    } on FormatException {
      return null;
    }
  }

  /// 16–17 anos (pela data local) com a data já válida: exige os responsáveis. Abaixo da
  /// idade mínima o checkbox não aparece; o bloqueio só vem do backend no Continuar.
  bool get _needsGuardian {
    final date = _parseDate();
    final today = DateUtils.dateOnly(DateTime.now());
    if (date == null || date.isAfter(today) || date.isBefore(DateTime(1900))) {
      return false;
    }
    return ageBandOf(
          ageOn(date, today),
          minAge: ref.read(minUserAgeProvider),
        ) ==
        AgeBand.minor;
  }

  late bool _guardianVisible = _needsGuardian;

  /// O backend pediu o aceite (`GUARDIAN_ACK_REQUIRED`) para a data atual, mesmo fora da
  /// faixa local (fuso no aniversário ou `min_user_age` diferente do backend).
  bool _guardianRequestedByBackend = false;

  @override
  void initState() {
    super.initState();
    _lastBirthDate = _birthDate.text;
    _birthDate.addListener(_onBirthDateChanged);
  }

  /// Some e desmarca quando a data sai da faixa 16–17.
  String _lastBirthDate = '';

  void _onBirthDateChanged() {
    if (_birthDate.text != _lastBirthDate) {
      _lastBirthDate = _birthDate.text;
      _guardianRequestedByBackend = false;
    }
    final visible = _needsGuardian || _guardianRequestedByBackend;
    if (visible == _guardianVisible) return;
    setState(() {
      _guardianVisible = visible;
      if (!visible) _guardian = false;
    });
  }

  void _onControllerChange(OnboardingState? previous, OnboardingState next) {
    final asked = next.fieldErrors.containsKey('guardian');
    if (!asked || previous?.fieldErrors.containsKey('guardian') == true) return;
    setState(() {
      _guardianRequestedByBackend = true;
      _guardianVisible = true;
    });
  }

  Future<void> _backToLogin() async {
    if (_leaving || ref.read(onboardingControllerProvider).loading) return;
    final storage = ref.read(tokenStorageProvider);
    final refresh = ref.read(authRefreshProvider);
    setState(() {
      _leaving = true;
      _logoutFailed = false;
    });
    try {
      await storage.clear();
      if (mounted) ref.invalidate(onboardingControllerProvider);
      refresh.value++;
    } catch (_) {
      if (mounted) {
        setState(() {
          _leaving = false;
          _logoutFailed = true;
        });
      }
    }
  }

  void _previous() {
    FocusScope.of(context).unfocus();
    setState(() {
      _page = 0;
      _showValidationHint = false;
    });
  }

  Future<void> _pickBirthDate() async {
    FocusScope.of(context).unfocus();
    final now = DateUtils.dateOnly(DateTime.now());
    final first = DateTime(1900);
    final current = _parseDate();
    final picked = await showDatePicker(
      context: context,
      initialDate:
          current != null && !current.isBefore(first) && !current.isAfter(now)
          ? current
          : DateTime(now.year - 30, now.month, now.day),
      firstDate: first,
      lastDate: now,
    );
    if (picked != null && mounted) {
      _birthDate.text = DateFormat('dd/MM/yyyy').format(picked);
    }
  }

  Future<void> _submit() async {
    if (_page == 1 && !_canContinuePage2) return;
    if (!_forms[_page].currentState!.validate()) {
      setState(() => _showValidationHint = true);
      return;
    }
    setState(() => _showValidationHint = false);
    FocusScope.of(context).unfocus();
    if (_page == 0) {
      setState(() => _page = 1);
      return;
    }
    final saved = await ref
        .read(onboardingControllerProvider.notifier)
        .submitProfileForm(
          name: _name.text.trim(),
          gender: _gender!,
          birthDate: _parseDate()!,
          weight: num.parse(_weight.text.replaceAll(',', '.')),
          height: num.parse(_height.text.replaceAll(',', '.')),
          email: _email.text.trim(),
          accepted: _accepted,
          guardianAcknowledged: _guardianVisible && _guardian,
          minAge: ref.read(minUserAgeProvider),
        );
    if (!saved && mounted) {
      final errors = ref.read(onboardingControllerProvider).fieldErrors;
      if (['name', 'email'].any(errors.containsKey)) _previous();
    }
  }

  bool get _canContinuePage2 => _accepted && (!_guardianVisible || _guardian);

  @override
  void dispose() {
    _birthDate.removeListener(_onBirthDateChanged);
    for (final controller in [_name, _birthDate, _weight, _height, _email]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    ref.listen<OnboardingState>(
      onboardingControllerProvider,
      _onControllerChange,
    );
    final state = ref.watch(onboardingControllerProvider);
    InputDecoration decoration(String label, String key, {String? hint}) =>
        InputDecoration(
          labelText: label,
          hintText: hint,
          errorText: context.resolveMessage(state.fieldErrors[key]),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceContainerHighest
              .withValues(alpha: 0.35),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 18,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        );
    String? positiveNumber(String? value, String error) {
      final number = num.tryParse((value ?? '').replaceAll(',', '.'));
      return number == null || !number.isFinite || number <= 0 ? error : null;
    }

    return StepScaffold(
      title: _page == 0
          ? l.onboardingProfileFormTitle
          : l.onboardingBodyFormTitle,
      subtitle: l.onboardingProfileFormSubtitle,
      loading: state.loading || _leaving,
      onBack: _page == 0 ? _backToLogin : _previous,
      backLabel: _page == 0 ? l.onboardingBackToLogin : null,
      error:
          (_logoutFailed ? l.genericError : null) ??
          state.error ??
          // O erro dos responsáveis aparece logo abaixo do card, não no rodapé.
          state.fieldErrors.entries
              .where((e) => e.key != 'guardian')
              .map((e) => e.value)
              .firstOrNull ??
          (_showValidationHint ? l.onboardingProfileFormError : null),
      buttonLabel: l.continuar,
      onContinue: _page == 0 || _canContinuePage2 ? _submit : null,
      child: AbsorbPointer(
        absorbing: state.loading || _leaving,
        child: Form(
          key: _forms[_page],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                label: l.onboardingProfileProgress(_page + 1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.onboardingProfileProgress(_page + 1)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: (_page + 1) / 2),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
              if (_page == 1) ...[
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  isExpanded: true,
                  decoration: decoration(l.profileFieldGender, 'gender'),
                  items: [
                    DropdownMenuItem(
                      value: 'Masculino',
                      child: Text(l.genderMale),
                    ),
                    DropdownMenuItem(
                      value: 'Feminino',
                      child: Text(l.genderFemale),
                    ),
                  ],
                  onChanged: (value) => setState(() => _gender = value),
                  validator: (v) => v == null ? l.errProfileGender : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _birthDate,
                  keyboardType: TextInputType.datetime,
                  textInputAction: TextInputAction.next,
                  decoration:
                      decoration(
                        l.profileFieldBirthDate,
                        'birthDate',
                        hint: 'dd/mm/yyyy',
                      ).copyWith(
                        suffixIcon: IconButton(
                          tooltip: l.onboardingPickDate,
                          onPressed: _pickBirthDate,
                          icon: const Icon(Icons.calendar_month_outlined),
                        ),
                      ),
                  inputFormatters: [_DateInputFormatter()],
                  validator: (_) =>
                      _parseDate() == null ||
                          _parseDate()!.isBefore(DateTime(1900)) ||
                          _parseDate()!.isAfter(DateTime.now())
                      ? l.errProfileBirthDate
                      : null,
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _weight,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: decoration(
                          l.profileFieldWeight,
                          'weight',
                          hint: '70',
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
                        ],
                        validator: (v) => positiveNumber(v, l.errProfileWeight),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _height,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        decoration: decoration(
                          l.profileFieldHeight,
                          'height',
                          hint: '170',
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
                        ],
                        validator: (v) => positiveNumber(v, l.errProfileHeight),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse('https://personalia.fit/legal'),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(l.disclaimerReadTerms),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _accepted,
                  onChanged: (value) =>
                      setState(() => _accepted = value ?? false),
                  title: Text(l.disclaimerCheckbox),
                ),
                if (state.fieldErrors['accepted'] != null)
                  Text(
                    context.resolveMessage(state.fieldErrors['accepted'])!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 150),
                  child: _guardianVisible
                      ? _GuardianConsent(
                          key: const Key('guardian-consent'),
                          value: _guardian,
                          error: state.fieldErrors['guardian'] == null
                              ? null
                              : context.resolveMessage(
                                  state.fieldErrors['guardian'],
                                ),
                          onChanged: (value) =>
                              setState(() => _guardian = value),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
              if (_page == 0) ...[
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  decoration: decoration(l.profileFieldName, 'name'),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? l.errProfileName : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  readOnly: _emailLocked,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration:
                      decoration(
                        l.profileFieldEmail,
                        'email',
                        hint: l.onboardingEmailHint,
                      ).copyWith(
                        suffixIcon: _emailLocked
                            ? const Icon(Icons.verified_outlined)
                            : null,
                      ),
                  validator: (v) =>
                      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                          .hasMatch((v ?? '').trim())
                      ? l.errAppAccessEmail
                      : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ciência dos responsáveis (16–17 anos). A linha inteira é a área de toque e o card é
/// anunciado ao leitor de tela quando aparece (live region).
class _GuardianConsent extends StatelessWidget {
  const _GuardianConsent({
    super.key,
    required this.value,
    required this.onChanged,
    this.error,
  });
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            hint: l.onboardingGuardianConsentAnnounce,
            child: Material(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                value: value,
                onChanged: (checked) => onChanged(checked ?? false),
                title: Text(l.onboardingGuardianConsent),
              ),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 4),
            Text(error!, style: TextStyle(color: scheme.error)),
          ],
        ],
      ),
    );
  }
}

/// Formats both typing and pasted dates while preserving the cursor position.
class _DateInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!newValue.composing.isCollapsed) return newValue;
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.substring(0, digits.length.clamp(0, 8));
    String format(String value) {
      final buffer = StringBuffer();
      for (var i = 0; i < value.length; i++) {
        if (i == 2 || i == 4) buffer.write('/');
        buffer.write(value[i]);
      }
      return buffer.toString();
    }

    final offset = newValue.selection.extentOffset.clamp(
      0,
      newValue.text.length,
    );
    final before = newValue.text
        .substring(0, offset)
        .replaceAll(RegExp(r'\D'), '');
    final cursorDigits = before.length.clamp(0, limited.length);
    final text = format(limited);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: format(limited.substring(0, cursorDigits)).length,
      ),
    );
  }
}
