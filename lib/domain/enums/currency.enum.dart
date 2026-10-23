/// Monedas soportadas en las sub-opciones de consulta de Transfermóvil.
///
/// Los códigos '1'/'2' son la sub-opción de moneda usada por los TR de
/// consulta (§5.2: 46, 48, 62 — `*444*46*1#`).
/// Supuesto de trabajo: 1 = CUP, 2 = MLC (verificar con captura real §9.3).
enum CurrencyEnum {
  cup('1', 'CUP', 'Peso cubano'),
  mlc('2', 'MLC', 'Moneda libremente convertible');

  const CurrencyEnum(this.code, this.symbol, this.name);

  /// Sub-opción numérica de moneda en los códigos USSD ('1', '2')
  final String code;

  final String symbol;

  final String name;

  /// Parte del código USSD que le corresponde ('1' o '2').
  String get ussdCode => code;

  @override
  String toString() => name;

  static CurrencyEnum fromCode(String code) {
    final clean = code.trim();
    for (final currency in CurrencyEnum.values) {
      if (currency.code == clean) return currency;
    }
    throw ArgumentError.value(code, 'code', 'Unknown currency code');
  }
}
