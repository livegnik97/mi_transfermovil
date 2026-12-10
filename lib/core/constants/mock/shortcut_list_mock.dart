import 'package:flutter/material.dart';
import 'package:mi_transfermovil/core/constants/iconly/iconly_bold.dart';

//* Atajos del Home (diseño, datos dummy)
//* route: ruta go_router opcional al tocar el atajo
final List<Map<String, dynamic>> shortcutListMock = [
  {
    'color': const Color(0xFF026EF4),
    'icon': IconlyBold.Download,
    'label': 'Recargar',
  },
  {
    'color': const Color(0xFFFB6A4B),
    'icon': IconlyBold.Upload,
    'route': '/send_money',
    'label': 'Enviar',
  },
  {
    'color': const Color(0xFF2BB33A),
    'icon': IconlyBold.Wallet,
    'route': '/wallet',
    'label': 'Cartera',
  },
  {
    'color': const Color(0xFFAF52C1),
    'icon': IconlyBold.Category,
    'route': '/add_card',
    'label': 'Tarjetas',
  },
];

//* Atajos del Profile (diseño, datos dummy)
final List<Map<String, dynamic>> profilesShortcutListMock = [
  {'color': const Color(0xffe2a935), 'icon': IconlyBold.Chart},
  {'color': const Color(0xFF2290b8), 'icon': IconlyBold.Notification},
  {'color': const Color(0xFF6bcde8), 'icon': IconlyBold.Setting},
  {'color': const Color(0xFF6b41dc), 'icon': Icons.logout},
];
