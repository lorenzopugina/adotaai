import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../models/app_user.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();

  // controllers
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _orgNameCtrl = TextEditingController();
  final _cnpjCtrl = TextEditingController();
  final _respCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _animalsCtrl = TextEditingController();

  bool _isOng = false; // false = Adotante | true = Abrigo/ONG
  bool _isSignup = false; // false = Entrar | true = Criar conta
  bool _acceptTerms = false;
  bool _roleInitialized = false;
  String? _orgType;

  static const _orgTypes = [
    'ONG de proteção animal',
    'Abrigo municipal',
    'Protetor independente',
    'Clínica / Pet shop parceiro',
  ];

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _emailCtrl,
      _passCtrl,
      _orgNameCtrl,
      _cnpjCtrl,
      _respCtrl,
      _phoneCtrl,
      _animalsCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_roleInitialized) return;
    // A tela pode abrir já com o perfil escolhido (ex.: "Cadastrar animal").
    final role = ModalRoute.of(context)?.settings.arguments;
    if (role is AuthRole) {
      _isOng = role == AuthRole.shelter;
    }
    _roleInitialized = true;
  }

  String get _title {
    if (!_isSignup) {
      return _isOng ? 'Entrar como abrigo' : 'Bem-vindo de volta!';
    }
    return _isOng ? 'Cadastrar abrigo ou ONG' : 'Criar conta de adotante';
  }

  String get _subtitle {
    if (!_isSignup) return 'Acesse sua conta para continuar';
    return _isOng
        ? 'Cadastre sua organização e conecte animais a adotantes'
        : 'Crie sua conta e encontre seu novo melhor amigo';
  }

  String get _buttonLabel {
    if (!_isSignup) return 'Entrar';
    return _isOng ? 'Cadastrar organização' : 'Criar conta';
  }

  String? _passwordValidator(String? v) {
    if (v == null || v.isEmpty) return 'Campo obrigatório';
    if (v.length < 8) return 'Mínimo 8 caracteres';
    return null;
  }

  String? _emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) return 'Campo obrigatório';
    if (!v.contains('@')) return 'E-mail inválido';
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_isSignup && !_acceptTerms) {
      showAppSnack(context, 'Aceite os termos para continuar');
      return;
    }

    final bloc = context.read<AuthBloc>();
    if (!_isSignup) {
      bloc.add(AuthLoginRequested(_emailCtrl.text, _passCtrl.text));
      return;
    }

    final user = AppUser(
      uid: '',
      name: (_isOng ? _respCtrl.text : _nameCtrl.text).trim(),
      email: _emailCtrl.text.trim(),
      role: _isOng ? AuthRole.shelter : AuthRole.adopter,
      phone: _isOng ? _phoneCtrl.text.trim() : null,
      orgName: _isOng ? _orgNameCtrl.text.trim() : null,
      cnpj: _isOng ? _cnpjCtrl.text.trim() : null,
      orgType: _isOng ? _orgType : null,
      animalsCount: _isOng ? int.tryParse(_animalsCtrl.text) : null,
    );
    bloc.add(AuthSignUpRequested(user, _passCtrl.text));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      // reage a erro ou a "acabou de logar"
      listenWhen: (prev, curr) =>
          curr.error != null || (prev.user == null && curr.user != null),
      listener: (context, state) {
        if (state.error != null) {
          showAppSnack(context, state.error!);
          return;
        }
        showAppSnack(
          context,
          _isSignup
              ? 'Conta criada com sucesso!'
              : 'Bem-vindo(a), ${state.user!.displayName}!',
        );
        Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
      },
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppMenuButton(),
                  const BackLink(),
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.sand,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.pets,
                        color: AppColors.terracotta,
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _title,
                    textAlign: TextAlign.center,
                    style: AppText.display(30),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _subtitle,
                    textAlign: TextAlign.center,
                    style: AppText.body(14, color: AppColors.brownSoft),
                  ),
                  const SizedBox(height: 24),
                  _roleSelector(),
                  const SizedBox(height: 16),
                  SegmentedSwitch(
                    options: const ['Entrar', 'Criar conta'],
                    selectedIndex: _isSignup ? 1 : 0,
                    onChanged: (i) => setState(() => _isSignup = i == 1),
                  ),
                  const SizedBox(height: 24),
                  ..._fields(),
                  const SizedBox(height: 8),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) => ElevatedButton(
                      onPressed: state.loading ? null : _submit,
                      child: state.loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(_buttonLabel),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleSelector() {
    Widget card({
      required bool selected,
      required VoidCallback onTap,
      required IconData icon,
      required String title,
      required String subtitle,
    }) {
      return Expanded(
        child: OptionCard(
          selected: selected,
          onTap: onTap,
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: selected ? AppColors.terracotta : AppColors.sand,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: selected ? Colors.white : AppColors.brownSoft,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppText.body(
                        13,
                        weight: FontWeight.w800,
                        color: selected
                            ? AppColors.terracotta
                            : AppColors.brown,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppText.body(10.5, color: AppColors.brownSoft),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        card(
          selected: !_isOng,
          onTap: () => setState(() => _isOng = false),
          icon: Icons.person_outline,
          title: 'Adotante',
          subtitle: 'Quero adotar um animal',
        ),
        const SizedBox(width: 12),
        card(
          selected: _isOng,
          onTap: () => setState(() => _isOng = true),
          icon: Icons.apartment_outlined,
          title: 'Abrigo / ONG',
          subtitle: 'Represento uma organização',
        ),
      ],
    );
  }

  List<Widget> _fields() {
    // ---------- LOGIN ----------
    if (!_isSignup) {
      return [
        AppTextField(
          label: 'E-mail',
          hint: 'voce@email.com',
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          validator: _emailValidator,
        ),
        PasswordField(
          label: 'Senha',
          hint: 'Sua senha',
          controller: _passCtrl,
          validator: (v) =>
              (v == null || v.isEmpty) ? 'Campo obrigatório' : null,
        ),
        const SizedBox(height: 4),
      ];
    }

    // ---------- CADASTRO ADOTANTE ----------
    if (!_isOng) {
      return [
        AppTextField(
          label: 'Nome completo',
          hint: 'Ana Paula Ferreira',
          controller: _nameCtrl,
        ),
        AppTextField(
          label: 'E-mail',
          hint: 'voce@email.com',
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          validator: _emailValidator,
        ),
        PasswordField(
          label: 'Senha',
          hint: 'Mínimo 8 caracteres',
          controller: _passCtrl,
          validator: _passwordValidator,
        ),
        PasswordField(
          label: 'Confirmar senha',
          hint: '••••••••',
          validator: (v) =>
              v != _passCtrl.text ? 'As senhas não coincidem' : null,
        ),
        _terms(),
      ];
    }

    // ---------- CADASTRO ABRIGO / ONG ----------
    return [
      const FormSectionHeader(
        icon: Icons.apartment_outlined,
        title: 'DADOS DA ORGANIZAÇÃO',
      ),
      AppTextField(
        label: 'Nome da organização',
        hint: 'ONG Patinhas Felizes',
        controller: _orgNameCtrl,
      ),
      AppTextField(
        label: 'CNPJ',
        hint: '00.000.000/0001-00',
        controller: _cnpjCtrl,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9./-]')),
        ],
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const FieldLabel('Tipo de organização', isRequired: true),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _orgType,
              isExpanded: true,
              hint: Text('Selecione...', style: AppText.body(14)),
              icon: const Icon(Icons.keyboard_arrow_down),
              items: [
                for (final t in _orgTypes)
                  DropdownMenuItem(
                    value: t,
                    child: Text(t, style: AppText.body(14.5)),
                  ),
              ],
              onChanged: (v) => setState(() => _orgType = v),
              validator: (v) => v == null ? 'Selecione uma opção' : null,
            ),
          ],
        ),
      ),
      AppTextField(
        label: 'Nome do responsável',
        hint: 'Carla Mendes',
        controller: _respCtrl,
      ),
      AppTextField(
        label: 'Telefone / WhatsApp',
        hint: '(11) 99999-0000',
        controller: _phoneCtrl,
        keyboardType: TextInputType.phone,
      ),
      AppTextField(
        label: 'Animais sob cuidados (aprox.)',
        hint: 'Ex: 35',
        isRequired: false,
        controller: _animalsCtrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      ),
      const FormSectionHeader(icon: Icons.lock_outline, title: 'ACESSO'),
      AppTextField(
        label: 'E-mail',
        hint: 'contato@suaong.org',
        controller: _emailCtrl,
        keyboardType: TextInputType.emailAddress,
        validator: _emailValidator,
      ),
      PasswordField(
        label: 'Senha',
        hint: 'Mínimo 8 caracteres',
        controller: _passCtrl,
        validator: _passwordValidator,
      ),
      PasswordField(
        label: 'Confirmar senha',
        hint: '••••••••',
        validator: (v) =>
            v != _passCtrl.text ? 'As senhas não coincidem' : null,
      ),
      _terms(),
    ];
  }

  Widget _terms() => CheckRow(
    text: 'Li e concordo com os Termos de Uso e a Política de Privacidade',
    value: _acceptTerms,
    onChanged: (v) => setState(() => _acceptTerms = v),
  );
}
