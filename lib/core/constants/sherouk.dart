import 'package:latlong2/latlong.dart';

class Landmark {
  const Landmark(this.ar, this.en, this.pos);
  final String ar;
  final String en;
  final LatLng pos;
}

/// Real-world-ish coordinates around El Sherouk City.
class Sherouk {
  Sherouk._();

  static const center = LatLng(30.1219, 31.6060);

  static const districts = <Landmark>[
    Landmark('الحي الثاني', 'District 2', LatLng(30.1285, 31.6120)),
    Landmark('حي الياقوت', 'El Yaqout District', LatLng(30.1150, 31.6000)),
    Landmark('كمبوند حسن علام', 'Hassan Allam Compound', LatLng(30.1340, 31.6210)),
    Landmark('كمبوند درة - بوابة 2', 'Dorra Compound - Gate 2', LatLng(30.1190, 31.6160)),
    Landmark('حي النادي - مول الجامعة', 'Club District - University Mall', LatLng(30.1240, 31.6030)),
    Landmark('طريق السويس - مدخل الشروق 1', 'Suez Road - Sherouk Gate 1', LatLng(30.1100, 31.6250)),
    Landmark('طريق السويس - ك 37 مدخل الشروق 2', 'Suez Road - Km 37 Gate 2', LatLng(30.1060, 31.6350)),
    Landmark('نادي هليوبوليس', 'Heliopolis Club', LatLng(30.1310, 31.5950)),
  ];

  static const trafficPolice = LatLng(30.1085, 31.6280);
  static const hospital = LatLng(30.1260, 31.6075);
  static const fuelStation = LatLng(30.1120, 31.6300);

  static const emergencyTraffic = '128';
  static const emergencyPolice = '16000';
  static const supportPhone = '19999';

  static const promoCodes = <String, int>{'TARIQAK20': 20, 'SHEROUK20': 20};
}
