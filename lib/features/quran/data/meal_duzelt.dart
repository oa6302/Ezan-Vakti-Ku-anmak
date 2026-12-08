/// Meallerde "tanrı" yerine "ilâh" (ifade birligi; tooling/icerik/meal_elmalili.js
/// ile ayni esleme). Bilinmeyen ek oldugu gibi kalir.
const _esleme = {
  'tanrı': 'ilâh',
  'Tanrı': 'İlâh',
  'tanrısı': 'ilâhı',
  'Tanrısı': 'İlâhı',
  'tanrısına': 'ilâhına',
  'tanrıya': 'ilâha',
  'Tanrıya': 'İlâha',
  'tanrıyı': 'ilâhı',
  'tanrının': 'ilâhın',
  'tanrıdır': 'ilâhtır',
  'Tanrıdır': 'İlâhtır',
  'tanrıdan': 'ilâhtan',
  'tanrınız': 'ilâhınız',
  'Tanrınız': 'İlâhınız',
  'tanrınızın': 'ilâhınızın',
  'tanrımız': 'ilâhımız',
  'tanrılar': 'ilâhlar',
  'Tanrılar': 'İlâhlar',
  'tanrıları': 'ilâhları',
  'tanrılardan': 'ilâhlardan',
  'tanrılara': 'ilâhlara',
  'tanrılarımız': 'ilâhlarımız',
  'tanrılarımızdan': 'ilâhlarımızdan',
  'tanrılarımıza': 'ilâhlarımıza',
  'Tanrılarımıza': 'İlâhlarımıza',
  'tanrılarımızı': 'ilâhlarımızı',
  'tanrılarınıza': 'ilâhlarınıza',
  'tanrılarınızı': 'ilâhlarınızı',
};

final _kelime = RegExp(r'[Tt]anrı[a-zçğıöşüâî]*');
final _dipnot = RegExp(r'<sup[^>]*>.*?</sup>');
final _etiket = RegExp(r'<[^>]+>');

String mealDuzelt(String metin) => metin
    .replaceAll(_dipnot, '')
    .replaceAll(_etiket, '')
    .replaceAllMapped(_kelime, (m) => _esleme[m[0]] ?? m[0]!);
