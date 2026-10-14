import 'package:flutter/material.dart';
import 'package:book_n_go/core/theme/app_colors.dart';
import 'package:book_n_go/core/theme/app_text_styles.dart';
import 'package:book_n_go/features/home/domain/trip_proposal.dart';

/// Formulario de propuesta. Vive encima del inicio, sin cambiar de ruta.
class DesignTripPanel extends StatefulWidget {
  const DesignTripPanel({
    super.key,
    required this.onClose,
    required this.onSubmit,
  });

  final VoidCallback onClose;
  final ValueChanged<TripProposal> onSubmit;

  @override
  State<DesignTripPanel> createState() => _DesignTripPanelState();
}

class _Experience {
  const _Experience(this.label, this.detail, this.icon);

  final String label;
  final String detail;
  final IconData icon;
}

class _Include {
  const _Include(this.label, this.icon, [this.detail]);

  final String label;
  final IconData icon;
  final String? detail;
}

class _DesignTripPanelState extends State<DesignTripPanel> {
  static const _experiences = [
    _Experience(
      'Viaje Soñado',
      'Vacaciones y experiencias memorables',
      Icons.auto_awesome,
    ),
    _Experience(
      'Cruceros',
      'Descubre varios destinos en un solo viaje',
      Icons.anchor_outlined,
    ),
    _Experience(
      'Corporativo',
      'Viajes de negocios y grupos empresariales',
      Icons.diamond_outlined,
    ),
    _Experience(
      'Eventos Premium',
      'F1, conciertos y grandes experiencias',
      Icons.star_rounded,
    ),
    _Experience(
      'Lujo',
      'Experiencias exclusivas y personalizadas',
      Icons.diamond,
    ),
  ];

  static const _includeOptions = [
    _Include('Vuelos', Icons.flight_takeoff),
    _Include('Alojamiento', Icons.home_outlined),
    _Include(
      'Traslados',
      Icons.airport_shuttle_outlined,
      'Renta de auto o transporte privado',
    ),
    _Include('Seguro de viaje', Icons.check_rounded),
    _Include('Trenes', Icons.train_outlined),
  ];

  static const _budgets = [
    'Menos de \$500',
    '\$500 – \$1,500',
    '\$1,500 – \$3,000',
    '\$3,000 – \$6,000',
    'Más de \$6,000',
    'Aún no lo defino',
  ];

  Color get _ink => AppColors.textPrimary;
  Color get _line => AppColors.surfaceVariant;

  int _step = 0;
  String? _experience;
  final _includes = <String>{};
  int _adults = 2;
  int _children = 0;
  DateTime? _date;
  bool _dateUnknown = false;
  String? _budget;
  String? _error;

  final _destination = TextEditingController();
  final _childAges = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _notes = TextEditingController();

