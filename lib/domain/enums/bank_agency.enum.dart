/// Agencias bancarias soportadas por Transfermóvil.
///
/// Códigos verificados en la APK (codigos_ussd_transfermovil.md §2):
/// enum `R1sDOSqZ2z` + `resources/assets/agenciasBancarias.json`.
enum BankAgencyEnum {
  bpa('01', 'BPA', 'Banco Popular de Ahorro'),
  bandec('02', 'BANDEC', 'Banco de Crédito y Comercio'),
  banmet('03', 'BANMET', 'Banco Metropolitano'),
  miTransfer('04', 'MiTransfer', 'MiTransfer'),
  bfi('05', 'BFI', 'Banco de Financiamiento Internacional'),
  clasicaEmpresarial('08', 'CLASICAEMP', 'Clásica Empresarial');

  const BankAgencyEnum(this.code, this.abbreviation, this.name);

  /// ID del banco en la app ('01'…'08')
  final String code;

  final String abbreviation;

  final String name;

  /// Parte del código USSD que le corresponde (§2: `01`–`05`, `08`).
  /// Ej.: en `*444*40*{ussdCode}*{clave}*1260416#` el banco viaja aquí.
  String get ussdCode => code;

  @override
  String toString() => name;

  static BankAgencyEnum fromCode(String code) {
    final clean = code.trim();
    for (final bank in BankAgencyEnum.values) {
      if (bank.code == clean) return bank;
    }
    throw ArgumentError.value(code, 'code', 'Unknown bank agency code');
  }

  static BankAgencyEnum fromAbbreviation(String abbreviation) {
    final clean = abbreviation.trim().toUpperCase();
    for (final bank in BankAgencyEnum.values) {
      if (bank.abbreviation == clean) return bank;
    }
    throw ArgumentError.value(
      abbreviation,
      'abbreviation',
      'Unknown bank abbreviation',
    );
  }
}
