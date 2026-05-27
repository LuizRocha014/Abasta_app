import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/fuel_type.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius_ext.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/abasta_button.dart';
import '../../../../core/widgets/abasta_card.dart';
import '../../../../core/widgets/abasta_text_field.dart';
import '../controllers/new_receipt_controller.dart';
import '../widgets/sample_receipt.dart';

class NewReceiptPage extends ConsumerStatefulWidget {
  const NewReceiptPage({super.key});

  @override
  ConsumerState<NewReceiptPage> createState() => _NewReceiptPageState();
}

class _NewReceiptPageState extends ConsumerState<NewReceiptPage> {
  @override
  void initState() {
    super.initState();
    // Always start a fresh registration when the flow opens.
    Future.microtask(
        () => ref.read(newReceiptControllerProvider.notifier).reset());
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(newReceiptControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.bg1,
      body: SafeArea(
        child: Column(
          children: [
            _Header(step: state.step, onBack: _close),
            Expanded(
              child: switch (state.step) {
                ReceiptStep.capture => _CaptureStep(
                    onCaptured: () => ref
                        .read(newReceiptControllerProvider.notifier)
                        .captureDone(),
                  ),
                ReceiptStep.form => _FormStep(state: state),
                ReceiptStep.done => _DoneStep(state: state, onClose: _close),
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── Header + stepper ───────────────────────────
class _Header extends StatelessWidget {
  const _Header({required this.step, required this.onBack});
  final ReceiptStep step;
  final VoidCallback onBack;

  int get _idx => switch (step) {
        ReceiptStep.capture => 0,
        ReceiptStep.form => 1,
        ReceiptStep.done => 2,
      };

  @override
  Widget build(BuildContext context) {
    const labels = ['Foto', 'Conferir', 'Pronto'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.x4, AppSpacing.x2, AppSpacing.x5, AppSpacing.x3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(AppIcons.arrowLeft, color: AppColors.fg1),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(borderRadius: AppRadii.sm),
              side: const BorderSide(color: AppColors.border1),
            ),
          ),
          const SizedBox(width: AppSpacing.x3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Novo abastecimento', style: AppType.h2),
                const SizedBox(height: AppSpacing.x2),
                Row(
                  children: [
                    for (var i = 0; i < labels.length; i++) ...[
                      _StepChip(
                        index: i,
                        label: labels[i],
                        done: i < _idx,
                        active: i <= _idx,
                      ),
                      if (i < labels.length - 1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({
    required this.index,
    required this.label,
    required this.done,
    required this.active,
  });
  final int index;
  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.fg3;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.slate100,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: done
              ? const Icon(AppIcons.check, size: 11, color: Colors.white)
              : Text('${index + 1}',
                  style: AppType.caption.copyWith(
                      color: active ? Colors.white : AppColors.fg3,
                      fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: AppType.caption
                .copyWith(color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ─────────────────────────── Step 1 · capture ───────────────────────────
class _CaptureStep extends StatelessWidget {
  const _CaptureStep({required this.onCaptured});
  final VoidCallback onCaptured;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.x5, AppSpacing.x2, AppSpacing.x5, AppSpacing.x5),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: AppRadii.lg,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.x6),
                    child: SampleReceipt(),
                  ),
                  ..._corners(),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(AppIcons.camera,
                  size: 18, color: AppColors.fg2),
              const SizedBox(width: AppSpacing.x2),
              Flexible(
                child: Text(
                  'Coloque o cupom dentro da moldura e segure firme.',
                  style: AppType.small.copyWith(color: AppColors.fg2),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _SideAction(
                  icon: AppIcons.image,
                  label: 'Da galeria',
                  onTap: onCaptured),
              GestureDetector(
                onTap: onCaptured,
                child: Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 4),
                  ),
                  child: Center(
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                          color: AppColors.primary, shape: BoxShape.circle),
                    ),
                  ),
                ),
              ),
              _SideAction(
                  icon: AppIcons.edit,
                  label: 'Digitar',
                  onTap: onCaptured),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _corners() {
    const side = BorderSide(color: AppColors.primary, width: 3);
    Widget c({bool t = false, bool b = false, bool l = false, bool r = false}) {
      return Positioned(
        top: t ? 16 : null,
        bottom: b ? 16 : null,
        left: l ? 16 : null,
        right: r ? 16 : null,
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            border: Border(
              top: t ? side : BorderSide.none,
              bottom: b ? side : BorderSide.none,
              left: l ? side : BorderSide.none,
              right: r ? side : BorderSide.none,
            ),
          ),
        ),
      );
    }

    return [
      c(t: true, l: true),
      c(t: true, r: true),
      c(b: true, l: true),
      c(b: true, r: true),
    ];
  }
}

class _SideAction extends StatelessWidget {
  const _SideAction(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadii.md,
              border: Border.all(color: AppColors.border1),
            ),
            child: Icon(icon, size: 22, color: AppColors.fg1),
          ),
          const SizedBox(height: 6),
          Text(label, style: AppType.caption),
        ],
      ),
    );
  }
}

// ─────────────────────────── Step 2 · form ───────────────────────────
class _FormStep extends ConsumerWidget {
  const _FormStep({required this.state});
  final NewReceiptState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.read(newReceiptControllerProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.x5, AppSpacing.x2, AppSpacing.x5, AppSpacing.x6),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.x3),
          decoration: BoxDecoration(
            color: AppColors.success25,
            borderRadius: AppRadii.md,
            border: Border.all(color: AppColors.success100),
          ),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                    color: AppColors.success, shape: BoxShape.circle),
                child: const Icon(AppIcons.check, size: 16, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.x3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cupom lido com sucesso',
                        style: AppType.bodyStrong),
                    Text('Confira os dados abaixo e ajuste se precisar.',
                        style: AppType.small.copyWith(color: AppColors.fg2)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x4),
        AbastaCard(
          padding: const EdgeInsets.all(AppSpacing.x5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionLabel('Onde'),
              AbastaTextField(
                label: 'Posto',
                icon: AppIcons.mapPin,
                initialValue: state.station,
                onChanged: c.setStation,
              ),
              const SizedBox(height: AppSpacing.x5),
              _SectionLabel('O quê'),
              Text('Tipo de combustível',
                  style: AppType.small.copyWith(color: AppColors.fg1)),
              const SizedBox(height: AppSpacing.x2),
              _FuelPicker(
                  selected: state.fuel, onSelect: c.setFuel),
              const SizedBox(height: AppSpacing.x5),
              _SectionLabel('Quanto'),
              _BigMoneyField(value: state.total, onChanged: c.setTotal),
              const SizedBox(height: AppSpacing.x4),
              Row(
                children: [
                  Expanded(
                    child: AbastaTextField(
                      label: 'Litros',
                      icon: AppIcons.fuel,
                      initialValue: state.liters,
                      keyboardType: TextInputType.number,
                      onChanged: c.setLiters,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.x3),
                  Expanded(
                    child: AbastaTextField(
                      label: 'Preço / litro',
                      icon: AppIcons.banknote,
                      initialValue: state.pricePerLiter,
                      keyboardType: TextInputType.number,
                      onChanged: c.setPricePerLiter,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.x5),
              _SectionLabel('Carro'),
              AbastaTextField(
                label: 'KM no painel',
                icon: AppIcons.gauge,
                hint: 'ex: 48230',
                helper: 'o número que está no painel agora',
                initialValue: state.km,
                keyboardType: TextInputType.number,
                onChanged: c.setKm,
              ),
            ],
          ),
        ),
        if (state.error != null) ...[
          const SizedBox(height: AppSpacing.x3),
          Text(state.error!,
              style: AppType.small.copyWith(color: AppColors.danger)),
        ],
        const SizedBox(height: AppSpacing.x5),
        AbastaButton(
          label: 'Salvar abastecimento',
          size: AbastaButtonSize.lg,
          icon: AppIcons.check,
          fullWidth: true,
          loading: state.saving,
          onPressed: () => c.save(),
        ),
        const SizedBox(height: AppSpacing.x2),
        Center(
          child: AbastaButton(
            label: 'Tirar foto de novo',
            variant: AbastaButtonVariant.ghost,
            onPressed: c.retakePhoto,
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
      child: Text(text.toUpperCase(),
          style: AppType.caption.copyWith(
              color: AppColors.fg3,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6)),
    );
  }
}

class _FuelPicker extends StatelessWidget {
  const _FuelPicker({required this.selected, required this.onSelect});
  final FuelType selected;
  final ValueChanged<FuelType> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.x2,
      runSpacing: AppSpacing.x2,
      children: FuelType.values.map((f) {
        final active = f == selected;
        return GestureDetector(
          onTap: () => onSelect(f),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: active ? f.color.withValues(alpha: 0.10) : AppColors.bg3,
              borderRadius: AppRadii.pill,
              border: Border.all(
                color: active ? f.color : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(AppIcons.fuel,
                    size: 16, color: active ? f.color : AppColors.fg2),
                const SizedBox(width: 6),
                Text(f.label,
                    style: AppType.small.copyWith(
                        color: active ? f.color : AppColors.fg1,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _BigMoneyField extends StatelessWidget {
  const _BigMoneyField({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x4, vertical: AppSpacing.x2),
      decoration: BoxDecoration(
        color: AppColors.bg3,
        borderRadius: AppRadii.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(r'R$',
              style: AppType.h2.copyWith(color: AppColors.fg2)),
          const SizedBox(width: 8),
          Expanded(
            child: TextFormField(
              initialValue: value,
              onChanged: onChanged,
              keyboardType: TextInputType.number,
              style: AppType.tabular(AppType.display)
                  .copyWith(fontSize: 36, height: 1.1),
              decoration: const InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────── Step 3 · done ───────────────────────────
class _DoneStep extends StatelessWidget {
  const _DoneStep({required this.state, required this.onClose});
  final NewReceiptState state;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.x5, AppSpacing.x6, AppSpacing.x5, AppSpacing.x6),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.x5),
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: AppColors.success25,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                    color: AppColors.success, shape: BoxShape.circle),
                child: const Icon(AppIcons.check, size: 38, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x5),
          Text('Pronto!', style: AppType.h1),
          const SizedBox(height: 6),
          Text(
            'Seu abastecimento foi registrado. Renata já consegue ver no painel da equipe.',
            textAlign: TextAlign.center,
            style: AppType.body.copyWith(color: AppColors.fg2),
          ),
          const SizedBox(height: AppSpacing.x6),
          AbastaCard(
            child: Column(
              children: [
                _DoneRow(
                    icon: AppIcons.mapPin, text: state.station),
                const Divider(height: AppSpacing.x5),
                _DoneRow(
                    icon: AppIcons.fuel,
                    text: '${state.fuel.label} · ${state.liters} L'),
                const Divider(height: AppSpacing.x5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: AppType.bodyStrong),
                    Text(r'R$ ' '${state.total}',
                        style: AppType.tabular(AppType.h3)
                            .copyWith(color: AppColors.primaryPress)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          AbastaButton(
            label: 'Voltar para início',
            size: AbastaButtonSize.lg,
            icon: AppIcons.home,
            fullWidth: true,
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _DoneRow extends StatelessWidget {
  const _DoneRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.fg2),
        const SizedBox(width: AppSpacing.x3),
        Expanded(child: Text(text, style: AppType.body)),
      ],
    );
  }
}
