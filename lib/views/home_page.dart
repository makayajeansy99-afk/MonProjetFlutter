import 'package:flutter/material.dart';
import '../viewmodels/likelemba_viewmodel.dart';
import '../models/member.dart';

class HomePage extends StatefulWidget { const HomePage({super.key}); @override State<HomePage> createState() => _HomePageState(); }
class _HomePageState extends State<HomePage> {
  late final LikelembaViewModel vm;
  @override void initState() { super.initState(); vm = LikelembaViewModel()..load(); }
  @override void dispose() { vm.dispose(); super.dispose(); }
  String money(int n) => '${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ')} CDF';
  @override Widget build(BuildContext context) => ListenableBuilder(listenable: vm, builder: (context, _) => Scaffold(
    appBar: AppBar(title: const Row(children: [Icon(Icons.groups_rounded, color: Color(0xff087e70)), SizedBox(width: 9), Text('Likelemba', style: TextStyle(fontWeight: FontWeight.w800))]), actions: [IconButton(onPressed: () => _showAdd(context), icon: const Icon(Icons.person_add_alt_1_rounded), tooltip: 'Ajouter un membre')]),
    floatingActionButton: FloatingActionButton.extended(onPressed: () => _showAdd(context), icon: const Icon(Icons.add), label: const Text('Membre')),
    body: !vm.loaded ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 100), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xff087e70), Color(0xff125c54)]), borderRadius: BorderRadius.circular(24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('COTISATION DU TOUR', style: TextStyle(color: Colors.white70, letterSpacing: 1.3, fontWeight: FontWeight.w700)), const SizedBox(height: 8), Text(money(vm.poolAmount), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)), const SizedBox(height: 16), Row(children: [const Icon(Icons.people_alt_outlined, color: Colors.white70, size: 18), const SizedBox(width: 7), Text('${vm.members.length} membre${vm.members.length == 1 ? '' : 's'} actif${vm.members.length == 1 ? '' : 's'}', style: const TextStyle(color: Colors.white))])])),
      const SizedBox(height: 20), const Text('Prochain bénéficiaire', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)), const SizedBox(height: 10),
      if (vm.nextBeneficiary case final Member person) Card(elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xffe5ebe8))), child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [CircleAvatar(backgroundColor: const Color(0xffd9f0eb), child: Text(person.name[0].toUpperCase(), style: const TextStyle(color: Color(0xff087e70), fontWeight: FontWeight.bold))), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(person.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)), Text(person.phone, style: TextStyle(color: Colors.grey.shade600))])), Text(money(vm.poolAmount), style: const TextStyle(color: Color(0xff087e70), fontWeight: FontWeight.w800))]))),
      if (vm.nextBeneficiary != null) Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: vm.nextTurn, icon: const Icon(Icons.skip_next_rounded), label: const Text('Passer au tour suivant'))),
      const SizedBox(height: 18), Row(children: [const Expanded(child: Text('Les membres', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))), Text('${vm.members.length} au total', style: TextStyle(color: Colors.grey.shade600))]), const SizedBox(height: 8),
      if (vm.members.isEmpty) Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)), child: const Column(children: [Icon(Icons.diversity_3_outlined, size: 38, color: Color(0xff087e70)), SizedBox(height: 8), Text('Votre tontine commence ici', style: TextStyle(fontWeight: FontWeight.w700)), Text('Ajoutez les membres et leur cotisation par tour.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54))]))
      else ...vm.members.map((m) => Card(elevation: 0, margin: const EdgeInsets.only(bottom: 8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), child: ListTile(leading: CircleAvatar(backgroundColor: const Color(0xffe5f3ef), child: Text(m.name[0].toUpperCase(), style: const TextStyle(color: Color(0xff087e70), fontWeight: FontWeight.bold))), title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700)), subtitle: Text('${m.phone} · ${money(m.contribution)}/tour'), trailing: IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => vm.removeMember(m.id), tooltip: 'Retirer'))))
    ])));
  Future<void> _showAdd(BuildContext context) async {
    final form = GlobalKey<FormState>();
    final name = TextEditingController();
    final phone = TextEditingController();
    final amount = TextEditingController();

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (sheetContext) {
          var saving = false;
          return StatefulBuilder(
            builder: (context, setSheetState) {
              final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
              return AnimatedPadding(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                padding: EdgeInsets.only(bottom: keyboardInset),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    child: Form(
                      key: form,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Nouveau membre', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 16),
                          TextFormField(controller: name, validator: vm.validateName, textCapitalization: TextCapitalization.words, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Nom complet', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder())),
                          const SizedBox(height: 12),
                          TextFormField(controller: phone, validator: vm.validatePhone, keyboardType: TextInputType.phone, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Téléphone', prefixIcon: Icon(Icons.phone_outlined), border: OutlineInputBorder())),
                          const SizedBox(height: 12),
                          TextFormField(controller: amount, validator: (value) { final parsed = int.tryParse(value ?? ''); return parsed == null || parsed <= 0 ? 'Montant invalide' : null; }, keyboardType: TextInputType.number, textInputAction: TextInputAction.done, decoration: const InputDecoration(labelText: 'Cotisation par tour (CDF)', prefixIcon: Icon(Icons.payments_outlined), border: OutlineInputBorder())),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: saving ? null : () async {
                                if (!(form.currentState?.validate() ?? false)) return;
                                setSheetState(() => saving = true);
                                final ok = await vm.addMember(name.text, phone.text, int.parse(amount.text));
                                if (!sheetContext.mounted) return;
                                if (!ok) {
                                  setSheetState(() => saving = false);
                                  ScaffoldMessenger.of(sheetContext).showSnackBar(const SnackBar(content: Text('Ce numéro est déjà inscrit.')));
                                  return;
                                }
                                Navigator.of(sheetContext).pop();
                              },
                              icon: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check),
                              label: Text(saving ? 'Enregistrement…' : 'Ajouter le membre'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      // showModalBottomSheet completes before its reverse transition has
      // fully detached the TextFormFields from these controllers.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      name.dispose();
      phone.dispose();
      amount.dispose();
    }
  }
}
