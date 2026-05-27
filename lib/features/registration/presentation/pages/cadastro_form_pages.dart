import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/result.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius_ext.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/abasta_button.dart';
import '../../../../core/widgets/abasta_text_field.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../domain/registration_repository.dart';
import '../registration_providers.dart';

// ───────────────────────── Scaffold compartilhado ─────────────────────────
class _CadastroScaffold extends StatelessWidget {
  const _CadastroScaffold({
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.submitting,
    required this.error,
    required this.submitLabel,
    required this.onSubmit,
  });

  final String title;
  final String subtitle;
  final List<Widget> fields;
  final bool submitting;
  final String? error;
  final String submitLabel;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg1,
      appBar: AppBar(
        title: Text(title, style: AppType.h3),
        leading: IconButton(
          icon: const Icon(AppIcons.arrowLeft, color: AppColors.fg1),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.x5, AppSpacing.x4, AppSpacing.x5, AppSpacing.x6),
        children: [
          Text(subtitle, style: AppType.body.copyWith(color: AppColors.fg2)),
          const SizedBox(height: AppSpacing.x5),
          for (final f in fields) ...[f, const SizedBox(height: AppSpacing.x4)],
          if (error != null) ...[
            _ErrorBanner(error!),
            const SizedBox(height: AppSpacing.x4),
          ],
          const SizedBox(height: AppSpacing.x2),
          AbastaButton(
            label: submitLabel,
            size: AbastaButtonSize.lg,
            icon: AppIcons.check,
            fullWidth: true,
            loading: submitting,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpacing.x3),
        decoration: BoxDecoration(
          color: AppColors.danger25,
          borderRadius: AppRadii.md,
          border: Border.all(color: AppColors.danger100),
        ),
        child: Row(children: [
          const Icon(AppIcons.alertCircle, size: 18, color: AppColors.danger),
          const SizedBox(width: AppSpacing.x2),
          Expanded(
              child: Text(message,
                  style: AppType.small.copyWith(color: AppColors.danger))),
        ]),
      );
}

/// Dropdown estilizado simples.
class _Dropdown<T> extends StatelessWidget {
  const _Dropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppType.small.copyWith(color: AppColors.fg1)),
        const SizedBox(height: AppSpacing.x2),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          style: AppType.body,
          decoration: const InputDecoration(),
        ),
      ],
    );
  }
}

/// Segmento de papel colaborador/gestor.
class _RoleSegment extends StatelessWidget {
  const _RoleSegment({required this.value, required this.onChanged});
  final String value; // 'collaborator' | 'admin'
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(String v, String label) {
      final active = v == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(v),
          child: Container(
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? AppColors.surface : Colors.transparent,
              borderRadius: AppRadii.sm,
              border: active ? Border.all(color: AppColors.primary) : null,
            ),
            child: Text(label,
                style: AppType.small.copyWith(
                  color: active ? AppColors.fg1 : AppColors.fg2,
                  fontWeight: FontWeight.w600,
                )),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Papel', style: AppType.small.copyWith(color: AppColors.fg1)),
        const SizedBox(height: AppSpacing.x2),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
              color: AppColors.bg3, borderRadius: AppRadii.md),
          child: Row(children: [
            seg('collaborator', 'Colaborador'),
            seg('admin', 'Gestor'),
          ]),
        ),
      ],
    );
  }
}

/// Helper: roda um submit e mostra sucesso (pop + snackbar) ou erro.
Future<void> _submit(
  BuildContext context,
  Future<Result<dynamic>> Function() action, {
  required String successMessage,
  required void Function(bool) setSubmitting,
  required void Function(String?) setError,
}) async {
  setSubmitting(true);
  setError(null);
  final result = await action();
  setSubmitting(false);
  result.fold(
    (f) => setError(f.message),
    (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));
      context.pop();
    },
  );
}

// ───────────────────────── Colaborador ─────────────────────────
class CollaboratorFormPage extends ConsumerStatefulWidget {
  const CollaboratorFormPage({super.key});
  @override
  ConsumerState<CollaboratorFormPage> createState() => _CollaboratorFormState();
}

