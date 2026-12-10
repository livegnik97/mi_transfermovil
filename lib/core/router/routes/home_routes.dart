part of "../router.dart";

//* Shell banking (Home, Wallet, Stats, Profile) + rutas secundarias
final homeRoutes = [
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) {
      return HomePage(navigationShell: navigationShell);
    },
    branches: [
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: RouterPath.HOME_PAGE,
            pageBuilder: (context, state) {
              return RouterTransition.fadeTransitionPage(
                key: state.pageKey,
                child: const BankingHomePage(),
              );
            },
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: RouterPath.WALLET_PAGE,
            pageBuilder: (context, state) {
              return RouterTransition.fadeTransitionPage(
                key: state.pageKey,
                child: const WalletPage(),
              );
            },
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: RouterPath.STATS_PAGE,
            pageBuilder: (context, state) {
              return RouterTransition.fadeTransitionPage(
                key: state.pageKey,
                child: const StatsPage(),
              );
            },
          ),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(
            path: RouterPath.PROFILE_PAGE,
            pageBuilder: (context, state) {
              return RouterTransition.fadeTransitionPage(
                key: state.pageKey,
                child: const ProfilePage(),
              );
            },
          ),
        ],
      ),
    ],
  ),

  //* Pantallas secundarias (a pantalla completa, con back)
  GoRoute(
    path: RouterPath.SEND_MONEY_PAGE,
    pageBuilder: (context, state) {
      return RouterTransition.slideTransitionPageY(
        key: state.pageKey,
        child: const SendMoneyPage(),
      );
    },
  ),
  GoRoute(
    path: RouterPath.ADD_CARD_PAGE,
    pageBuilder: (context, state) {
      return RouterTransition.slideTransitionPageY(
        key: state.pageKey,
        child: const AddCardPage(),
      );
    },
  ),
];
