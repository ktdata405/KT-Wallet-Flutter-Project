import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/wallet_card.dart';
import '../services/local_db.dart';
import '../services/google_auth_service.dart';
import '../services/google_cloud_service.dart';

class AddCardScreen extends StatefulWidget { const AddCardScreen({super.key}); @override State<AddCardScreen> createState()=>_AddCardScreenState(); }
class _AddCardScreenState extends State<AddCardScreen>{
  final form=GlobalKey<FormState>(); final title=TextEditingController(); final holder=TextEditingController(); final number=TextEditingController(); final issue=TextEditingController(); final expiry=TextEditingController(); final notes=TextEditingController();
  final picker=ImagePicker(); String category='Government ID'; String? front,back; bool saving=false;
  final categories=['Government ID','Bank Card','Vehicle','Insurance','Education','Health','Travel','Custom'];
  Future<void> pick(bool isFront) async { final x=await picker.pickImage(source:ImageSource.gallery,imageQuality:88);if(x!=null)setState(()=>isFront?front=x.path:back=x.path); }
  Future<void> save() async {
    if(!form.currentState!.validate())return;
    setState(()=>saving=true);
    final now=DateTime.now().toIso8601String();
    var card=WalletCard(id:const Uuid().v4(),title:title.text.trim(),category:category,holderName:holder.text.trim(),idNumber:number.text.trim(),issueDate:issue.text.trim(),expiryDate:expiry.text.trim(),notes:notes.text.trim(),frontPath:front,backPath:back,createdAt:now,updatedAt:now);
    await LocalDb.instance.save(card);
    try {
      if(await GoogleAuthService.instance.currentUser != null){
        final f=await GoogleCloudService.instance.uploadPhoto(front,'front');
        final b=await GoogleCloudService.instance.uploadPhoto(back,'back');
        card=card.copyWith(frontDriveFileId:f,backDriveFileId:b);
        await LocalDb.instance.save(card);
        await GoogleCloudService.instance.ensureHeader();
        await GoogleCloudService.instance.upsertCard(card);
      }
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Saved locally. Cloud sync pending: $e')));
    }
    if(mounted){setState(()=>saving=false);Navigator.pop(context);}
  }
  @override void dispose(){for(final c in [title,holder,number,issue,expiry,notes]){c.dispose();}super.dispose();}
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:const Text('Add document')),
    body:Form(key:form,child:ListView(padding:const EdgeInsets.all(18),children:[
      Text('Document details',style:Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight:FontWeight.w800)),
      const SizedBox(height:16),
      DropdownButtonFormField<String>(value:category,decoration:const InputDecoration(labelText:'Category'),items:categories.map((e)=>DropdownMenuItem(value:e,child:Text(e))).toList(),onChanged:(v)=>setState(()=>category=v!)),
      const SizedBox(height:12),
      _field(title,'Document name',required:true),const SizedBox(height:12),
      _field(holder,'Name on document'),const SizedBox(height:12),
      _field(number,'ID / document number'),const SizedBox(height:12),
      Row(children:[Expanded(child:_field(issue,'Issue date')),const SizedBox(width:10),Expanded(child:_field(expiry,'Expiry date'))]),
      const SizedBox(height:12),_field(notes,'Notes',max:3),
      const SizedBox(height:20),Text('Document photos',style:Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight:FontWeight.bold)),
      const SizedBox(height:10),
      Row(children:[Expanded(child: _photoButton('Front side',front,()=>pick(true))),const SizedBox(width:12),Expanded(child:_photoButton('Back side',back,()=>pick(false)))]),
      const SizedBox(height:24),
      FilledButton(onPressed:saving?null:save,style:FilledButton.styleFrom(minimumSize:const Size.fromHeight(54)),child:saving?const SizedBox(width:22,height:22,child:CircularProgressIndicator(strokeWidth:2)):const Text('Save to wallet')),
      const SizedBox(height:10),const Text('Photos and card details are saved locally first. Sign in with Google to enable cloud backup.',textAlign:TextAlign.center,style:TextStyle(fontSize:12,color:Colors.grey)),
    ])),
  );
  Widget _field(TextEditingController c,String label,{bool required=false,int max=1})=>TextFormField(controller:c,maxLines:max,validator:required?(v)=>v==null||v.trim().isEmpty?'Required':null:null,decoration:InputDecoration(labelText:label));
  Widget _photoButton(String label,String? path,VoidCallback tap)=>InkWell(onTap:tap,borderRadius:BorderRadius.circular(16),child:Container(height:112,decoration:BoxDecoration(borderRadius:BorderRadius.circular(16),border:Border.all(color:Theme.of(context).dividerColor)),child:path==null?Column(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.add_a_photo_outlined),const SizedBox(height:6),Text(label)]):ClipRRect(borderRadius:BorderRadius.circular(16),child:Image.file(File(path),fit:BoxFit.cover,width:double.infinity))));
}
