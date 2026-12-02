import 'package:flutter/material.dart';
import '../models/wallet_card.dart';
import '../services/local_db.dart';
import '../widgets/card_tile.dart';
import 'add_card_screen.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onOpenWallet;
  const DashboardScreen({super.key, required this.onOpenWallet});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}
class _DashboardScreenState extends State<DashboardScreen> {
  List<WalletCard> cards = [];
  @override
  void initState() { super.initState(); refresh(); }
  Future<void> refresh() async { cards = await LocalDb.instance.all(); if (mounted) setState(() {}); }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = cards.map((e) => e.category).toSet().length;
    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 28), children: [
        Row(children: [
          Container(width: 44,height: 44,decoration: BoxDecoration(color: theme.colorScheme.primary,borderRadius: BorderRadius.circular(15)),child: const Icon(Icons.account_balance_wallet_rounded,color: Colors.white)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
            Text('KT -Wallet',style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            Text('Your documents, in one place',style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ])),
          IconButton(onPressed: refresh, icon: const Icon(Icons.refresh_rounded)),
        ]),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(colors: [Color(0xFF2749A8),Color(0xFF6489E9)],begin: Alignment.topLeft,end: Alignment.bottomRight),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start,children: [
            const Text('YOUR DIGITAL WALLET',style: TextStyle(color: Colors.white70,fontSize: 11,letterSpacing: 1.5,fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Text('${cards.length.toString().padLeft(2,'0')} documents',style: const TextStyle(color: Colors.white,fontSize: 29,fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            const Text('Safely organised for everyday access',style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 20),
            Row(children: [
              _stat('CARDS', '${cards.length}'),
              const SizedBox(width: 28),
              _stat('CATEGORIES', '$categories'),
              const Spacer(),
              const Icon(Icons.shield_moon_outlined,color: Colors.white,size: 30),
            ]),
          ]),
        ),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
          Text('Quick access',style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          TextButton(onPressed: widget.onOpenWallet,child: const Text('View all')),
        ]),
        const SizedBox(height: 8),
        Wrap(spacing: 10,runSpacing: 10,children: [
          _quick(context,'Government ID',Icons.badge_outlined,const Color(0xFFEAF0FF)),
          _quick(context,'Bank cards',Icons.credit_card_rounded,const Color(0xFFE8F7F2)),
          _quick(context,'Vehicle',Icons.directions_car_outlined,const Color(0xFFFFF2E5)),
          _quick(context,'Certificates',Icons.school_outlined,const Color(0xFFF5ECFF)),
        ]),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,children: [
          Text('Recently added',style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          Text('${cards.length} saved',style: theme.textTheme.bodySmall),
        ]),
        const SizedBox(height: 10),
        if (cards.isEmpty) _empty(context) else ...cards.take(3).map((c)=>CardTile(card:c,onChanged:refresh)),
        const SizedBox(height: 16),
        FilledButton.icon(onPressed: () async {
          await Navigator.push(context,MaterialPageRoute(builder: (_) => const AddCardScreen()));
          refresh();
        },icon: const Icon(Icons.add),label: const Text('Add a document'),style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54))),
      ]),
    );
  }
  Widget _stat(String label,String value)=>Column(crossAxisAlignment: CrossAxisAlignment.start,children:[
    Text(value,style: const TextStyle(color: Colors.white,fontSize: 20,fontWeight: FontWeight.bold)),
    Text(label,style: const TextStyle(color: Colors.white70,fontSize: 10,letterSpacing: 1)),
  ]);
  Widget _quick(BuildContext c,String label,IconData icon,Color color)=>Container(
    width: (MediaQuery.of(c).size.width-50)/2,padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Theme.of(c).cardTheme.color,borderRadius: BorderRadius.circular(18)),
    child: Row(children:[CircleAvatar(backgroundColor:color,child:Icon(icon,color:const Color(0xFF334A80))),const SizedBox(width:10),Expanded(child:Text(label,style: const TextStyle(fontWeight:FontWeight.w600,fontSize:12)))]),
  );
  Widget _empty(BuildContext c)=>Container(padding: const EdgeInsets.all(22),decoration: BoxDecoration(color:Theme.of(c).cardTheme.color,borderRadius:BorderRadius.circular(20)),child: const Column(children:[Icon(Icons.folder_open_outlined,size:36),SizedBox(height:8),Text('Your wallet is ready'),Text('Add your first document to get started.')]));
}
