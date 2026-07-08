class LocationData {
  static const Map<String, List<String>> regionDistricts = {
    'Arusha': [
      'Arusha City',
      'Arusha District',
      'Meru',
      'Karatu',
      'Longido',
      'Monduli',
      'Ngorongoro'
    ],
    'Dar es Salaam': [
      'Ilala',
      'Kinondoni',
      'Temeke',
      'Ubungo',
      'Kigamboni'
    ],
    'Kilimanjaro': [
      'Moshi Municipal',
      'Moshi District',
      'Hai',
      'Rombo',
      'Same',
      'Siha',
      'Mwanga'
    ],
    'Mwanza': [
      'Ilemela',
      'Nyamagana',
      'Magu',
      'Misungwi',
      'Kwimba',
      'Sengerema',
      'Ukerewe',
      'Buchosa'
    ],
    'Tanga': [
      'Tanga City',
      'Muheza',
      'Korogwe Town',
      'Korogwe District',
      'Lushoto',
      'Mkinga',
      'Pangani',
      'Handeni Town',
      'Handeni District',
      'Kilindi'
    ],
    'Mbeya': [
      'Mbeya City',
      'Mbeya District',
      'Chunya',
      'Kyela',
      'Mbarali',
      'Rungwe',
      'Tukuyu'
    ],
    'Morogoro': [
      'Morogoro Municipal',
      'Morogoro District',
      'Gairo',
      'Ifakara',
      'Kilombero',
      'Malinyi',
      'Mlimba',
      'Mvomero',
      'Ulanga'
    ],
    'Zanzibar': [
      'Mjini',
      'Magharibi A',
      'Magharibi B',
      'Kaskazini A',
      'Kaskazini B',
      'Kusini',
      'Kati',
      'Wete',
      'Micheweni',
      'Chake Chake',
      'Mkoani'
    ],
  };

  static List<String> get regions => regionDistricts.keys.toList();
  
  static List<String> getDistricts(String region) {
    return regionDistricts[region] ?? [];
  }
}
