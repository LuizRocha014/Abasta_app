import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius_ext.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/abasta_button.dart';
import '../../../../core/widgets/abasta_text_field.dart';
import '../../../../core/widgets/brand_logo.dart';
import '../../domain/entities/user_role.dart';
import '../controllers/login_controller.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController(text: 'joao.silva@empresa.com.br');
  final _password = TextEditingController(text: 'senha123');
  UserRole _role = UserRole.collaborator;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    ref.read(loginControllerProvider.notifier).submit(
          email: _email.text,
          password: _password.text,
          role: _role,
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.bg1,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.x5, AppSpacing.x6, AppSpacing.x5, AppSpacing.x5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandLogo(height: 40),
              const SizedBox(height: AppSpacing.x6),
              Text('Oi! Bem-vindo de volta.', style: AppType.h1),
              const SizedBox(height: AppSpacing.x1),
              Text(
                'Entre com seu e-mail e senha pra continuar.',
                style: AppType.body.copyWith(color: AppColors.fg2),
              ),
              const SizedBox(height: AppSpacing.x6),

              AbastaTextField(
                label: 'E-mail',
                icon: AppIcons.mail,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                hint: 'voce@empresa.com.br',
              ),
              const SizedBox(height: AppSpacing.x4),
              AbastaTextField(
                label: 'Senha',
                icon: AppIcons.lock,
                controller: _password,
                obscureText: true,
              ),
              const SizedBox(height: AppSpacing.x5),

              Text('Entrar como', style: AppType.small.copyWith(color: AppColors.fg1)),
              const SizedBox(height: AppSpacing.x2),
              _RoleSegment(
                value: _role,
                onChanged: (r) => setState(() => _role = r),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                _role == UserRole.collaborator
                    ? 'Você vê só seus próprios abastecimentos.'
                    : 'Você vê toda a equipe e baixa relatórios.',
                style: AppType.caption,
              ),

              if (state.error != null) ...[
                const SizedBox(height: AppSpacing.x4),
                _ErrorBanner(message: state.error!),
              ],

              const SizedBox(height: AppSpacing.x6),
              AbastaButton(
                label: 'Entrar',
                size: AbastaButtonSize.lg,
                fullWidth: true,
                iconRight: AppIcons.arrowRight,
                loading: state.loading,
                onPressed: _submit,
              ),
              const SizedBox(height: AppSpacing.x5),
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.x3,
                  children: [
                    _FootLink('Esqueci minha senha', () {}),
                    Text('·', style: AppType.body.copyWith(color: AppColors.fg3)),
                    _FootLink('Criar conta', () {}),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleSegment extends StatelessWidget {
  const _RoleSegment({required this.value, required this.onChanged});

  final UserRole value;
  final ValueChanged<UserRole> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.bg3,
        borderRadius: AppRadii.md,
      ),
      child: Row(
        children: [
          _segment(UserRole.collaborator, AppIcons.user, 'Colaborador'),
          _segment(UserRole.admin, AppIcons.briefcase, 'Gestor'),
        ],
      ),
    );
  }

  Widget _segment(UserRole role, IconData icon, String label) {
    final active = value == role;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(role),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 44,
          decoration: BoxDecoration(
            color: active ? AppColors.surface : Colors.transparent,
            borderRadius: AppRadii.sm,
            border: active ? Border.all(color: AppColors.primary) : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 16,
                  color: active ? AppColors.primary : AppColors.fg2),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppType.small.copyWith(
                  color: active ? AppColors.fg1 : AppColors.fg2,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.x3),
      decoration: BoxDecoration(
        color: AppColors.danger25,
        borderRadius: AppRadii.md,
        border: Border.all(color: AppColors.danger100),
      ),
      child: Row(
        children: [
          const Icon(AppIcons.alertCircle, size: 18, color: AppColors.danger),
          const SizedBox(width: AppSpacing.x2),
          Expanded(
            child: Text(message,
                style: AppType.small.copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

class _FootLink extends StatelessWidget {
  const _FootLink(this.label, this.onTap);
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: AppType.small.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
