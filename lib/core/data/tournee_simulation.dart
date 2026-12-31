
enum TourneeItemType { livraison, ravitaillement }

class TourneeItem {
  final String id;
  final TourneeItemType type;
  final String code;
  final String lieu;
  final String adresse;
  final int repas;
  final int etaMin;
  final String heureCible;
  final int dureeTrajetMin;
  final double latitude;
  final double longitude;

  const TourneeItem({
    required this.id,
    required this.type,
    required this.code,
    required this.lieu,
    required this.adresse,
    required this.repas,
    required this.etaMin,
    required this.heureCible,
    this.dureeTrajetMin = 0,
    required this.latitude,
    required this.longitude,
  });

  bool get isRavitaillement => type == TourneeItemType.ravitaillement;
}

// Un pack contient 25 repas.
const int kPackSize = 25;

const List<String> _lieux = [
  'Hôtel Concorde',
  'Pharmacie du Centre',
  'Marché de Hanoukopé',
  'Clinique Biasa',
  'Résidence Les Palmiers',
];

const List<String> _adresses = [
  'Blvd du 13 Janvier',
  'Rue du Commerce',
  'Avenue de la Marina',
  'Rue des Hydrocarbures',
  'Avenue Pya',
];

/// Génère une tournée simulée.
///
/// Pour 75 livraisons réparties en packs de 25 :
/// - 75 livraisons ;
/// - 3 packs ;
/// - 2 ravitaillements entre les packs.
List<TourneeItem> genererTourneeSimulee({
  int total = 5,
  int packSize = kPackSize,
}) {
  if (total <= 0 || packSize <= 0) {
    return [];
  }

  final items = <TourneeItem>[];

  for (var i = 0; i < total; i++) {
    final isLastOfPack =
        (i + 1) % packSize == 0 && (i + 1) < total;

    final minutes = 12 * 60 + 6 + i * 3;
    final h = (minutes ~/ 60) % 24;
    final m = minutes % 60;

    items.add(
      TourneeItem(
        id: 'liv-$i',
        type: TourneeItemType.livraison,
        code: 'Z2-${98642354 + i}',
        lieu: _lieux[i % _lieux.length],
        adresse: '${_adresses[i % _adresses.length]}, Lomé',
        repas: 1,
        etaMin: 4 + (i % 5),
        heureCible:
            '${h.toString().padLeft(2, '0')}h${m.toString().padLeft(2, '0')}',
        latitude: 6.1725 + (((i * 7) % 20) - 10) * 0.0012,
        longitude: 1.2255 + (((i * 11) % 20) - 10) * 0.0012,
      ),
    );

    if (isLastOfPack) {
      items.add(
        TourneeItem(
          id: 'ravit-${(i + 1) ~/ packSize}',
          type: TourneeItemType.ravitaillement,
          code: 'Z2-${98642354 + i}',
          lieu: 'Point de ravitaillement',
          adresse: 'Entrepôt La Manne',
          repas: 0,
          etaMin: 3,
          heureCible: '15H00',
          dureeTrajetMin: 3,
          latitude: 6.1350,
          longitude: 1.2150,
        ),
      );
    }
  }

  return items;
}