class _CollaboratorFormState extends ConsumerState<CollaboratorFormPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _jobTitle = TextEditingController();
  final _phone = TextEditingController();
  String _role = 'collaborator';
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _jobTitle, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(registrationRepositoryProvider);
    return _CadastroScaffold(
      title: 'Novo colaborador',
      subtitle: 'A pessoa entra na empresa e já pode acessar o app.',
      submitting: _submitting,
      error: _error,
      submitLabel: 'Criar colaborador',
      onSubmit: () => _submit(
        context,
        () => repo.createCollaborator(
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
          role: _role,
          jobTitle: _jobTitle.text.trim().isEmpty ? null : _jobTitle.text.trim(),
          phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
        ),
        successMessage: 'Colaborador criado.',
        setSubmitting: (v) => setState(() => _submitting = v),
        setError: (e) => setState(() => _error = e),
      ),
      fields: [
        AbastaTextField(label: 'Nome completo', icon: AppIcons.user, controller: _name),
        AbastaTextField(label: 'E-mail', icon: AppIcons.mail, controller: _email, keyboardType: TextInputType.emailAddress),
        AbastaTextField(label: 'Senha inicial', icon: AppIcons.lock, controller: _password, obscureText: true),
        AbastaTextField(label: 'Cargo (opcional)', icon: AppIcons.briefcase, controller: _jobTitle),
        AbastaTextField(label: 'Telefone (opcional)', controller: _phone, keyboardType: TextInputType.phone),
        _RoleSegment(value: _role, onChanged: (v) => setState(() => _role = v)),
      ],
    );
  }
}

// ───────────────────────── Veículo ─────────────────────────
class VehicleFormPage extends ConsumerStatefulWidget {
  const VehicleFormPage({super.key, this.initial});
  final RegItem? initial;
  @override
  ConsumerState<VehicleFormPage> createState() => _VehicleFormState();
}

class _VehicleFormState extends ConsumerState<VehicleFormPage> {
  final _plate = TextEditingController();
  final _label = TextEditingController();
  final _make = TextEditingController();
  final _model = TextEditingController();
  int? _fuelTypeId;
  bool _submitting = false;
  String? _error;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final e = widget.initial?.extra;
    if (e != null) {
      _plate.text = (e['plate'] as String?) ?? '';
      _label.text = (e['label'] as String?) ?? '';
      _make.text = (e['make'] as String?) ?? '';
      _model.text = (e['model'] as String?) ?? '';
      _fuelTypeId = (e['defaultFuelTypeId'] as num?)?.toInt();
    }
  }

  @override
  void dispose() {
    for (final c in [_plate, _label, _make, _model]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(registrationRepositoryProvider);
    final fuelTypes = ref.watch(fuelTypeOptionsProvider);

    return _CadastroScaffold(
      title: _isEdit ? 'Editar veículo' : 'Novo veículo',
      subtitle: 'O veículo entra na frota e pode receber abastecimentos.',
      submitting: _submitting,
      error: _error,
      submitLabel: _isEdit ? 'Salvar veículo' : 'Adicionar veículo',
      onSubmit: () => _submit(
        context,
        () => _isEdit
            ? repo.updateVehicle(
                id: widget.initial!.id,
                plate: _plate.text.trim(),
                label: _label.text.trim().isEmpty ? null : _label.text.trim(),
                make: _make.text.trim().isEmpty ? null : _make.text.trim(),
                model: _model.text.trim().isEmpty ? null : _model.text.trim(),
                defaultFuelTypeId: _fuelTypeId,
              )
            : repo.createVehicle(
                plate: _plate.text.trim(),
                label: _label.text.trim().isEmpty ? null : _label.text.trim(),
                make: _make.text.trim().isEmpty ? null : _make.text.trim(),
                model: _model.text.trim().isEmpty ? null : _model.text.trim(),
                defaultFuelTypeId: _fuelTypeId,
              ),
        successMessage: _isEdit ? 'Veículo atualizado.' : 'Veículo adicionado.',
        setSubmitting: (v) => setState(() => _submitting = v),
        setError: (e) => setState(() => _error = e),
      ),
      fields: [
        AbastaTextField(
          label: 'Placa',
          icon: AppIcons.fuel,
          controller: _plate,
          hint: 'ABC1D23',
          inputFormatters: [
            UpperCaseTextFormatter(),
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
          ],
        ),
        AbastaTextField(label: 'Apelido (opcional)', controller: _label, hint: 'ex: Onix do João'),
        AbastaTextField(label: 'Marca (opcional)', controller: _make),
        AbastaTextField(label: 'Modelo (opcional)', controller: _model),
        fuelTypes.when(
          data: (opts) => _Dropdown<int>(
            label: 'Combustível padrão',
            value: _fuelTypeId,
            items: opts
                .map((o) =>
                    DropdownMenuItem(value: o.id, child: Text(o.label)))
                .toList(),
            onChanged: (v) => setState(() => _fuelTypeId = v),
          ),
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.x2),
            child: LinearProgressIndicator(color: AppColors.primary),
          ),
          error: (_, _) => Text('Não consegui carregar os combustíveis.',
              style: AppType.small.copyWith(color: AppColors.fg2)),
        ),
      ],
    );
  }
}

// ───────────────────────── Posto ─────────────────────────
class StationFormPage extends ConsumerStatefulWidget {
  const StationFormPage({super.key, this.initial});
  final RegItem? initial;
  @override
  ConsumerState<StationFormPage> createState() => _StationFormState();
}

