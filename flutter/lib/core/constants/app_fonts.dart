/// The app's typefaces, aligned with shadcn/ui.
abstract final class AppFonts {
  /// Geist, bundled by `shadcn_ui`: body text, headings, forms, tables and
  /// UI labels across the whole app.
  static const body = 'packages/shadcn_ui/Geist';

  /// Headings use the same face as shadcn/ui does; kept as a separate name
  /// so headings can diverge later without touching call sites.
  static const display = body;

  /// Monospaced figures (codes, references) where alignment matters.
  static const mono = 'packages/shadcn_ui/GeistMono';

  /// The Queen Builders wordmark only: a classical serif for the brand.
  static const brand = 'Cinzel';

  /// Fills in glyphs the faces lack, notably the peso sign (₱).
  static const fallback = ['Roboto'];
}
