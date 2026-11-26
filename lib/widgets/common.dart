import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../models/app_user.dart';
import '../models/pet.dart';
import '../routes.dart';
import '../theme/app_theme.dart';

/// Logo "Adota Aí"
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 22});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.pets, color: AppColors.terracotta, size: size + 2),
        const SizedBox(width: 8),
        Text('Adota Aí', style: AppText.display(size)),
      ],
    );
  }
}

/// Sai da conta (Firebase Auth) e volta para a Home.
void appLogout(BuildContext context) {
  context.read<AuthBloc>().add(const AuthLogoutRequested());
  Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  showAppSnack(context, 'Você saiu da conta');
}

class AppNavigationDrawer extends StatelessWidget {
  const AppNavigationDrawer({super.key});

  void _go(BuildContext context, String route, {Object? arguments}) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed(route, arguments: arguments);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final isLoggedIn = user != null;
    final isAdopter = user?.role == AuthRole.adopter;
    final isShelter = user?.role == AuthRole.shelter;

    return Drawer(
      backgroundColor: AppColors.cream,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: AppLogo(size: 26),
            ),
            if (user != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: Text(
                  'Olá, ${user.displayName}',
                  style: AppText.body(14, color: AppColors.brownSoft),
                ),
              ),
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Início'),
              onTap: () =>
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false),
            ),
            ListTile(
              leading: const Icon(Icons.pets_outlined),
              title: const Text('Ver animais'),
              onTap: () => _go(context, AppRoutes.pets),
            ),
            const Divider(indent: 16, endIndent: 16),
            ListTile(
              leading: const Icon(Icons.favorite_border),
              title: const Text('Quero adotar'),
              enabled: !isShelter,
              onTap: isShelter
                  ? null
                  : () => isLoggedIn
                        ? _go(
                            context,
                            AppRoutes.pets,
                            arguments: PetStatus.available,
                          )
                        : _go(
                            context,
                            AppRoutes.auth,
                            arguments: AuthRole.adopter,
                          ),
            ),
            ListTile(
              leading: const Icon(Icons.add_business_outlined),
              title: const Text('Cadastrar animal'),
              enabled: !isAdopter,
              onTap: isAdopter
                  ? null
                  : () => isLoggedIn
                        ? _go(context, AppRoutes.registerPet)
                        : _go(
                            context,
                            AppRoutes.auth,
                            arguments: AuthRole.shelter,
                          ),
            ),
            const Divider(indent: 16, endIndent: 16),
            if (isLoggedIn) ...[
              ListTile(
                leading: const Icon(Icons.account_circle_outlined),
                title: Text(isShelter ? 'Meus animais' : 'Meus interesses'),
                onTap: () => _go(context, AppRoutes.account),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sair'),
                onTap: () => appLogout(context),
              ),
            ] else
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Entrar / Criar conta'),
                onTap: () => _go(context, AppRoutes.auth),
              ),
          ],
        ),
      ),
    );
  }
}

class AppMenuButton extends StatelessWidget {
  const AppMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Builder(
        builder: (context) => IconButton(
          tooltip: 'Abrir menu',
          icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
    );
  }
}

/// AppBar com logo à esquerda e ação (Entrar / Minha conta) à direita.
class AdotaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AdotaAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;

    return AppBar(
      automaticallyImplyLeading: true,
      titleSpacing: 20,
      title: InkWell(
        onTap: () =>
            Navigator.of(context)
                .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false),
        child: const AppLogo(),
      ),
      actions: [
        if (user != null)
          PopupMenuButton<String>(
            tooltip: 'Perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (value) {
              if (value == 'account') {
                Navigator.of(context).pushNamed(AppRoutes.account);
              } else if (value == 'logout') {
                appLogout(context);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'account',
                child: Text(
                  user.isShelter ? 'Meus animais' : 'Meus interesses',
                ),
              ),
              const PopupMenuItem(value: 'logout', child: Text('Sair')),
            ],
          )
        else
          TextButton.icon(
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.auth),
            icon: const Icon(Icons.person_outline, size: 18),
            label: const Text('Entrar'),
          ),
        const SizedBox(width: 12),
      ],
    );
  }
}

