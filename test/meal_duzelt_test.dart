// Kutuphane meali: "tanri" yerine "ilah", dipnot etiketleri temizlenir.
import 'package:flutter_test/flutter_test.dart';
import 'package:nur_pusulasi/features/quran/data/meal_duzelt.dart';

void main() {
  test('tanri ilah olur, ekler korunur', () {
    expect(
        mealDuzelt("O'ndan başka tanrı yoktur."), "O'ndan başka ilâh yoktur.");
    expect(
        mealDuzelt('Tanrınız tek bir Tanrıdır.'), 'İlâhınız tek bir İlâhtır.');
    expect(mealDuzelt('Onlar tanrılar edindiler.'), 'Onlar ilâhlar edindiler.');
  });

  test('Dipnot ve HTML etiketleri temizlenir', () {
    expect(
        mealDuzelt('Allah<sup foot_note=1>1</sup> birdir.'), 'Allah birdir.');
  });
}
