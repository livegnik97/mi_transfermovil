import 'package:flutter/cupertino.dart';
import 'package:mi_transfermovil/generated/assets.dart';

//* Mock de transacciones (diseño, datos dummy)
final List<Map<String, dynamic>> transactionsMock = [
  {
    'icon': CupertinoIcons.house_fill,
    'name': 'Collage Free',
    'date': '4:56 PM',
    'amount': '-140',
  },
  {
    'avatar': Assets.memoji1,
    'name': 'Alec Koder',
    'date': '5:20 PM',
    'amount': '+100',
  },
  {
    'avatar': Assets.memoji2,
    'name': 'Tino Well',
    'date': '7:21 PM',
    'amount': '+110',
  },
];
