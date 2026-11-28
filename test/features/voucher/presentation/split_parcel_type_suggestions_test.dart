import 'package:flutter_test/flutter_test.dart';
import 'package:tkt_parcel/features/voucher/presentation/split_parcel_type_suggestions.dart';

void main() {
  test('splits at every case-insensitive kg boundary', () {
    expect(
      splitParcelTypeSuggestions('ဘောက်၂လုံးပါဂျပ်28kgဘောက်13KGဘောက်8Kg'),
      ['ဘောက်၂လုံးပါဂျပ်28kg', 'ဘောက်13KG', 'ဘောက်8Kg'],
    );
  });

  test('reuses the item prefix for following weight-only segments', () {
    expect(splitParcelTypeSuggestions('ဆားစိမ်းဂျပ်20kg19.5KG24Kg12.5kg'), [
      'ဆားစိမ်းဂျပ်20kg',
      'ဆားစိမ်းဂျပ်19.5KG',
      'ဆားစိမ်းဂျပ်24Kg',
      'ဆားစိမ်းဂျပ်12.5kg',
    ]);
    expect(splitParcelTypeSuggestions('ဂျပ်20kg19.5kg'), [
      'ဂျပ်20kg',
      'ဂျပ်19.5kg',
    ]);
  });

  test('updates the prefix when a later segment names another item', () {
    expect(splitParcelTypeSuggestions('ဂျပ်20kgဘောက်13kg8kg'), [
      'ဂျပ်20kg',
      'ဘောက်13kg',
      'ဘောက်8kg',
    ]);
  });

  test('keeps trailing text and unsplit references', () {
    expect(splitParcelTypeSuggestions('ဂျပ်28kg ဖုန်း'), ['ဂျပ်28kg', 'ဖုန်း']);
    expect(splitParcelTypeSuggestions('ဖုန်း'), ['ဖုန်း']);
    expect(splitParcelTypeSuggestions('  '), isEmpty);
  });

  test('hides parent segments already used by children or selected chips', () {
    const parent = 'ဘောက်၂လုံးပါဂျပ်28kgဘောက်13KGဘောက်8Kg';
    expect(remainingParcelTypeSuggestions(parent, ['ဘောက်13kg']), [
      'ဘောက်၂လုံးပါဂျပ်28kg',
      'ဘောက်8Kg',
    ]);
    expect(remainingParcelTypeSuggestions(parent, ['ဘောက်13kg', 'ဘောက်8Kg']), [
      'ဘောက်၂လုံးပါဂျပ်28kg',
    ]);
  });

  test('keeps unmatched parent suggestions available', () {
    expect(remainingParcelTypeSuggestions('ဂျပ်28kgဖုန်း', ['တခြားပစ္စည်း']), [
      'ဂျပ်28kg',
      'ဖုန်း',
    ]);
  });

  test('restores a chip when its text is removed from the current input', () {
    const parent = 'ဘောက်28kgဘောက်13kgဘောက်8kg';
    const previousChild = 'ဘောက်28kg';
    expect(
      remainingParcelTypeSuggestions(parent, [
        previousChild,
        'ဘောက်13kg ဘောက်8kg',
      ]),
      isEmpty,
    );
    expect(
      remainingParcelTypeSuggestions(parent, [previousChild, 'ဘောက်13kg']),
      ['ဘောက်8kg'],
    );
    expect(remainingParcelTypeSuggestions(parent, [previousChild, '']), [
      'ဘောက်13kg',
      'ဘောက်8kg',
    ]);
  });

  test('matches expanded suggestions against previous child types', () {
    expect(
      remainingParcelTypeSuggestions('ဆားစိမ်းဂျပ်20kg19.5kg24kg', [
        'ဆားစိမ်းဂျပ်19.5kg',
      ]),
      ['ဆားစိမ်းဂျပ်20kg', 'ဆားစိမ်းဂျပ်24kg'],
    );
  });

  test(
    'removes only one matching occurrence when parent repeats a segment',
    () {
      expect(remainingParcelTypeSuggestions('ဘောက်8kgဘောက်8KG', ['ဘောက်8kg']), [
        'ဘောက်8KG',
      ]);
    },
  );
}
