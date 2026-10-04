import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/pet.dart';
import '../routes.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'confirmation_screen.dart';

class RegisterPetScreen extends StatefulWidget {
  const RegisterPetScreen({super.key});

  @override
  State<RegisterPetScreen> createState() => _RegisterPetScreenState();
}

class _RegisterPetScreenState extends State<RegisterPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _shelterCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  PetType? _type;
  PetSize? _size;
  int _ageUnit = 1; // 0 = meses | 1 = anos
  double _energy = 3;
  bool _vaccinated = false;
  bool _neutered = false;
  bool _highlight = false;

  static const _types = [
    (PetType.dog, '🐶', 'Cachorro'),
    (PetType.cat, '🐱', 'Gato'),
    (PetType.rabbit, '🐰', 'Coelho'),
    (PetType.bird, '🐦', 'Pássaro'),
    (PetType.other, '🐾', 'Outro'),
  ];

  static const _energyLabels = [
    'Muito calmo',
    'Calmo',
    'Equilibrado',
    'Ativo',
    'Muito ativo',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _shelterCtrl.dispose();
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_type == null) {
      showAppSnack(context, 'Selecione o tipo de animal');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    if (_size == null) {
      showAppSnack(context, 'Selecione o porte do animal');
      return;
    }

    final name = _nameCtrl.text.trim();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Cadastrar $name?', style: AppText.display(22)),
        content: Text(
          'O animal ficará visível para adotantes de todo o Brasil assim que o cadastro for aprovado.',
          style: AppText.body(14, color: AppColors.brownSoft, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Revisar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
            child: const Text('Cadastrar'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.confirmation,
        arguments: ConfirmationArgs(
          type: ConfirmationType.petRegistered,
          petName: name,
          shelter: _shelterCtrl.text.trim(),
        ),
      );
    }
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              const AppMenuButton(),
              const BackLink(),
                const SizedBox(height: 8),
                _header(),
                const SizedBox(height: 28),
                _photoPicker(),
                const SizedBox(height: 22),
                const FieldLabel('Tipo de animal', isRequired: true),
                const SizedBox(height: 8),
                _typeGrid(),
                const SizedBox(height: 20),
                AppTextField(
                  label: 'Nome do animal',
                  hint: 'Ex: Bolota',
                  controller: _nameCtrl,
                ),
                AppTextField(
                  label: 'Abrigo / ONG responsável',
                  hint: 'Ex: ONG Patinhas',
                  controller: _shelterCtrl,
                ),
                _ageRow(),
                AppTextField(
                  label: 'Peso aproximado (kg)',
                  hint: 'Ex: 8.5',
                  isRequired: false,
                  controller: _weightCtrl,
                  suffixText: 'kg',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                ),
                const FieldLabel('Porte', isRequired: true),
                const SizedBox(height: 8),
                _sizeSelector(),
                const SizedBox(height: 24),
                const FormSectionHeader(
                  icon: Icons.favorite_border,
                  title: 'SOBRE O ANIMAL',
                ),
                _energySlider(),
                Row(
                  children: [
                    Expanded(
                      child: CheckRow(
                        text: 'Vacinado',
                        value: _vaccinated,
                        onChanged: (v) => setState(() => _vaccinated = v),
                      ),
                    ),
                    Expanded(
                      child: CheckRow(
                        text: 'Castrado',
                        value: _neutered,
                        onChanged: (v) => setState(() => _neutered = v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                AppTextField(
                  label: 'Descrição',
                  hint: 'Conte a personalidade e a história do animal...',
                  isRequired: false,
                  maxLines: 4,
                  controller: _descCtrl,
                ),
                SwitchRow(
                  title: 'Destacar na página inicial',
                  subtitle: 'Animais em destaque recebem mais visibilidade',
                  value: _highlight,
                  onChanged: (v) => setState(() => _highlight = v),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Cadastrar animal'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.sand,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.pets, color: AppColors.terracotta),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cadastrar animal para adoção',
                  style: AppText.display(26)),
              const SizedBox(height: 6),
              Text(
                'Preencha as informações do animal para conectá-lo a adotantes.',
                style: AppText.body(13.5, color: AppColors.brownSoft),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _photoPicker() {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () =>
          showAppSnack(context, 'O envio de fotos será ativado em breve'),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: AppColors.sand.withOpacity(0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border, width: 1.4),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_a_photo_outlined,
                color: AppColors.terracotta, size: 28),
            const SizedBox(height: 6),
            Text(
              'Adicionar foto do animal',
              style: AppText.body(13.5, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeGrid() {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.3,
      children: [
        for (final t in _types)
          OptionCard(
            selected: _type == t.$1,
            onTap: () => setState(() => _type = t.$1),
            padding: const EdgeInsets.all(8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(t.$2, style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 4),
                Text(t.$3,
                    style: AppText.body(12, weight: FontWeight.w700)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _ageRow() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FieldLabel('Idade', isRequired: true),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: _ageCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppText.body(14.5),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Obrigatório' : null,
                  decoration: const InputDecoration(hintText: 'Ex: 2'),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 150,
                child: SegmentedSwitch(
                  height: 56,
                  options: const ['meses', 'anos'],
                  selectedIndex: _ageUnit,
                  onChanged: (i) => setState(() => _ageUnit = i),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sizeSelector() {
    const sizes = [
      (PetSize.small, 'até 10 kg', 16.0),
      (PetSize.medium, '10 a 25 kg', 22.0),
      (PetSize.large, '+ de 25 kg', 28.0),
    ];
    return Row(
      children: [
        for (var i = 0; i < sizes.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: OptionCard(
              selected: _size == sizes[i].$1,
              onTap: () => setState(() => _size = sizes[i].$1),
              child: Column(
                children: [
                  Icon(
                    Icons.pets,
                    size: sizes[i].$3,
                    color: _size == sizes[i].$1
                        ? AppColors.terracotta
                        : AppColors.brownSoft,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    sizes[i].$1.label,
                    style: AppText.body(13, weight: FontWeight.w800),
                  ),
                  Text(
                    sizes[i].$2,
                    style: AppText.body(10.5, color: AppColors.brownSoft),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _energySlider() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Nível de energia',
                  style: AppText.body(14, weight: FontWeight.w700)),
              Text(
                _energyLabels[_energy.round() - 1],
                style: AppText.body(
                  13,
                  color: AppColors.terracotta,
                  weight: FontWeight.w800,
                ),
              ),
            ],
          ),
          Slider(
            value: _energy,
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: (v) => setState(() => _energy = v),
          ),
        ],
      ),
    );
  }
}