class _StationFormState extends ConsumerState<StationFormPage> {
  final _name = TextEditingController();
  final _brand = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  bool _submitting = false;
  String? _error;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final e = widget.initial?.extra;
    if (e != null) {
      _name.text = (e['name'] as String?) ?? '';
      _brand.text = (e['brand'] as String?) ?? '';
      _city.text = (e['city'] as String?) ?? '';
      _state.text = (e['state'] as String?) ?? '';
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _brand, _city, _state]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(registrationRepositoryProvider);
    return _CadastroScaffold(
      title: _isEdit ? 'Editar posto' : 'Novo posto',
      subtitle: 'Postos aparecem ao registrar um abastecimento.',
      submitting: _submitting,
      error: _error,
      submitLabel: _isEdit ? 'Salvar posto' : 'Adicionar posto',
      onSubmit: () => _submit(
        context,
        () => _isEdit
            ? repo.updateStation(
                id: widget.initial!.id,
                name: _name.text.trim(),
                brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(),
                city: _city.text.trim().isEmpty ? null : _city.text.trim(),
                state: _state.text.trim().isEmpty ? null : _state.text.trim(),
              )
            : repo.createStation(
                name: _name.text.trim(),
                brand: _brand.text.trim().isEmpty ? null : _brand.text.trim(),
                city: _city.text.trim().isEmpty ? null : _city.text.trim(),
                state: _state.text.trim().isEmpty ? null : _state.text.trim(),
              ),
        successMessage: _isEdit ? 'Posto atualizado.' : 'Posto adicionado.',
        setSubmitting: (v) => setState(() => _submitting = v),
        setError: (e) => setState(() => _error = e),
      ),
      fields: [
        AbastaTextField(label: 'Nome', icon: AppIcons.mapPin, controller: _name, hint: 'Posto Shell Centro'),
        AbastaTextField(label: 'Bandeira (opcional)', controller: _brand, hint: 'Shell, Ipiranga…'),
        AbastaTextField(label: 'Cidade (opcional)', controller: _city),
        AbastaTextField(label: 'UF (opcional)', controller: _state, hint: 'SP'),
      ],
    );
  }
}

// ───────────────────────── Conta de combustível ─────────────────────────
class FuelAccountFormPage extends ConsumerStatefulWidget {
  const FuelAccountFormPage({super.key, this.initial});
  final RegItem? initial;
  @override
  ConsumerState<FuelAccountFormPage> createState() => _FuelAccountFormState();
}

class _FuelAccountFormState extends ConsumerState<FuelAccountFormPage> {
  final _distributor = TextEditingController();
  final _number = TextEditingController();
  bool _submitting = false;
  String? _error;

  bool get _isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final e = widget.initial?.extra;
    if (e != null) {
      _distributor.text = (e['distributor'] as String?) ?? '';
      _number.text = (e['accountNumber'] as String?) ?? '';
    }
  }

  @override
  void dispose() {
    _distributor.dispose();
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(registrationRepositoryProvider);
    return _CadastroScaffold(
      title: _isEdit ? 'Editar conta' : 'Nova conta de combustível',
      subtitle: 'A conta da empresa na distribuidora.',
      submitting: _submitting,
      error: _error,
      submitLabel: _isEdit ? 'Salvar conta' : 'Adicionar conta',
      onSubmit: () => _submit(
        context,
        () => _isEdit
            ? repo.updateFuelAccount(
                id: widget.initial!.id,
                distributor: _distributor.text.trim(),
                accountNumber:
                    _number.text.trim().isEmpty ? null : _number.text.trim(),
              )
            : repo.createFuelAccount(
                distributor: _distributor.text.trim(),
                accountNumber:
                    _number.text.trim().isEmpty ? null : _number.text.trim(),
              ),
        successMessage: _isEdit ? 'Conta atualizada.' : 'Conta adicionada.',
        setSubmitting: (v) => setState(() => _submitting = v),
        setError: (e) => setState(() => _error = e),
      ),
      fields: [
        AbastaTextField(label: 'Distribuidora', icon: AppIcons.banknote, controller: _distributor, hint: 'BR Distribuidora'),
        AbastaTextField(label: 'Número da conta (opcional)', controller: _number),
      ],
    );
  }
}

// ───────────────────────── Convite ─────────────────────────
class InvitationFormPage extends ConsumerStatefulWidget {
  const InvitationFormPage({super.key});
  @override
  ConsumerState<InvitationFormPage> createState() => _InvitationFormState();
}

