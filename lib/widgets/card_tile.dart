import 'dart:io';
import 'package:flutter/material.dart';
import '../models/wallet_card.dart';
import '../services/local_db.dart';
import '../services/google_cloud_service.dart';

class CardTile extends StatelessWidget {
  final WalletCard card; final VoidCallback onChanged;
  const CardTile({super.key,required this.card,required this.onChanged});
  IconData get icon=>switch(card.category){'Government ID'=>Icons.badge_outlined,'Bank Card'=>Icons.credit_card_rounded,'Vehicle'=>Icons.directions_car_outlined,'Insurance'=>Icons.health_and_safety_outlined,'Education'=>Icons.school_outlined,_=>Icons.folder_outlined};
  @override Widget build(BuildContext context){
    final theme=Theme.of(context);
    return Card(margin:const EdgeInsets.only(bottom:10),child:ListTile(
      contentPadding:const EdgeInsets.all(12),
      leading:Container(width:52,height:52,decoration:BoxDecoration(color:theme.colorScheme.primaryContainer,borderRadius:BorderRadius.circular(15)),child:card.frontPath!=null&&File(card.frontPath!).existsSync()?ClipRRect(borderRadius:BorderRadius.circular(15),child:Image.file(File(card.frontPath!),fit:BoxFit.cover)):Icon(icon,color:theme.colorScheme.primary)),
      title:Text(card.title,style:const TextStyle(fontWeight:FontWeight.w700)),
      subtitle:Text('${card.category}  •  ${card.idNumber.isEmpty?'No number':_mask(card.idNumber)}\n${card.holderName}',maxLines:2),
      isThreeLine:true,
      trailing:PopupMenuButton<String>(onSelected:(v)async{if(v=='favorite'){await LocalDb.instance.save(card.copyWith(favorite:!card.favorite));}if(v=='delete'){await LocalDb.instance.delete(card.id);try{await GoogleCloudService.instance.deleteCard(card.id);}catch(_){}}onChanged();},itemBuilder:(_)=>[PopupMenuItem(value:'favorite',child:Text(card.favorite?'Remove favourite':'Add favourite')),const PopupMenuItem(value:'delete',child:Text('Delete'))],icon:Icon(card.favorite?Icons.star:Icons.more_vert,color:card.favorite?Colors.amber:null)),
    ));
  }
  String _mask(String s)=>s.length<5?'••••': '${'•'*(s.length-4)}${s.substring(s.length-4)}';
}
