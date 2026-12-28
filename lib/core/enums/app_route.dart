enum AppRoute {
  home('/'),
  search('/search'),
  watchlist('/watchlist'),
  account('/account');

  const AppRoute(this.path);

  final String path;
}
