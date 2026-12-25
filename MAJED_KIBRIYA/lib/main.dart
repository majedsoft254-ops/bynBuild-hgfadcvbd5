import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const MajedKibriyaApp());

const gold = Color(0xFFD4AF37);
const categories = ['الكل','كبرياء','كرامة','هيبة','ثقة بالنفس','قوة شخصية','صمت','تجاهل','فخامة','حكمة','غيرة','حب','حزن'];

class Quote {
  final String text, category;
  const Quote(this.text, this.category);
}

const seedQuotes = <Quote>[
  Quote('أنا لا أبحث عن مكانة… أنا أصنع لنفسي مقاماً.','كبرياء'),
  Quote('كرامتي خط أحمر، ومن لا يعرف قدرها لا يلزمني.','كرامة'),
  Quote('الصمت أحياناً أبلغ من ألف رد.','صمت'),
  Quote('لا أقارن نفسي بأحد؛ لكل شخص طريقه وبصمته.','ثقة بالنفس'),
  Quote('أمضي بثبات، فالقيمة لا تحتاج إلى ضجيج.','هيبة'),
  Quote('من يعرف قيمته لا ينتظر تصفيق الآخرين.','كبرياء'),
  Quote('أختار راحتي، حتى لو لم يفهم الآخرون اختياري.','قوة شخصية'),
  Quote('لا أندم على طيبتي، لكنني تعلمت أين أضعها.','حكمة'),
  Quote('الفخامة أخلاق قبل أن تكون مظهراً.','فخامة'),
  Quote('ليس كل ابتعاد خسارة، بعض المسافات نجاة.','تجاهل'),
  Quote('ثقتي بنفسي لا تعني أنني أفضل من غيري، بل أنني أعرف نفسي.','ثقة بالنفس'),
  Quote('أحفظ الود، لكنني لا أتنازل عن كرامتي.','كرامة'),
  Quote('هدوئي اختيار، وليس عجزاً عن الكلام.','صمت'),
  Quote('كن عزيز النفس؛ فالعمر أقصر من مطاردة التقدير.','كبرياء'),
  Quote('الحكمة أن تعرف متى تتكلم ومتى يكون الصمت أبلغ.','حكمة'),
  Quote('ليس كل ما تعرفه يستحق أن تقوله؛ بعض الحكمة صمت.','حكمة'),
  Quote('الغيرة الصادقة اهتمام، لكن الثقة هي أساس العلاقة.','غيرة'),
  Quote('أغار لأنك تعني لي الكثير، لا لأنني أشك فيك.','غيرة'),
  Quote('الحب احترام واهتمام وطمأنينة، لا قيود وخوف.','حب'),
  Quote('من يحبك بصدق لا يجعلك تتسول الاهتمام.','حب'),
  Quote('قد يوجعنا الغياب، لكنه يعلمنا قيمة الحضور.','حزن'),
  Quote('لا تجعل غيرتك سبباً في جرح من تحب؛ تحدث بثقة وهدوء.','غيرة'),
  Quote('العقل الهادئ يرى حلولاً لا تراها العاطفة الغاضبة.','حكمة'),
];

