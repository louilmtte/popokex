import 'package:equatable/equatable.dart';

/// Organisme de certification (grading) d'une carte.
enum GradingCompany {
  none,
  psa, // Professional Sports Authenticator
  bgs, // Beckett Grading Services
  cgc, // Certified Guaranty Company
  pca, // Professional Card Authority (FR)
  ccc, // Cardmarket / autres
  sgc;

  /// Libellé court affichable sur les badges.
  String get label => switch (this) {
        GradingCompany.none => 'Brute',
        GradingCompany.psa => 'PSA',
        GradingCompany.bgs => 'BGS',
        GradingCompany.cgc => 'CGC',
        GradingCompany.pca => 'PCA',
        GradingCompany.ccc => 'CCC',
        GradingCompany.sgc => 'SGC',
      };

  bool get isGraded => this != GradingCompany.none;

  static GradingCompany fromName(String? raw) =>
      GradingCompany.values.firstWhere(
        (c) => c.name == raw,
        orElse: () => GradingCompany.none,
      );
}

/// Détail de certification d'une carte gradée : organisme, note et numéro de
/// certification. Objet-valeur immuable.
class Grading extends Equatable {
  const Grading({
    required this.company,
    required this.grade,
    this.certNumber,
  });

  /// Carte non gradée (brute).
  static const Grading raw = Grading(company: GradingCompany.none, grade: 0);

  final GradingCompany company;

  /// Note attribuée (ex: 9.5, 10).
  final double grade;

  /// Numéro de certification imprimé sur le slab.
  final String? certNumber;

  bool get isGraded => company.isGraded;

  /// Libellé compact (ex: « PSA 10 »).
  String get label => isGraded ? '${company.label} $grade' : 'Brute';

  @override
  List<Object?> get props => [company, grade, certNumber];
}
