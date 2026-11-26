import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_bloc.dart';
import '../bloc/interest_bloc.dart';
import '../models/interest.dart';
import '../models/pet.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/pet_image.dart';
import 'confirmation_screen.dart';

class AdoptionInterestScreen extends StatefulWidget {
  const AdoptionInterestScreen({super.key});

  @override
  State<AdoptionInterestScreen> createState() => _AdoptionInterestScreenState();
}

class _AdoptionInterestScreenState extends State<AdoptionInterestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();

  int? _housing; // 0 = casa | 1 = apartamento
  bool? _hadPets; // true = sim | false = não
  double _hoursAtHome = 8;
  bool _condoAllowsPets = false;
  bool _contactByWhatsapp = true;
  bool _acceptTerms = false;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // Usa os dados do usuário logado (cada usuário vê o seu perfil).
    final user = context.read<AuthBloc>().state.user;
    _nameCtrl.text = user?.name ?? '';
    _phoneCtrl.text = user?.phone ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit(Pet pet) async {
    if (!_formKey.currentState!.validate()) return;
    if (_housing == null) {
      showAppSnack(context, 'Informe o tipo de moradia');
      return;
    }
    if (_hadPets == null) {
      showAppSnack(context, 'Informe se já teve outros animais');
      return;
    }
    if (!_acceptTerms) {
      showAppSnack(context, 'Aceite o termo de adoção responsável');
      return;
    }

    // BottomSheet de confirmação
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Enviar interesse por ${pet.name}?',
                textAlign: TextAlign.center,
                style: AppText.display(22),
              ),
              const SizedBox(height: 8),
              Text(
                'Seus dados serão enviados para ${pet.shelter}. Você poderá ser contatado em breve.',
                textAlign: TextAlign.center,
                style: AppText.body(
                  14,
                  color: AppColors.brownSoft,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(ctx).pop(false),
                      child: const Text('Revisar'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(ctx).pop(true),
                      child: const Text('Enviar'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    final user = context.read<AuthBloc>().state.user!;
    final interest = Interest(
      petId: pet.id,
      petName: pet.name,
      shelter: pet.shelter,
      ownerId: pet.ownerId,
      adopterId: user.uid,
      adopterName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      housing: _housing == 0 ? 'Casa' : 'Apartamento',
      hadPets: _hadPets!,
      hoursAtHome: _hoursAtHome.round(),
      condoAllowsPets: _housing == 1 && _condoAllowsPets,
      contactByWhatsapp: _contactByWhatsapp,
      reason: _reasonCtrl.text.trim(),
    );

    setState(() => _sending = true);
    context.read<InterestBloc>().add(InterestSent(interest));
  }

  @override
  Widget build(BuildContext context) {
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is! Pet) {
      return Scaffold(
        appBar: const AdotaAppBar(),
        drawer: const AppNavigationDrawer(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Escolha um animal primeiro',
                  style: AppText.display(24),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pushReplacementNamed(
                    AppRoutes.pets,
                    arguments: PetStatus.available,
                  ),
                  child: const Text('Ver animais disponíveis'),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final pet = arg;

    return BlocListener<InterestBloc, InterestState>(
      listenWhen: (prev, curr) => prev.op != curr.op,
      listener: (context, state) {
        if (!_sending) return;
        if (state.op == InterestOp.saved) {
          Navigator.of(context).pushReplacementNamed(
            AppRoutes.confirmation,
            arguments: ConfirmationArgs(
              type: ConfirmationType.interestSent,
              petName: pet.name,
              shelter: pet.shelter,
              photo: pet.photo,
            ),
          );
        } else if (state.op == InterestOp.failed) {
          setState(() => _sending = false);
          showAppSnack(context, state.error ?? 'Erro ao enviar o interesse.');
        }
      },
      child: Scaffold(
        drawer: const AppNavigationDrawer(),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppMenuButton(),
                  const BackLink(),
                  const SizedBox(height: 8),
                  _petHeader(pet),
                  const SizedBox(height: 28),
                  Text('Seus dados de contato', style: AppText.display(30)),
                  const SizedBox(height: 8),
                  Text(
                    'Preencha as informações abaixo. O abrigo vai analisar seu perfil e entrar em contato com você.',
                    style: AppText.body(
                      14,
                      color: AppColors.brownSoft,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  AppTextField(
                    label: 'Nome completo',
                    hint: 'Maria Oliveira Santos',
                    controller: _nameCtrl,
                  ),
                  AppTextField(
                    label: 'Telefone / WhatsApp',
                    hint: '(11) 99999-0000',
                    keyboardType: TextInputType.phone,
                    controller: _phoneCtrl,
                  ),
                  AppTextField(
                    label: 'Endereço (Cidade / Bairro)',
                    hint: 'São Paulo — Vila Madalena',
                    controller: _addressCtrl,
                  ),
                  const FieldLabel('Tipo de moradia', isRequired: true),
                  const SizedBox(height: 8),
                  _housingSelector(),
                  if (_housing == 1) ...[
                    const SizedBox(height: 12),
                    SwitchRow(
                      title: 'Meu condomínio permite animais',
                      subtitle: 'O abrigo pode pedir um comprovante',
                      value: _condoAllowsPets,
                      onChanged: (v) => setState(() => _condoAllowsPets = v),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const FieldLabel(
                    'Já teve outros animais de estimação?',
                    isRequired: true,
                  ),
                  const SizedBox(height: 8),
                  _yesNoSelector(),
                  const SizedBox(height: 20),
                  _hoursSlider(),
                  AppTextField(
                    label: 'Por que você quer adotar ${pet.name}?',
                    hint:
                        'Conte um pouco sobre você e por que ${pet.name} seria um bom companheiro...',
                    maxLines: 4,
                    controller: _reasonCtrl,
                  ),
                  SwitchRow(
                    title: 'Posso ser contatado pelo WhatsApp',
                    subtitle: 'Se desligado, o abrigo usará o e-mail',
                    value: _contactByWhatsapp,
                    onChanged: (v) => setState(() => _contactByWhatsapp = v),
                  ),
                  CheckRow(
                    text: 'Li e concordo com o termo de adoção responsável (cuidar, vacinar e nunca abandonar).',
                    value: _acceptTerms,
                    onChanged: (v) => setState(() => _acceptTerms = v),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _sending ? null : () => _submit(pet),
                      child: _sending
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Enviar interesse'),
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

  Widget _petHeader(Pet pet) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.brown.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          PetImage(
            source: pet.photo,
            emoji: pet.type.emoji,
            width: 64,
            height: 64,
            borderRadius: BorderRadius.circular(14),
            iconSize: 28,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'INTERESSE EM ADOTAR',
                  style: AppText.body(
                    10.5,
                    color: AppColors.terracotta,
                    weight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
                Text(pet.name, style: AppText.display(22)),
                Text(
                  '${pet.breed} · ${pet.age} · ${pet.shelter}',
                  style: AppText.body(12.5, color: AppColors.brownSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _housingSelector() {
    Widget option(int index, IconData icon, String label) => Expanded(
      child: OptionCard(
        selected: _housing == index,
        onTap: () => setState(() => _housing = index),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: _housing == index
                  ? AppColors.terracotta
                  : AppColors.brownSoft,
            ),
            const SizedBox(width: 8),
            Text(label, style: AppText.body(14, weight: FontWeight.w700)),
          ],
        ),
      ),
    );

    return Row(
      children: [
        option(0, Icons.home_outlined, 'Casa'),
        const SizedBox(width: 12),
        option(1, Icons.apartment_outlined, 'Apartamento'),
      ],
    );
  }

  Widget _yesNoSelector() {
    Widget option(bool value, String label) => Expanded(
      child: OptionCard(
        selected: _hadPets == value,
        onTap: () => setState(() => _hadPets = value),
        child: Center(
          child: Text(label, style: AppText.body(14, weight: FontWeight.w700)),
        ),
      ),
    );

    return Row(
      children: [
        option(true, 'Sim'),
        const SizedBox(width: 12),
        option(false, 'Não'),
      ],
    );
  }

  Widget _hoursSlider() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Horas por dia com alguém em casa',
                  style: AppText.body(14, weight: FontWeight.w700),
                ),
              ),
              Text(
                '${_hoursAtHome.round()} h',
                style: AppText.body(
                  14,
                  color: AppColors.terracotta,
                  weight: FontWeight.w800,
                ),
              ),
            ],
          ),
          Slider(
            value: _hoursAtHome,
            min: 0,
            max: 24,
            divisions: 24,
            label: '${_hoursAtHome.round()} h',
            onChanged: (v) => setState(() => _hoursAtHome = v),
          ),
        ],
      ),
    );
  }
}