class _InvitationFormState extends ConsumerState<InvitationFormPage> {
  final _email = TextEditingController();
  String _role = 'collaborator';
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final repo = ref.read(registrationRepositoryProvider);
    setState(() {
      _submitting = true;
      _error = null;
    });
    final result =
        await repo.createInvitation(email: _email.text.trim(), role: _role);
    if (!mounted) return;
    setState(() => _submitting = false);
    result.fold(
      (f) => setState(() => _error = f.message),
      (token) => _showToken(token),
    );
  }

  void _showToken(String token) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Convite criado'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Compartilhe este código com o convidado para ele criar a conta:',
                style: AppType.small.copyWith(color: AppColors.fg2)),
            const SizedBox(height: AppSpacing.x3),
            SelectableText(token,
                style: AppType.tabular(AppType.bodyStrong)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: token));
              Navigator.of(ctx).pop();
              context.pop();
            },
            child: const Text('Copiar e fechar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _CadastroScaffold(
      title: 'Novo convite',
      subtitle: 'Gere um código para alguém entrar na empresa.',
      submitting: _submitting,
      error: _error,
      submitLabel: 'Gerar convite',
      onSubmit: _send,
      fields: [
        AbastaTextField(label: 'E-mail do convidado', icon: AppIcons.mail, controller: _email, keyboardType: TextInputType.emailAddress),
        _RoleSegment(value: _role, onChanged: (v) => setState(() => _role = v)),
      ],
    );
  }
}

// ───────────────────────── Empresa (editar) ─────────────────────────
class CompanyFormPage extends ConsumerStatefulWidget {
  const CompanyFormPage({super.key});
  @override
  ConsumerState<CompanyFormPage> createState() => _CompanyFormState();
}

class _CompanyFormState extends ConsumerState<CompanyFormPage> {
  final _name = TextEditingController();
  final _legalName = TextEditingController();
  final _cnpj = TextEditingController();
  final _budget = TextEditingController();
  bool _filled = false;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _legalName, _cnpj, _budget]) {
      c.dispose();
    }
    super.dispose();
  }

  void _prefill(CompanyInfo c) {
    if (_filled) return;
    _filled = true;
    _name.text = c.name;
    _legalName.text = c.legalName ?? '';
    _cnpj.text = c.cnpj ?? '';
    _budget.text = c.monthlyBudget == null
        ? ''
        : c.monthlyBudget!.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.read(registrationRepositoryProvider);
    final company = ref.watch(companyInfoProvider);

    return Scaffold(
      backgroundColor: AppColors.bg1,
      appBar: AppBar(
        title: Text('Empresa', style: AppType.h3),
        leading: IconButton(
          icon: const Icon(AppIcons.arrowLeft, color: AppColors.fg1),
          onPressed: () => context.pop(),
        ),
      ),
      body: AsyncValueView<CompanyInfo>(
        value: company,
        onRetry: () => ref.invalidate(companyInfoProvider),
        data: (c) {
          _prefill(c);
          return ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.x5, AppSpacing.x4, AppSpacing.x5, AppSpacing.x6),
            children: [
              Text('Dados e orçamento da empresa.',
                  style: AppType.body.copyWith(color: AppColors.fg2)),
              const SizedBox(height: AppSpacing.x5),
              AbastaTextField(label: 'Nome', icon: AppIcons.briefcase, controller: _name),
              const SizedBox(height: AppSpacing.x4),
              AbastaTextField(label: 'Razão social (opcional)', controller: _legalName),
              const SizedBox(height: AppSpacing.x4),
              AbastaTextField(label: 'CNPJ (opcional)', controller: _cnpj, keyboardType: TextInputType.number),
              const SizedBox(height: AppSpacing.x4),
              AbastaTextField(label: 'Orçamento mensal R\$ (opcional)', controller: _budget, keyboardType: TextInputType.number),
              const SizedBox(height: AppSpacing.x4),
              if (_error != null) ...[
                _ErrorBanner(_error!),
                const SizedBox(height: AppSpacing.x4),
              ],
              AbastaButton(
                label: 'Salvar empresa',
                size: AbastaButtonSize.lg,
                icon: AppIcons.check,
                fullWidth: true,
                loading: _submitting,
                onPressed: () => _submit(
                  context,
                  () => repo.updateCompany(
                    name: _name.text.trim(),
                    legalName: _legalName.text.trim().isEmpty ? null : _legalName.text.trim(),
                    cnpj: _cnpj.text.trim().isEmpty ? null : _cnpj.text.trim(),
                    monthlyBudget: double.tryParse(_budget.text.replaceAll('.', '').replaceAll(',', '.')),
                  ),
                  successMessage: 'Empresa atualizada.',
                  setSubmitting: (v) => setState(() => _submitting = v),
                  setError: (e) => setState(() => _error = e),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Formatter: deixa o texto em maiúsculas (placas).
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) =>
      TextEditingValue(text: newValue.text.toUpperCase(), selection: newValue.selection);
}
