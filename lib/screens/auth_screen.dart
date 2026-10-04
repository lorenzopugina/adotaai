import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_session.dart';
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
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _isOng = false; // false = Adotante | true = Abrigo/ONG
  bool _isSignup = false; // false = Entrar | true = Criar conta
  bool _roleInitialized = false;
  bool _acceptTerms = false;
  String? _orgType;

  static const _orgTypes = [
    'ONG de proteção animal',
    'Abrigo municipal',
    'Protetor independente',
    'Clínica / Pet shop parceiro',
  ];

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_roleInitialized) return;

    final role = ModalRoute.of(context)?.settings.arguments as AuthRole?;
    if (role != null) {
      _isOng = role == AuthRole.shelter;
    }
    _fillDemoCredentials();
    _roleInitialized = true;
  }

  void _fillDemoCredentials() {
    _emailCtrl.text = _isOng ? 'ong.patinhas@demo.com' : 'adotante@demo.com';
    _passCtrl.text = 'AdotaAi123';
  }

  void _clearCredentials() {
    _emailCtrl.clear();
    _passCtrl.clear();
  }

  void _selectRole(bool isOng) {
    setState(() {
      _isOng = isOng;
      if (!_isSignup) _fillDemoCredentials();
    });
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
    AppSessionScope.of(context)
        .login(_isOng ? AuthRole.shelter : AuthRole.adopter);
    showAppSnack(
      context,
      _isSignup ? 'Conta criada com sucesso!' : 'Login realizado!',
    );
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  onChanged: (i) => setState(() {
                    _isSignup = i == 1;
                    if (_isSignup) {
                      _clearCredentials();
                    } else {
                      _fillDemoCredentials();
                    }
                  }),
                ),
                const SizedBox(height: 24),
                ..._fields(),
                const SizedBox(height: 8),
                ElevatedButton(onPressed: _submit, child: Text(_buttonLabel)),
              ],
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
          onTap: () => _selectRole(false),
          icon: Icons.person_outline,
          title: 'Adotante',
          subtitle: 'Quero adotar um animal',
        ),
        const SizedBox(width: 12),
        card(
          selected: _isOng,
          onTap: () => _selectRole(true),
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
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () =>
                showAppSnack(context, 'Enviamos um link de recuperação (demo)'),
            child: const Text('Esqueci minha senha'),
          ),
        ),
      ];
    }

    // ---------- CADASTRO ADOTANTE ----------
    if (!_isOng) {
      return [
        const AppTextField(label: 'Nome completo', hint: 'Ana Paula Ferreira'),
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
      const AppTextField(
        label: 'Nome da organização',
        hint: 'ONG Patinhas Felizes',
      ),
      AppTextField(
        label: 'CNPJ',
        hint: '00.000.000/0001-00',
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
      const AppTextField(label: 'Nome do responsável', hint: 'Carla Mendes'),
      AppTextField(
        label: 'Telefone / WhatsApp',
        hint: '(11) 99999-0000',
        keyboardType: TextInputType.phone,
      ),
      AppTextField(
        label: 'Animais sob cuidados (aprox.)',
        hint: 'Ex: 35',
        isRequired: false,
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