class MajedKibriyaApp extends StatefulWidget {
  const MajedKibriyaApp({super.key});
  @override State<MajedKibriyaApp> createState() => _MajedKibriyaAppState();
}
class _MajedKibriyaAppState extends State<MajedKibriyaApp> {
  bool dark = true;
  @override void initState() { super.initState(); _loadTheme(); }
  Future<void> _loadTheme() async {
    final p=await SharedPreferences.getInstance();
    setState(()=>dark=p.getBool('darkMode') ?? true);
  }
  Future<void> _setDark(bool value) async {
    final p=await SharedPreferences.getInstance();
    await p.setBool('darkMode',value);
    setState(()=>dark=value);
  }
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false,
    title:'MAJED KIBRIYA',
    themeMode:dark?ThemeMode.dark:ThemeMode.light,
    darkTheme:ThemeData(useMaterial3:true,brightness:Brightness.dark,colorScheme:ColorScheme.fromSeed(seedColor:gold,brightness:Brightness.dark),scaffoldBackgroundColor:const Color(0xFF090909),appBarTheme:const AppBarTheme(backgroundColor:Color(0xFF090909),foregroundColor:gold,centerTitle:true),cardTheme:CardThemeData(color:const Color(0xFF171717),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),side:const BorderSide(color:Color(0xFF5B4920))))),
    theme:ThemeData(useMaterial3:true,brightness:Brightness.light,colorScheme:ColorScheme.fromSeed(seedColor:gold),scaffoldBackgroundColor:const Color(0xFFF7F3E8),appBarTheme:const AppBarTheme(backgroundColor:Color(0xFFFFFCF4),foregroundColor:Color(0xFF8A6815),centerTitle:true),cardTheme:CardThemeData(color:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(18),side:const BorderSide(color:Color(0xFFD8C58E))))),
    home:HomePage(dark:dark,onThemeChanged:_setDark),
  );
}

