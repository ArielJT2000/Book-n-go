/// Datos del formulario "Diseña tu viaje".
class TripProposal {
  const TripProposal({
    required this.experience,
    required this.destination,
    required this.travelDateLabel,
    required this.dateUnknown,
    required this.includes,
    required this.adults,
    required this.children,
    required this.childAges,
    required this.name,
    required this.phone,
    required this.email,
    required this.budget,
    required this.notes,
  });

  final String experience;
  final String destination;
  final String travelDateLabel;
  final bool dateUnknown;
  final List<String> includes;
  final int adults;
  final int children;
  final String childAges;
  final String name;
  final String phone;
  final String email;
  final String? budget;
  final String notes;

  String get whatsAppMessage {
    final kids = children == 0
        ? ''
        : ', $children ${children == 1 ? 'niño' : 'niños'}'
              '${childAges.isEmpty ? '' : ' ($childAges)'}';
    return [
      'Hola, quiero mi propuesta de viaje con Book N Go.',
      '',
      'Experiencia: $experience',
      'Destino: ${destination.isEmpty ? 'Sin definir' : destination}',
      'Fecha: $travelDateLabel',
      'Incluye: ${includes.join(', ')}',
      'Viajeros: $adults ${adults == 1 ? 'adulto' : 'adultos'}$kids',
      'Nombre: $name',
      'WhatsApp: $phone',
      'Correo: ${email.isEmpty ? 'No indicado' : email}',
      'Presupuesto: ${budget ?? 'Sin definir'}',
      'Notas: ${notes.isEmpty ? 'Ninguna' : notes}',
    ].join('\n');
  }
}
