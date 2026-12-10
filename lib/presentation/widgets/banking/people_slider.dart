import 'package:flutter/material.dart';
import 'package:mi_transfermovil/core/constants/mock/user_list_mock.dart';
import 'package:mi_transfermovil/core/theme/banking_colors.dart';
import 'package:mi_transfermovil/core/utils/size_config.dart';

//* Slider horizontal de personas (Send Money)
class PeopleSlider extends StatefulWidget {
  const PeopleSlider({super.key});

  @override
  State<PeopleSlider> createState() => _PeopleSliderState();
}

class _PeopleSliderState extends State<PeopleSlider> {
  final controller = ScrollController();
  int currentPage = 0;

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final size = MediaQuery.of(context).size;
    return _body(size.height);
  }

  Widget _body(double height) {
    final double itemHeight = height * 0.19;
    return SizedBox(
      height: itemHeight,
      child: ListView.builder(
        controller: controller,
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: userListMock.length,
        itemBuilder: (context, index) {
          final item = userListMock[index];
          return InkWell(
            onTap: () {
              setState(() => currentPage = index);
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: (index == currentPage) ? 100 : 65,
                  width: (index == currentPage) ? 100 : 65,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: item['color'] as Color,
                  ),
                  child: Transform.scale(
                    scale: 0.55,
                    child: Image.asset(item['avatar'] as String),
                  ),
                ),
                const SizedBox(height: 8),
                (index == currentPage)
                    ? Text(
                        item['name'] as String,
                        style: TextStyle(
                          color: BankingColors.textColor(context),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                    : const Text(''),
              ],
            ),
          );
        },
      ),
    );
  }
}
