/// État physique d'une carte tel que renseigné par l'utilisateur lors de
/// l'ajout à sa collection (échelle inspirée des standards Cardmarket).
enum CardCondition {
  mint, // Neuf parfait
  nearMint, // Comme neuf
  excellent, // Très bon
  good, // Bon
  played, // Joué
  poor; // Abîmé

  /// Libellé français affichable.
  String get label => switch (this) {
        CardCondition.mint => 'Neuf (Mint)',
        CardCondition.nearMint => 'Comme neuf',
        CardCondition.excellent => 'Très bon',
        CardCondition.good => 'Bon',
        CardCondition.played => 'Joué',
        CardCondition.poor => 'Abîmé',
      };

  /// Abréviation compacte (badges).
  String get shortLabel => switch (this) {
        CardCondition.mint => 'M',
        CardCondition.nearMint => 'NM',
        CardCondition.excellent => 'EX',
        CardCondition.good => 'GD',
        CardCondition.played => 'PL',
        CardCondition.poor => 'PO',
      };
}