  @override
  void dispose() {
    _destination.dispose();
    _childAges.dispose();
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _next() {
    final error = _validate();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _error = null;
      _step += 1;
    });
  }

  void _back() {
    setState(() {
      _error = null;
      _step -= 1;
    });
  }

  String? _validate() {
    switch (_step) {
      case 0:
        if (_experience == null) return 'Elige el tipo de experiencia.';
      case 1:
        if (_includes.isEmpty) return 'Elige al menos una opción.';
      case 3:
        if (_name.text.trim().isEmpty) return 'Escribe tu nombre.';
        if (_phone.text.trim().length < 8) {
          return 'Escribe un WhatsApp o teléfono de contacto.';
        }
    }
    return null;
  }

  void _submit() {
    final error = _validate();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    widget.onSubmit(_proposal());
  }

  TripProposal _proposal() {
    final when = _dateUnknown
        ? 'Aún no lo sé'
        : (_date == null ? 'Sin definir' : _formatDate(_date!));
    return TripProposal(
      experience: _experience ?? '',
      destination: _destination.text.trim(),
      travelDateLabel: when,
      dateUnknown: _dateUnknown,
      includes: _includes.toList(),
      adults: _adults,
      children: _children,
      childAges: _childAges.text.trim(),
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      budget: _budget,
      notes: _notes.text.trim(),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _pickDate() async {
    if (_dateUnknown) return;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 3),
      helpText: '¿Cuándo planeas viajar?',
      cancelText: 'Cancelar',
      confirmText: 'Listo',
    );
    if (picked == null) return;
    setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 28),
            child: child,
          ),
        );
      },
      child: Material(
        color: AppColors.surface,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(),
                const SizedBox(height: 10),
                _progress(),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                    children: [
                      Text(
                        '0${_step + 1}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.textHint,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ..._stepBody(),
                    ],
                  ),
                ),
                _footer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
      child: Row(
        children: [
          Text(
            'Diseñemos tu viaje',
            style: AppTextStyles.titleMedium.copyWith(color: _ink),
          ),
          const SizedBox(width: 6),
          Text('${_step + 1} de 4', style: AppTextStyles.bodySmall),
          const Spacer(),
          IconButton(
            onPressed: widget.onClose,
            icon: Icon(Icons.close, color: _ink),
          ),
        ],
      ),
    );
  }

  Widget _progress() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: (_step + 1) / 4,
          minHeight: 3,
          backgroundColor: _line,
          color: _ink,
        ),
      ),
    );
  }

  List<Widget> _stepBody() {
    switch (_step) {
      case 0:
        return _stepExperience();
      case 1:
        return _stepIncludes();
      case 2:
        return _stepTravelers();
      default:
        return _stepContact();
    }
  }

  List<Widget> _stepExperience() {
    return [
      Text(
        '¿Cómo imaginas tu próximo viaje?',
        style: AppTextStyles.displayMedium.copyWith(
          color: _ink,
          fontWeight: FontWeight.w800,
          height: 1.15,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Cuéntanos lo esencial. Nosotros nos encargamos de comenzar a darle forma.',
        style: AppTextStyles.bodyMedium,
      ),
      const SizedBox(height: 22),
      _question('¿Qué tipo de experiencia buscas?'),
      const SizedBox(height: 12),
      for (final item in _experiences) ...[
        _choiceCard(
          selected: _experience == item.label,
          icon: item.icon,
          title: item.label,
          detail: item.detail,
          onTap: () => setState(() => _experience = item.label),
        ),
        const SizedBox(height: 10),
      ],
      const SizedBox(height: 14),
      _question('¿A dónde quieres ir?'),
      const SizedBox(height: 10),
      _field(
        controller: _destination,
        hint: 'Ej. Italia, Japón, Caribe...',
        textInputAction: TextInputAction.next,
      ),
      const SizedBox(height: 18),
      _question('¿Cuándo planeas viajar?'),
      const SizedBox(height: 10),
      _dateField(),
      const SizedBox(height: 8),
      InkWell(
        onTap: () => setState(() {
          _dateUnknown = !_dateUnknown;
          if (_dateUnknown) _date = null;
        }),
        child: Row(
          children: [
            Checkbox(
              value: _dateUnknown,
              activeColor: AppColors.primary,
              onChanged: (value) => setState(() {
                _dateUnknown = value ?? false;
                if (_dateUnknown) _date = null;
              }),
            ),
            Text('Aún no lo sé', style: AppTextStyles.bodyMedium),
          ],
        ),
      ),
    ];
  }

  List<Widget> _stepIncludes() {
    return [
      Text(
        '¿Qué quieres incluir?',
        style: AppTextStyles.displayMedium.copyWith(
          color: _ink,
          fontWeight: FontWeight.w800,
          height: 1.15,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Selecciona todo lo que necesitas. Puedes elegir varias opciones.',
        style: AppTextStyles.bodyMedium,
      ),
      const SizedBox(height: 18),
      for (final item in _includeOptions) ...[
        _choiceCard(
          selected: _includes.contains(item.label),
          icon: item.icon,
          title: item.label,
          detail: item.detail,
          onTap: () => setState(() {
            if (!_includes.add(item.label)) _includes.remove(item.label);
          }),
        ),
        const SizedBox(height: 10),
      ],
    ];
  }

  List<Widget> _stepTravelers() {
    return [
      Text(
        '¿Quiénes harán este viaje?',
        style: AppTextStyles.displayMedium.copyWith(
          color: _ink,
          fontWeight: FontWeight.w800,
          height: 1.15,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Esto nos ayuda a encontrar las mejores opciones para tu grupo.',
        style: AppTextStyles.bodyMedium,
      ),
      const SizedBox(height: 8),
      _counter(
        title: 'Adultos',
        detail: '13 años o más',
        value: _adults,
        onRemove: _adults > 1 ? () => setState(() => _adults -= 1) : null,
        onAdd: () => setState(() => _adults += 1),
      ),
      _counter(
        title: 'Niños',
        detail: 'Hasta 12 años',
        value: _children,
        onRemove: _children > 0 ? () => setState(() => _children -= 1) : null,
        onAdd: () => setState(() => _children += 1),
      ),
      const SizedBox(height: 18),
      _question('¿Qué edades tienen los niños?'),
      const SizedBox(height: 10),
      _field(
        controller: _childAges,
        hint: 'Ej. 4, 8 y 12 años',
        enabled: _children > 0,
      ),
      const SizedBox(height: 8),
      Text(
        'Puedes dejarlo vacío si no viajan niños.',
        style: AppTextStyles.bodySmall,
      ),
    ];
  }

  List<Widget> _stepContact() {
    return [
      Text(
        'Ahora cuéntanos sobre ti',
        style: AppTextStyles.displayMedium.copyWith(
          color: _ink,
          fontWeight: FontWeight.w800,
          height: 1.15,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'Uno de nuestros expertos utilizará estos datos para preparar tu propuesta.',
        style: AppTextStyles.bodyMedium,
      ),
      const SizedBox(height: 20),
      _question('Nombre completo'),
      const SizedBox(height: 10),
      _field(
        controller: _name,
        hint: 'Tu nombre',
        textCapitalization: TextCapitalization.words,
      ),
      const SizedBox(height: 16),
      _question('WhatsApp / Teléfono'),
      const SizedBox(height: 10),
      _field(
        controller: _phone,
        hint: '+504 9999-9999',
        keyboardType: TextInputType.phone,
      ),
      const SizedBox(height: 16),
      _question('Correo electrónico'),
      const SizedBox(height: 10),
      _field(
        controller: _email,
        hint: 'correo@ejemplo.com',
        keyboardType: TextInputType.emailAddress,
      ),
      const SizedBox(height: 18),
      _question('¿Qué presupuesto estimas para este viaje?'),
      const SizedBox(height: 6),
      Text(
        'No tiene que ser exacto. Nos ayuda a recomendarte opciones adecuadas desde el inicio.',
        style: AppTextStyles.bodySmall,
      ),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(
        initialValue: _budget,
        hint: Text('Selecciona un rango', style: AppTextStyles.bodyMedium),
        items: [
          for (final range in _budgets)
            DropdownMenuItem(value: range, child: Text(range)),
        ],
        onChanged: (value) => setState(() => _budget = value),
        decoration: _decoration(),
        dropdownColor: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      const SizedBox(height: 18),
      _question('¿Hay algo más que debamos saber?'),
      const SizedBox(height: 10),
      _field(
        controller: _notes,
        hint:
            'Hotel preferido, celebración especial, actividades, necesidades específicas o cualquier detalle que haga único tu viaje...',
        maxLines: 4,
      ),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check, size: 16, color: AppColors.textHint),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Tu información será utilizada únicamente para preparar y dar seguimiento a tu propuesta.',
              style: AppTextStyles.bodySmall,
            ),
          ),
        ],
      ),
    ];
  }

  Widget _question(String text) {
    return Text(text, style: AppTextStyles.titleMedium.copyWith(color: _ink));
  }

  Widget _choiceCard({
    required bool selected,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? detail,
  }) {
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: 0.16)
          : AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : _line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.surfaceVariant,
                child: Icon(icon, size: 16, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.titleMedium.copyWith(color: _ink),
                    ),
                    if (detail != null)
                      Text(detail, style: AppTextStyles.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _counter({
    required String title,
    required String detail,
    required int value,
    required VoidCallback? onRemove,
    required VoidCallback onAdd,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          Divider(color: _line, height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.titleMedium.copyWith(color: _ink),
                      ),
                      Text(detail, style: AppTextStyles.bodySmall),
                    ],
                  ),
                ),
                Column(
                  children: [
                    _stepButton(Icons.remove, onRemove),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        '$value',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _stepButton(Icons.add, onAdd),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepButton(IconData icon, VoidCallback? onTap) {
    return SizedBox(
      width: 36,
      height: 36,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: BorderSide(color: _line),
          shape: const CircleBorder(),
          foregroundColor: _ink,
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }

  Widget _dateField() {
    final enabled = !_dateUnknown;
    return Material(
      color: enabled ? AppColors.surface : AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: enabled ? _pickDate : null,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _date == null ? 'dd/mm/yyyy' : _formatDate(_date!),
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: _date == null || !enabled
                        ? AppColors.textHint
                        : _ink,
                  ),
                ),
              ),
              Icon(
                Icons.calendar_today_outlined,
                size: 18,
                color: enabled ? AppColors.textSecondary : AppColors.textHint,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    TextCapitalization textCapitalization = TextCapitalization.none,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      enabled: enabled,
      style: AppTextStyles.bodyMedium.copyWith(color: _ink),
      decoration: _decoration(hint: hint),
    );
  }

  InputDecoration _decoration({String? hint}) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: _line),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: border,
      enabledBorder: border,
      disabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
    );
  }

  Widget _footer() {
    final isLast = _step == 3;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _error!,
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
              ),
            ),
          Row(
            children: [
              if (_step > 0)
                TextButton.icon(
                  onPressed: _back,
                  icon: const Icon(Icons.arrow_back, size: 16),
                  label: const Text('Anterior'),
                  style: TextButton.styleFrom(foregroundColor: _ink),
                ),
              const Spacer(),
              FilledButton(
                onPressed: isLast ? _submit : _next,
                style: FilledButton.styleFrom(
                  backgroundColor: isLast ? AppColors.primary : _ink,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                ),
                child: Text(isLast ? 'Quiero mi propuesta  →' : 'Continuar  →'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
