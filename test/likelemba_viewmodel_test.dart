import 'package:flutter_test/flutter_test.dart';
import 'package:likelemba/viewmodels/likelemba_viewmodel.dart';

void main() {
  test('valide les noms et les numéros de téléphone', () {
    final vm = LikelembaViewModel(persist: false);
    expect(vm.validateName(''), isNotNull);
    expect(vm.validateName('Aline'), isNull);
    expect(vm.validatePhone('123'), isNotNull);
    expect(vm.validatePhone('+243 812345678'), isNull);
  });
  test('calcule le pot commun et fait tourner le bénéficiaire', () async {
    final vm = LikelembaViewModel(persist: false);
    expect(await vm.addMember('Aline', '+243812345678', 5000), isTrue);
    expect(await vm.addMember('Jean', '+243899999999', 7000), isTrue);
    expect(vm.poolAmount, 12000);
    expect(vm.nextBeneficiary?.name, 'Aline');
    await vm.nextTurn();
    expect(vm.nextBeneficiary?.name, 'Jean');
    expect(vm.poolAmount, 12000);
  });
  test('refuse une cotisation invalide et un téléphone en double', () async {
    final vm = LikelembaViewModel(persist: false);
    expect(await vm.addMember('Aline', '123', 5000), isFalse);
    expect(await vm.addMember('Aline', '0812345678', 0), isFalse);
    expect(await vm.addMember('Aline', '0812345678', 5000), isTrue);
    expect(await vm.addMember('Jean', '0812345678', 4000), isFalse);
  });
}
