import 'package:mi_transfermovil/presentation/modules/banking/add_card.page.dart';
import 'package:mi_transfermovil/presentation/modules/banking/banking_home.page.dart';
import 'package:mi_transfermovil/presentation/modules/banking/profile.page.dart';
import 'package:mi_transfermovil/presentation/modules/banking/send_money.page.dart';
import 'package:mi_transfermovil/presentation/modules/banking/stats.page.dart';
import 'package:mi_transfermovil/presentation/modules/banking/wallet.page.dart';
import 'package:mi_transfermovil/presentation/modules/home/home.page.dart';
import 'package:go_router/go_router.dart';

import 'router_path.dart';
import 'router_transition.dart';

//* routes
part "routes/auth_routes.dart";
part "routes/home_routes.dart";
part "routes/settings_routes.dart";

final appRouter = GoRouter(
  initialLocation: RouterPath.HOME_PAGE,
  routes: [
    ...authRoutes,
    ...homeRoutes,
    ...settingsRoutes,
  ],
);