class BackLink extends StatelessWidget {
  const BackLink({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => Navigator.of(context).maybePop(),
        icon: const Icon(Icons.arrow_back, size: 18),
        label: Text('Voltar', style: AppText.body(14, weight: FontWeight.w600)),
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.isRequired = false});
  final String text;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: text,
        style: AppText.body(13, weight: FontWeight.w700),
        children: isRequired
            ? const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.terracotta),
                ),
              ]
            : null,
      ),
    );
  }
}

/// Campo de texto com rótulo acima (TextFormField).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.isRequired = true,
    this.keyboardType,
    this.obscure = false,
    this.maxLines = 1,
    this.suffixText,
    this.suffix,
    this.controller,
    this.validator,
    this.inputFormatters,
    this.bottomPadding = 16,
  });

  final String label;
  final String? hint;
  final bool isRequired;
  final TextInputType? keyboardType;
  final bool obscure;
  final int maxLines;
  final String? suffixText;
  final Widget? suffix;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final List<TextInputFormatter>? inputFormatters;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FieldLabel(label, isRequired: isRequired),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscure,
            maxLines: maxLines,
            inputFormatters: inputFormatters,
            style: AppText.body(14.5),
            validator:
                validator ??
                (isRequired
                    ? (v) => (v == null || v.trim().isEmpty)
                          ? 'Campo obrigatório'
                          : null
                    : null),
            decoration: InputDecoration(
              hintText: hint,
              suffixText: suffixText,
              suffixStyle: AppText.body(14, color: AppColors.brownSoft),
              suffixIcon: suffix,
            ),
          ),
        ],
      ),
    );
  }
}

/// Campo de senha com botão de mostrar/ocultar.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hide = true;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      hint: widget.hint,
      obscure: _hide,
      controller: widget.controller,
      validator: widget.validator,
      suffix: IconButton(
        icon: Icon(
          _hide ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          size: 20,
          color: AppColors.brownSoft,
        ),
        onPressed: () => setState(() => _hide = !_hide),
      ),
    );
  }
}

/// "Switch" segmentado (ex.: Entrar | Criar conta, meses | anos).
class SegmentedSwitch extends StatelessWidget {
  const SegmentedSwitch({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
    this.height = 48,
  });

  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: height - 8,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selectedIndex
                        ? Colors.white
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: i == selectedIndex
                        ? [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    options[i],
                    style: AppText.body(
                      14,
                      weight: FontWeight.w800,
                      color: i == selectedIndex
                          ? AppColors.brown
                          : AppColors.brownSoft,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Cartão selecionável (usado como "radio button" visual).
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: padding,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.terracotta.withOpacity(0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.terracotta : AppColors.border,
            width: selected ? 1.6 : 1.2,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Pílula de filtro.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor = AppColors.terracotta,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? selectedColor : AppColors.sand,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppText.body(
                13.5,
                weight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.brown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Título de seção de formulário (ícone + texto + linha).
class FormSectionHeader extends StatelessWidget {
  const FormSectionHeader({super.key, required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.sand,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 14, color: AppColors.terracotta),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: AppText.body(
              12,
              color: AppColors.terracotta,
              weight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Divider(color: AppColors.border, height: 1)),
        ],
      ),
    );
  }
}

/// Linha "Switch" com título e descrição.
class SwitchRow extends StatelessWidget {
  const SwitchRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.body(14, weight: FontWeight.w700)),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppText.body(12, color: AppColors.brownSoft),
                  ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// Linha com Checkbox e texto.
class CheckRow extends StatelessWidget {
  const CheckRow({
    super.key,
    required this.text,
    required this.value,
    required this.onChanged,
  });

  final String text;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
            Expanded(
              child: Text(
                text,
                style: AppText.body(13.5, color: AppColors.brownSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void showAppSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// dd/mm/aaaa
String formatDate(DateTime? d) {
  if (d == null) return '';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year}';
}
