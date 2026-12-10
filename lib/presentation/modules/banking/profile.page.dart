import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:mi_transfermovil/core/constants/iconly/iconly_bold.dart';
import 'package:mi_transfermovil/core/constants/mock/shortcut_list_mock.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/generated/assets.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/banking_app_bar.dart';
import 'package:mi_transfermovil/presentation/widgets/banking/banking_list_tile.dart';

//* Profile: avatar, accesos y menú con modo oscuro (diseño mock)
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BankingColors.bgColor(context),
      appBar: bankingAppBar(
        title: 'Perfil',
        implyLeading: false,
        context: context,
      ),
      body: ListView(
        padding: const EdgeInsets.all(15),
        children: [
          const Gap(40),
          Stack(
            children: [
              Container(
                height: 280,
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: 230,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: BankingColors.accentColor(context),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Gap(60),
                      Center(
                        child: Text(
                          'Tino Well',
                          style: TextStyle(
                            color: BankingColors.textColor(context),
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Gap(10),
                      Text(
                        'FCW-587462',
                        style: TextStyle(
                          color: BankingColors.subTextColor(context),
                        ),
                      ),
                      const Gap(25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: profilesShortcutListMock.map<Widget>((e) {
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 15),
                            padding: const EdgeInsets.all(13),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: Icon(
                              e['icon'] as IconData,
                              color: e['color'] as Color,
                            ),
                          );
                        }).toList(),
                      ),
                      const Gap(25),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 30,
                right: 30,
                child: Container(
                  height: 100,
                  width: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFFE486DD),
                  ),
                  child: Transform.scale(
                    scale: 0.55,
                    child: Image.asset(Assets.dash),
                  ),
                ),
              ),
            ],
          ),
          const Gap(35),
          BankingListTile(
            icon: IconlyBold.Profile,
            color: const Color(0xFFC76CD9),
            title: 'Información',
          ),
          BankingListTile(
            icon: IconlyBold.Shield_Done,
            color: const Color(0xFF229E76),
            title: 'Seguridad',
          ),
          BankingListTile(
            icon: IconlyBold.Message,
            color: const Color(0xFFE17A0A),
            title: 'Contáctanos',
          ),
          BankingListTile(
            icon: IconlyBold.Document,
            color: const Color(0xFF064C6D),
            title: 'Soporte',
          ),
          BankingListTile(
            icon: Icons.dark_mode,
            color: const Color(0xFF0536E8),
            title: 'Modo oscuro',
            isDarkModeToggle: true,
          ),
        ],
      ),
    );
  }
}
