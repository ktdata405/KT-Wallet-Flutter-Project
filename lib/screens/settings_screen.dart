import 'package:flutter/material.dart';
import '../services/google_auth_service.dart';
import '../services/google_cloud_service.dart';

class SettingsScreen extends StatefulWidget {
  final ThemeMode themeMode; final ValueChanged<ThemeMode> onThemeChanged;
  const SettingsScreen({super.key,required this.themeMode,required this.onThemeChanged});
  @override State<SettingsScreen> createState()=>_SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen>{
  String? email; bool busy=false;
  @override void initState(){super.initState();GoogleAuthService.instance.currentUser.then((u){if(mounted)setState(()=>email=u?.email);});}
  Future<void> connect()async{setState(()=>busy=true);try{final u=await GoogleAuthService.instance.signIn();if(u!=null){email=u.email;await GoogleCloudService.instance.ensureHeader();}}catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Google setup: $e')));}if(mounted)setState(()=>busy=false);}
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    Text('Settings',style:Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight:FontWeight.w800)),
    const SizedBox(height:18),
    Card(child:ListTile(leading:const CircleAvatar(child:Icon(Icons.cloud_outlined)),title:const Text('Google account'),subtitle:Text(email??'Not connected'),trailing:busy?const CircularProgressIndicator():TextButton(onPressed:email==null?connect:()async{await GoogleAuthService.instance.signOut();setState(()=>email=null);},child:Text(email==null?'Connect':'Sign out')))),
    const SizedBox(height:12),
    Card(child:Column(children:[
      const ListTile(leading:Icon(Icons.palette_outlined),title:Text('Appearance')),
      RadioListTile<ThemeMode>(value:ThemeMode.system,groupValue:widget.themeMode,title:const Text('System default'),onChanged:(v)=>widget.onThemeChanged(v!)),
      RadioListTile<ThemeMode>(value:ThemeMode.light,groupValue:widget.themeMode,title:const Text('Light'),onChanged:(v)=>widget.onThemeChanged(v!)),
      RadioListTile<ThemeMode>(value:ThemeMode.dark,groupValue:widget.themeMode,title:const Text('Dark'),onChanged:(v)=>widget.onThemeChanged(v!)),
    ])),
    const SizedBox(height:12),
    const Card(child:Column(children:[
      ListTile(leading:Icon(Icons.fingerprint),title:Text('App lock'),subtitle:Text('Biometric/PIN lock can be enabled in the next security setup step')),
      Divider(height:1),
      ListTile(leading:Icon(Icons.backup_outlined),title:Text('Cloud backup'),subtitle:Text('Drive photos + Sheets card details')),
      Divider(height:1),
      ListTile(leading:Icon(Icons.privacy_tip_outlined),title:Text('Privacy'),subtitle:Text('Your Drive files are uploaded privately. Spreadsheet values are plain text as configured.')),
    ])),
    const SizedBox(height:20),
    const Text('KT -Wallet  •  Version 1.0.0',textAlign:TextAlign.center,style:TextStyle(color:Colors.grey)),
  ]);
}
