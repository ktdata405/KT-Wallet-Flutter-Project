import 'package:flutter/material.dart';
import '../models/wallet_card.dart';
import '../services/local_db.dart';
import '../widgets/card_tile.dart';
import 'add_card_screen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override State<WalletScreen> createState()=>_WalletScreenState();
}
class _WalletScreenState extends State<WalletScreen>{
  List<WalletCard> cards=[]; String query=''; String category='All';
  @override void initState(){super.initState();load();}
  Future<void> load() async {cards=await LocalDb.instance.all();if(mounted)setState((){});}
  @override Widget build(BuildContext context){
    final cats=['All',...cards.map((e)=>e.category).toSet()];
    final shown=cards.where((c)=>(category=='All'||c.category==category)&&('${c.title} ${c.idNumber} ${c.holderName}'.toLowerCase().contains(query.toLowerCase()))).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('My Wallet',style:TextStyle(fontWeight:FontWeight.w800)),actions:[IconButton(onPressed:load,icon:const Icon(Icons.sync))]),
      floatingActionButton: FloatingActionButton.extended(onPressed:()async{await Navigator.push(context,MaterialPageRoute(builder:(_)=>const AddCardScreen()));load();},icon:const Icon(Icons.add),label:const Text('Add card')),
      body: Column(children:[
        Padding(padding:const EdgeInsets.fromLTRB(18,8,18,12),child:TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Search your documents'))),
        SizedBox(height:42,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:16),children:cats.map((c)=>Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(c),selected:category==c,onSelected:(_)=>setState(()=>category=c)))).toList())),
        Expanded(child:shown.isEmpty?const Center(child:Text('No documents found')):ListView.builder(padding:const EdgeInsets.fromLTRB(16,10,16,90),itemCount:shown.length,itemBuilder:(_,i)=>CardTile(card:shown[i],onChanged:load))),
      ]),
    );
  }
}
