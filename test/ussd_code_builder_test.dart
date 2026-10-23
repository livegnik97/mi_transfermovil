import 'package:flutter_test/flutter_test.dart';
import 'package:mi_transfermovil/core/helpers/ussd_code_builder.dart';
import 'package:mi_transfermovil/domain/enums/bank_agency.enum.dart';
import 'package:mi_transfermovil/domain/enums/currency.enum.dart';

void main() {
  group('UssdCodeBuilder.build', () {
    test('sin parámetros → sin versión (catálogo §1)', () {
      expect(UssdCodeBuilder.build(operationCode: '3'), '*444*3#');
      expect(UssdCodeBuilder.build(operationCode: '13'), '*444*13#');
      expect(UssdCodeBuilder.build(operationCode: '70'), '*444*70#');
    });

    test('sub-opciones literales en el TR → sin versión', () {
      expect(UssdCodeBuilder.build(operationCode: '68*02'), '*444*68*02#');
      expect(UssdCodeBuilder.build(operationCode: '46*1'), '*444*46*1#');
      expect(UssdCodeBuilder.build(operationCode: '234*3'), '*444*234*3#');
    });

    test('con parámetros → versión al final (§1)', () {
      expect(
        UssdCodeBuilder.build(
          operationCode: '40',
          params: [BankAgencyEnum.bpa.ussdCode, '1234'],
        ),
        '*444*40*01*1234*1260416#',
      );
    });

    test('banco desde el enum dentro de params (login §5.1)', () {
      expect(
        UssdCodeBuilder.build(
          operationCode: '40',
          params: [BankAgencyEnum.bandec.ussdCode, '9876'],
        ),
        '*444*40*02*9876*1260416#',
      );
      expect(
        UssdCodeBuilder.build(
          operationCode: '40',
          params: [BankAgencyEnum.clasicaEmpresarial.ussdCode, '5678'],
        ),
        '*444*40*08*5678*1260416#',
      );
    });

    test('acceso y versión personalizables', () {
      expect(
        UssdCodeBuilder.build(operationCode: '215', access: '454'),
        '*454*215#',
      );
      expect(
        UssdCodeBuilder.build(
          operationCode: '54',
          params: ['521234567', '100'],
          version: '9999',
        ),
        '*444*54*521234567*100*9999#',
      );
    });

    test('encodeParams hook (preparado para code() §3)', () {
      expect(
        UssdCodeBuilder.build(
          operationCode: '45',
          params: ['01', '100'],
          encodeParams: (params) => 'CIFRADO_${params.length}',
        ),
        '*444*45*CIFRADO_2*1260416#',
      );
    });
  });

  group('UssdCodeBuilder.buildDirect', () {
    test('códigos directos sin fórmula (§5.8)', () {
      expect(UssdCodeBuilder.buildDirect('111'), '*111#');
      expect(UssdCodeBuilder.buildDirect('222*266'), '*222*266#');
      expect(UssdCodeBuilder.buildDirect('133'), '*133#');
    });
  });

  group('BankAgencyEnum', () {
    test('ussdCode devuelve la parte del código USSD (§2)', () {
      expect(BankAgencyEnum.bpa.ussdCode, '01');
      expect(BankAgencyEnum.bandec.ussdCode, '02');
      expect(BankAgencyEnum.banmet.ussdCode, '03');
      expect(BankAgencyEnum.miTransfer.ussdCode, '04');
      expect(BankAgencyEnum.bfi.ussdCode, '05');
      expect(BankAgencyEnum.clasicaEmpresarial.ussdCode, '08');
    });

    test('fromCode / fromAbbreviation', () {
      expect(BankAgencyEnum.fromCode('01'), BankAgencyEnum.bpa);
      expect(
        BankAgencyEnum.fromAbbreviation('banmet'),
        BankAgencyEnum.banmet,
      );
      expect(() => BankAgencyEnum.fromCode('99'), throwsArgumentError);
    });
  });

  group('CurrencyEnum', () {
    test('ussdCode devuelve la sub-opción de moneda (§5.2)', () {
      expect(CurrencyEnum.cup.ussdCode, '1');
      expect(CurrencyEnum.mlc.ussdCode, '2');
    });

    test('consulta de saldo con moneda', () {
      expect(
        UssdCodeBuilder.build(
          operationCode: '46*${CurrencyEnum.cup.ussdCode}',
        ),
        '*444*46*1#',
      );
      expect(
        UssdCodeBuilder.build(
          operationCode: '46*${CurrencyEnum.mlc.ussdCode}',
        ),
        '*444*46*2#',
      );
    });
  });
}
