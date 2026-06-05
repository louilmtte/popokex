# PopoKex 🃏⚡

Application **haut de gamme** de gestion de collection de cartes Pokémon —
inspirée de PokéKardex, modernisée (UI/UX fluide, scalabilité, performances).

> Stack : **Flutter** · **Riverpod** · **Clean Architecture** · **Isar** ·
> **Dio** · mode sombre natif *Neo-Dark*.

---

## ✨ Fonctionnalités cibles

| Domaine | Description |
|---|---|
| **Séries** | Toutes les extensions classées par blocs + barres de complétion. |
| **Collection** | Ajout en 1 clic (quantité, état, Reverse/Holo/Gradée). |
| **Scanner** | Reconnaissance visuelle de cartes *(interface + service stubbé)*. |
| **Marketplace** | Valeur estimée en temps réel (Cardmarket / PriceCharting). |
| **Statistiques** | Graphiques de valeur, répartition rareté/type, progression. |

La feature **« Détail d'une carte »** est entièrement implémentée comme
référence d'architecture (voir `lib/features/cards/`).

---

## 🏗️ Architecture

Clean Architecture **découpée par feature**, chaque feature en 3 couches :

```
features/<feature>/
├── data/          # Implémentations techniques
│   ├── datasources/   (API distante + cache local Isar)
│   ├── models/        (DTO : (dé)sérialisation JSON)
│   └── repositories/  (implémentation des contrats du domaine)
├── domain/        # Cœur métier, indépendant de Flutter
│   ├── entities/      (objets métier immuables)
│   ├── repositories/  (contrats abstraits)
│   └── usecases/      (cas d'usage à responsabilité unique)
└── presentation/  # UI
    ├── providers/     (Riverpod : DI + Notifiers d'état)
    ├── pages/         (écrans)
    └── widgets/       (composants réutilisables)
```

**Règle de dépendance** : `presentation → domain ← data`.
Le domaine ne dépend de rien ; la donnée et l'UI dépendent du domaine.

### Arborescence `lib/`

```
lib/
├── main.dart                     # Bootstrap + ProviderScope
├── app.dart                      # MaterialApp + thème
├── core/                         # Transverse à toutes les features
│   ├── config/                   # Clés d'API, environnements
│   ├── constants/
│   ├── error/                    # Failures (métier) + Exceptions (technique)
│   ├── network/                  # Client Dio partagé
│   ├── router/                   # Navigation (go_router)
│   ├── theme/                    # Neo-Dark + couleurs par type Pokémon
│   ├── usecases/                 # Contrat UseCase générique
│   └── widgets/                  # Widgets partagés (shimmer, etc.)
└── features/
    ├── cards/                    # ✅ Détail d'une carte (référence complète)
    ├── collection/               # Ajout/retrait, quantités
    ├── scanner/                  # Reconnaissance visuelle (stub)
    ├── series/                   # Extensions & blocs
    ├── marketplace/              # Connecteurs de prix
    └── statistics/               # Graphiques & analytics
```

---

## 🎨 Choix techniques

- **State management — Riverpod** : providers granulaires, invalidation fine,
  `AsyncNotifier.family` pour les écrans paramétrés. Performant sur de grandes
  listes (rebuilds ciblés) → préféré à BLoC pour ce cas d'usage.
- **UI/UX** : mode sombre natif, accents **dynamiques selon le type** du
  Pokémon, `Hero` animations sur les cartes, `shimmer` au chargement,
  `cached_network_image` + lazy loading pour des listes sans lag.
- **Persistance — Isar** : cache hors-ligne ultra-rapide de la collection.
- **Réseau — Dio** : timeouts, intercepteurs, prêt pour Cardmarket /
  PriceCharting.
- **Gestion d'erreurs fonctionnelle** : `Either<Failure, T>` (dartz).

---

## 🚀 Démarrage

```bash
flutter pub get

# Génération du code (Riverpod, Retrofit, Isar, JSON)
dart run build_runner build --delete-conflicting-outputs

flutter run
```

> ℹ️ L'app démarre sur le **Dashboard**, alimenté par des données mockées :
> l'UI est pleinement fonctionnelle **sans backend**. Chaque écran expose ses
> providers surchargeables pour brancher la vraie API.

---

## 🗺️ Cahier des charges — modules

### 1. Dashboard (`features/dashboard/`) — ✅ implémenté
Hub Neo-Dark : header premium (avatar néon + pseudo), **carte portefeuille**
(valeur totale + tendances 24h/7j), **jauge de complétion circulaire**
(`CustomPainter`), mini-cartes de progression des extensions récentes,
**raccourcis rapides** (Scanner / Recherche / Ajout), **carrousel** des
dernières activités et vitrine **Top Masterpieces** (top 5 par valeur).

### 2. Scanner intelligent (`features/scanner/`) — ✅ UI implémentée
Overlay de cadrage (`CustomPainter` : masque + équerres lumineuses), **ligne
de scan laser** animée, **shimmer** pendant l'inférence, torche, retour
haptique, et **bottom sheet de validation immédiate** (quantité, état,
Reverse/Holo) pour scanner **à la chaîne**. Service de reconnaissance derrière
`CardScannerService` (stub → brancher TFLite/ML Kit). Caméra : remplacer le
placeholder par `CameraPreview` (package `camera`).

### 3. Recherche & base de données (`features/search/`) — 🧩 architecturé
Recherche prédictive (nom, numéro, artiste, capacité), **filtres avancés**
(bloc, extension, rareté, type, type de carte, statut de possession) en bottom
sheet, **mode grille** avec menu rapide sur appui long. *(à implémenter)*

### 4. Fonctionnalités différenciantes — 🧩 architecturé dans le modèle
Le modèle enrichi **`CollectionCard` / `CollectionCardModel`** porte déjà tout
le nécessaire :
- **Doubles & ventes** : `isDuplicate`, `duplicateCount`, `tradeStatus`
  (`forSale` / `forTrade`), `totalValue`.
- **Grading** : objet `Grading` (`GradingCompany` PSA/BGS/CGC/PCA…, note,
  `certNumber`).
- **Wishlist** : `isWishlist`.
- **Import/Export CSV** : `toCsvRow()` + `csvHeader` (compta / listes de vente).

### Modèle de données enrichi
`lib/features/collection/domain/entities/collection_card.dart` — couvre id,
cardId, name, expansion, number, rarity, type, quantity, condition, isReverse,
isHolo, isFirstEdition, grading (company + note + cert), purchasePrice,
marketPrice, tradeStatus, isWishlist, addedAt + valeurs calculées.

---

## 🧭 Prochaines étapes

- [ ] Brancher l'API réelle (TCG / Cardmarket / PriceCharting).
- [ ] Implémenter la persistance Isar (remplacer les data sources en mémoire).
- [ ] Navigation `go_router` + écrans Séries / Stats / Scanner.
- [ ] Pipeline de reconnaissance visuelle (TFLite / ML Kit).
- [ ] Tests unitaires (use cases) et widget tests.