class HomePage extends StatefulWidget {
  final bool dark; final ValueChanged<bool> onThemeChanged;
  const HomePage({super.key,required this.dark,required this.onThemeChanged});
  @override State<HomePage> createState()=>_HomePageState();
}
class _HomePageState extends State<HomePage> {
  final search=TextEditingController();
  List<Quote> customQuotes=[];
  Set<String> favorites={};
  String category='الكل';
  int tab=0;
  bool onlyFavorites=false;
  List<Quote> get all=>[...seedQuotes,...customQuotes];
  @override void initState(){super.initState();load();}
  Future<void> load() async {
    final p=await SharedPreferences.getInstance();
    setState((){
      favorites=(p.getStringList('favorites')??[]).toSet();
      customQuotes=(p.getStringList('custom')??[]).map((s){final i=s.indexOf('|');return i<0?Quote(s,'منوعات'):Quote(s.substring(i+1),s.substring(0,i));}).toList();
    });
  }
  Future<void> toggle(Quote q) async {
    final p=await SharedPreferences.getInstance();
    setState(()=>favorites.contains(q.text)?favorites.remove(q.text):favorites.add(q.text));
    await p.setStringList('favorites',favorites.toList());
  }
  Future<void> addQuote(String value,String cat) async {
    if(value.trim().isEmpty)return;
    final p=await SharedPreferences.getInstance();
    setState(()=>customQuotes.insert(0,Quote(value.trim(),cat)));
    await p.setStringList('custom',customQuotes.map((q)=>'${q.category}|${q.text}').toList());
  }
  void copy(Quote q){Clipboard.setData(ClipboardData(text:q.text));ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تم نسخ العبارة')));}
  void share(Quote q)=>Share.share('${q.text}\n\n— MAJED KIBRIYA | المطور: ماجد برهوت');
  List<Quote> get filtered {
    final term=search.text.trim();
    return all.where((x)=>(category=='الكل'||x.category==category)&&(tab!=2||favorites.contains(x.text))&&(term.isEmpty||x.text.contains(term)||x.category.contains(term))).toList();
  }
  void addDialog(){
    final t=TextEditingController();String c='كبرياء';
    showDialog(context:context,builder:(ctx)=>AlertDialog(title:const Text('إضافة عبارة'),content:Column(mainAxisSize:MainAxisSize.min,children:[
      TextField(controller:t,maxLines:4,textDirection:TextDirection.rtl,decoration:const InputDecoration(hintText:'اكتب عبارتك هنا')),
      const SizedBox(height:12),
      StatefulBuilder(builder:(ctx,setLocal)=>DropdownButtonFormField<String>(value:c,items:categories.where((x)=>x!='الكل').map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>setLocal(()=>c=v!),decoration:const InputDecoration(labelText:'التصنيف')))
    ]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إلغاء')),FilledButton(onPressed:(){addQuote(t.text,c);Navigator.pop(ctx);},child:const Text('حفظ'))]));
  }
  Future<void> openSupport() async {
    Future<void> openExternal(Uri uri) async {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تعذر فتح التطبيق. تأكد من تثبيته واتصالك بالإنترنت.')),
        );
      }
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تواصل مع فريق الدعم', textAlign: TextAlign.center),
        content: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Tooltip(
              message: 'واتساب',
              child: InkWell(
                borderRadius: BorderRadius.circular(40),
                onTap: () {
                  Navigator.pop(ctx);
                  openExternal(Uri.https('wa.me', '/967783857897', {
                    'text': 'مرحباً، أحتاج إلى مساعدة بخصوص تطبيق MAJED KIBRIYA.',
                  }));
                },
                child: const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFF20B95A),
                  child: Icon(Icons.chat, color: Colors.white, size: 30),
                ),
              ),
            ),
            Tooltip(
              message: 'تيليجرام',
              child: InkWell(
                borderRadius: BorderRadius.circular(40),
                onTap: () async {
                  Navigator.pop(ctx);
                  final telegramUri = Uri(
                    scheme: 'tg',
                    host: 'resolve',
                    queryParameters: {'phone': '967783857897'},
                  );
                  final opened = await launchUrl(
                    telegramUri,
                    mode: LaunchMode.externalApplication,
                  );
                  if (!opened && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تعذر فتح حساب تيليجرام بهذا الرقم. تحقق من أن الرقم مسجل وأن إعدادات الخصوصية تسمح بالعثور عليه.')),
                    );
                  }
                },
                child: const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFF229ED9),
                  child: Icon(Icons.send, color: Colors.white, size: 28),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق')),
        ],
      ),
    );
  }
  Widget quoteList(){
    final items=filtered;
    if(items.isEmpty)return const Center(child:Text('لا توجد نتائج. جرّب كلمة أخرى أو غيّر التصنيف.'));
    return ListView.builder(physics:const ClampingScrollPhysics(),padding:const EdgeInsets.fromLTRB(14,8,14,18),itemCount:items.length,itemBuilder:(ctx,i){
      final item=items[i];final fav=favorites.contains(item.text);
      return Card(margin:const EdgeInsets.symmetric(vertical:6),child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        Row(children:[Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:4),decoration:BoxDecoration(color:gold.withOpacity(.16),borderRadius:BorderRadius.circular(20)),child:Text(item.category,style:const TextStyle(color:gold,fontSize:11))),const Spacer(),IconButton(onPressed:()=>toggle(item),icon:Icon(fav?Icons.favorite:Icons.favorite_border,color:fav?gold:null))]),
        Text(item.text,textAlign:TextAlign.center,style:const TextStyle(fontSize:18,height:1.7,fontWeight:FontWeight.w600)),
        const SizedBox(height:5),Row(mainAxisAlignment:MainAxisAlignment.center,children:[
          TextButton.icon(onPressed:()=>copy(item),icon:const Icon(Icons.copy,size:17),label:const Text('نسخ')),
          TextButton.icon(onPressed:()=>share(item),icon:const Icon(Icons.share,size:17),label:const Text('مشاركة')),
        ])
      ])));
    });
  }
  Widget homeContent(){
    return Column(children:[
      Container(width:double.infinity,margin:const EdgeInsets.fromLTRB(14,8,14,12),padding:const EdgeInsets.all(17),decoration:BoxDecoration(borderRadius:BorderRadius.circular(22),gradient:const LinearGradient(colors:[Color(0xFF3A2C0D),Color(0xFF15120A)]),border:Border.all(color:gold.withOpacity(.65))),child:const Column(children:[
        Icon(Icons.workspace_premium,color:gold,size:34),SizedBox(height:7),
        Text('MAJED KIBRIYA',style:TextStyle(color:gold,fontWeight:FontWeight.w900,fontSize:21,letterSpacing:1.2)),
        Text('عبارات تليق بأصحاب العزة والكرامة',style:TextStyle(color:Colors.white70))
      ])),
      Padding(padding:const EdgeInsets.symmetric(horizontal:14),child:Row(children:[
        Expanded(child:statCard('كل العبارات','${all.length}',Icons.format_quote)),
        const SizedBox(width:8),Expanded(child:statCard('المفضلة','${favorites.length}',Icons.favorite)),
        const SizedBox(width:8),Expanded(child:statCard('التصنيفات','${categories.length-1}',Icons.category)),
      ])),
      Padding(padding:const EdgeInsets.all(14),child:TextField(controller:search,onChanged:(_)=>setState(()=>{}),decoration:InputDecoration(hintText:'ابحث عن عبارة أو حكمة أو غيرة...',prefixIcon:const Icon(Icons.search,color:gold),suffixIcon:search.text.isNotEmpty?IconButton(onPressed:(){search.clear();setState((){});},icon:const Icon(Icons.close)):null,filled:true,fillColor:widget.dark?const Color(0xFF171717):Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none)))),
      SizedBox(height:40,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:10),children:categories.map((c)=>Padding(padding:const EdgeInsets.symmetric(horizontal:4),child:ChoiceChip(label:Text(c),selected:category==c,onSelected:(_)=>setState(()=>category=c),selectedColor:gold,labelStyle:TextStyle(color:category==c?Colors.black:null)))).toList())),
      Padding(padding:const EdgeInsets.symmetric(horizontal:16,vertical:6),child:Row(children:[Text('النتائج: ${filtered.length}'),const Spacer(),TextButton.icon(onPressed:addDialog,icon:const Icon(Icons.add),label:const Text('إضافة عبارة'))])),
      Expanded(child:quoteList()),
    ]);
  }
  Widget statCard(String label,String value,IconData icon)=>Card(child:Padding(padding:const EdgeInsets.symmetric(vertical:11,horizontal:5),child:Column(children:[Icon(icon,color:gold,size:20),const SizedBox(height:4),Text(value,style:const TextStyle(fontWeight:FontWeight.bold,fontSize:18,color:gold)),Text(label,style:const TextStyle(fontSize:10))])));
  Widget categoriesPage()=>GridView.count(padding:const EdgeInsets.all(16),crossAxisCount:2,childAspectRatio:2.4,crossAxisSpacing:10,mainAxisSpacing:10,children:categories.where((c)=>c!='الكل').map((c)=>Card(child:InkWell(borderRadius:BorderRadius.circular(18),onTap:(){setState(()=>category=c);},child:Center(child:Text(c,style:const TextStyle(color:gold,fontWeight:FontWeight.bold,fontSize:16)))))).toList());
  void showPrivacy(){
    showDialog(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('الخصوصية وحماية البيانات'),
      content:const SingleChildScrollView(child:Text('خصوصيتك مهمة لدينا.\n\n• البحث والعبارات والمفضلة والعبارات التي تضيفها تُحفظ محلياً على جهازك.\n• لا يتطلب التطبيق إنشاء حساب أو إدخال بيانات شخصية.\n• لا يرسل التطبيق سجل البحث أو المفضلة إلى خادم.\n• لا تتم مشاركة أي عبارة أو رسالة دعم إلا عندما تختار زر المشاركة بنفسك.\n• حذف بيانات التطبيق من إعدادات الهاتف قد يؤدي إلى حذف بياناتك المحلية.')),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:const Text('إغلاق'))],
    ));
  }
  Widget settingsPage()=>ListView(padding:const EdgeInsets.all(16),children:[
    Card(child:SwitchListTile(value:widget.dark,onChanged:widget.onThemeChanged,secondary:Icon(widget.dark?Icons.dark_mode:Icons.light_mode,color:gold),title:const Text('الوضع الداكن'),subtitle:const Text('التبديل بين المظهر الداكن والفاتح'))),
    Card(child:ListTile(leading:const Icon(Icons.support_agent,color:gold),title:const Text('تواصل مع فريق الدعم'),subtitle:const Text('اكتب رسالتك وشاركها باختيارك'),trailing:const Icon(Icons.chevron_left),onTap:openSupport)),
    Card(child:ListTile(leading:const Icon(Icons.privacy_tip_outlined,color:gold),title:const Text('الخصوصية وحماية البيانات'),subtitle:const Text('كيف يتعامل التطبيق مع بياناتك'),trailing:const Icon(Icons.chevron_left),onTap:showPrivacy)),
    Card(child:ListTile(leading:const Icon(Icons.code,color:gold),title:const Text('مطور البرنامج'),subtitle:const Text('ماجد برهوت'),trailing:const Icon(Icons.chevron_left),onTap:()=>showAboutDialog(context:context,applicationName:'MAJED KIBRIYA',applicationVersion:'1.0.0',applicationLegalese:'تطوير وتصميم: ماجد برهوت'))),
    Card(child:ListTile(leading:const Icon(Icons.info_outline,color:gold),title:const Text('حول البرنامج'),subtitle:const Text('عبارات، كبرياء، حكم، غيرة، ومفضلة'),onTap:()=>showAboutDialog(context:context,applicationName:'MAJED KIBRIYA',applicationVersion:'1.0.0',applicationLegalese:'تطوير وتصميم: ماجد برهوت'))),
  ]);
  @override Widget build(BuildContext context){
    final titles=['الرئيسية','التصنيفات','المفضلة','الإعدادات'];
    return Directionality(textDirection:TextDirection.rtl,child:Scaffold(
      appBar:AppBar(title:Row(mainAxisSize:MainAxisSize.min,children:[
        ClipRRect(borderRadius:BorderRadius.circular(9),child:Image.asset('assets/app_icon.png',width:34,height:34,fit:BoxFit.cover)),
        const SizedBox(width:9),
        Column(mainAxisSize:MainAxisSize.min,children:[Text('MAJED KIBRIYA',style:const TextStyle(fontWeight:FontWeight.w900,letterSpacing:1.1)),Text(titles[tab],style:const TextStyle(fontSize:11,color:gold))])
      ]),actions:[
        PopupMenuButton<String>(icon:const Icon(Icons.more_vert),onSelected:(v){if(v=='add')addDialog();if(v=='support')openSupport();if(v=='settings')setState(()=>tab=3);},itemBuilder:(_)=>const [PopupMenuItem(value:'add',child:ListTile(leading:Icon(Icons.add),title:Text('إضافة عبارة'))),PopupMenuItem(value:'support',child:ListTile(leading:Icon(Icons.support_agent),title:Text('الدعم الفني'))),PopupMenuItem(value:'settings',child:ListTile(leading:Icon(Icons.settings),title:Text('الإعدادات')))])
      ]),
      body:Stack(children:[
        Positioned.fill(child:Image.asset('assets/background.png',fit:BoxFit.cover)),
        Positioned.fill(child:Container(color:widget.dark?Colors.black.withOpacity(.79):const Color(0xFFF8F3E7).withOpacity(.84))),
        SafeArea(child:tab==0?homeContent():tab==1?categoriesPage():tab==2?Column(children:[Padding(padding:const EdgeInsets.all(14),child:Text('عباراتك المحفوظة: ${favorites.length}',style:const TextStyle(color:gold,fontWeight:FontWeight.bold))),Expanded(child:quoteList())]):settingsPage()),
      ]),
      floatingActionButton:tab==0?FloatingActionButton(backgroundColor:gold,foregroundColor:Colors.black,onPressed:addDialog,child:const Icon(Icons.edit)):null,
      bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const [
        NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home),label:'الرئيسية'),
        NavigationDestination(icon:Icon(Icons.grid_view_outlined),selectedIcon:Icon(Icons.grid_view),label:'التصنيفات'),
        NavigationDestination(icon:Icon(Icons.favorite_border),selectedIcon:Icon(Icons.favorite),label:'المفضلة'),
        NavigationDestination(icon:Icon(Icons.settings_outlined),selectedIcon:Icon(Icons.settings),label:'الإعدادات'),
      ]),
    ));
  }
}
