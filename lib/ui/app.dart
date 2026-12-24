import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../models/app_models.dart';
import '../providers/app_providers.dart';

const ink = Color(0xFF20243A);
const muted = Color(0xFF777F91);
const purple = Color(0xFF6C63D9);
const canvas = Color(0xFFF6F6FB);
const habitIconKeys = ['book-open','book','droplet','activity','brain','moon','code','heart'];
IconData iconForHabit(String key) {
  switch (key) {
    case 'book': return LucideIcons.book;
    case 'droplet': return LucideIcons.droplet;
    case 'activity': return LucideIcons.activity;
    case 'brain': return LucideIcons.brain;
    case 'moon': return LucideIcons.moon;
    case 'code': return LucideIcons.code;
    case 'heart': return LucideIcons.heart;
    default: return LucideIcons.bookOpen;
  }
}

class HabitFlowApp extends StatelessWidget {
  const HabitFlowApp({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      title: 'HabitFlow', debugShowCheckedModeBanner: false,
      themeMode: settings.materialTheme,
      theme: _theme(Brightness.light), darkTheme: _theme(Brightness.dark),
      home: const AppGate(),
    );
  }
  ThemeData _theme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final base = ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: purple, brightness: brightness), useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: dark ? const Color(0xFF151622) : canvas,
      textTheme: base.textTheme.apply(fontFamily: 'DM Sans', bodyColor: dark ? Colors.white : ink, displayColor: dark ? Colors.white : ink),
      appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0),
      navigationBarTheme: NavigationBarThemeData(height: 72, indicatorColor: purple.withValues(alpha: .14)),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))),
      cardTheme: CardThemeData(color: dark ? const Color(0xFF212333) : Colors.white, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
    );
  }
}

class AppGate extends StatefulWidget {
  const AppGate({super.key});
  @override
  State<AppGate> createState() => _AppGateState();
}
class _AppGateState extends State<AppGate> {
  bool _splashComplete = false;
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _splashComplete = true);
    });
  }
  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final habits = context.read<HabitProvider>();
    if (!_splashComplete || !auth.loaded) return const SplashScreen();
    habits.refreshFor(auth.email);
    return auth.email == null ? const AuthScreen() : const MainShell();
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override Widget build(BuildContext context) => Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(LucideIcons.checkCheck, color: purple, size: 64),
    const SizedBox(height: 12), Text('HabitFlow', style: GoogleFonts.bricolageGrotesque(fontSize: 32, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8), const CircularProgressIndicator(),
  ])));
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override State<AuthScreen> createState() => _AuthScreenState();
}
class _AuthScreenState extends State<AuthScreen> {
  final name = TextEditingController(); final email = TextEditingController(); bool busy = false;
  @override void dispose() { name.dispose(); email.dispose(); super.dispose(); }
  Future<void> submit() async {
    setState(() => busy = true);
    try { await context.read<AuthProvider>().signIn(name.text, email.text); }
    catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()))); }
    if (mounted) setState(() => busy = false);
  }
  @override Widget build(BuildContext context) => Scaffold(body: Center(child: SingleChildScrollView(
    padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Icon(LucideIcons.checkCheck, color: purple, size: 58), const SizedBox(height: 20),
      Text('HabitFlow', textAlign: TextAlign.center, style: GoogleFonts.bricolageGrotesque(fontSize: 34, fontWeight: FontWeight.bold)),
      const Text('Build better habits, one day at a time.', textAlign: TextAlign.center, style: TextStyle(color: muted)),
      const SizedBox(height: 32), const Text('Welcome', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8), const Text('Use your email to create a local profile or return to an existing one. No cloud account is created.'),
      const SizedBox(height: 20), TextField(controller: name, decoration: const InputDecoration(labelText: 'Your name (for new profile)', border: OutlineInputBorder())),
      const SizedBox(height: 12), TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email address', border: OutlineInputBorder())),
      const SizedBox(height: 18), FilledButton(onPressed: busy ? null : submit, child: Text(busy ? 'Please wait…' : 'Continue')),
    ])))));
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override State<MainShell> createState() => _MainShellState();
}
class _MainShellState extends State<MainShell> {
  int index = 0;
  @override Widget build(BuildContext context) {
    final pages = [const HomeScreen(), const HabitsScreen(), const ProgressScreen(), const RemindersScreen(), const ProfileScreen()];
    final wide = MediaQuery.sizeOf(context).width >= 840;
    return Scaffold(
      appBar: AppBar(title: Text(['Today','My Habits','Progress','Reminders','Profile'][index], style: GoogleFonts.bricolageGrotesque(fontWeight: FontWeight.bold))),
      body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: Row(children: [
        if (wide) NavigationRail(selectedIndex: index, onDestinationSelected: (v)=>setState(()=>index=v), labelType: NavigationRailLabelType.all,
          destinations: const [NavigationRailDestination(icon: Icon(LucideIcons.home), label: Text('Home')),NavigationRailDestination(icon: Icon(LucideIcons.listChecks), label: Text('Habits')),NavigationRailDestination(icon: Icon(LucideIcons.activity), label: Text('Progress')),NavigationRailDestination(icon: Icon(LucideIcons.bell), label: Text('Reminders')),NavigationRailDestination(icon: Icon(LucideIcons.userRound), label: Text('Profile'))]),
        Expanded(child: IndexedStack(index: index, children: pages)),
      ]))),
      bottomNavigationBar: wide ? null : NavigationBar(labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected, selectedIndex: index, onDestinationSelected: (v)=>setState(()=>index=v), destinations: const [
        NavigationDestination(icon: Icon(LucideIcons.home), label: 'Home'), NavigationDestination(icon: Icon(LucideIcons.listChecks), label: 'Habits'),
        NavigationDestination(icon: Icon(LucideIcons.activity), label: 'Progress'), NavigationDestination(icon: Icon(LucideIcons.bell), label: 'Alerts'),
        NavigationDestination(icon: Icon(LucideIcons.userRound), label: 'Profile')]),
      floatingActionButton: index == 1 ? FloatingActionButton(onPressed: () => _habitEditor(context), child: const Icon(LucideIcons.plus)) : null,
    );
  }
}

Future<void> _habitEditor(BuildContext context, [Habit? existing]) async {
  final name = TextEditingController(text: existing?.name ?? '');
  String iconKey = existing?.emoji ?? 'book-open';
  final times = List<String>.from(existing?.times ?? []);
  bool reminders = existing?.remindersOn ?? true;
  await showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (sheet) => StatefulBuilder(builder: (context,set) => Padding(
    padding: EdgeInsets.fromLTRB(20,20,20,MediaQuery.viewInsetsOf(context).bottom+24),
    child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(existing == null ? 'Create habit' : 'Edit habit', style: const TextStyle(fontSize: 22,fontWeight: FontWeight.bold)),
      const SizedBox(height: 14), TextField(controller: name, decoration: const InputDecoration(labelText: 'Habit name', border: OutlineInputBorder())),
      const SizedBox(height: 10), DropdownButtonFormField<String>(
        initialValue: iconKey,
        decoration: const InputDecoration(labelText: 'Habit icon', border: OutlineInputBorder()),
        items: habitIconKeys.map((key) => DropdownMenuItem(value: key, child: Row(children: [Icon(iconForHabit(key)), const SizedBox(width: 10), Text(key)]))).toList(),
        onChanged: (value) { if (value != null) set(() => iconKey = value); },
      ),
      const SizedBox(height: 12), const Text('Reminder times (up to 10). Add at least one, or turn reminders off.'),
      Wrap(spacing: 8, children: [...times.map((t)=>InputChip(label: Text(t), onDeleted: ()=>set(()=>times.remove(t)))), ActionChip(label: const Text('+ Add time'), onPressed: times.length>=10 ? null : () async {
        final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
        if (t != null) {
          final value = "${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}";
          if (!times.contains(value)) set(() { times.add(value); times.sort(); });
        }
      })]),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Enable reminders'), value: reminders, onChanged: (v)=>set(()=>reminders=v),
      ),
      FilledButton(onPressed: () async {
        if (name.text.trim().isEmpty || (reminders && times.isEmpty)) return;
        final provider = context.read<HabitProvider>();
        if (existing == null) { await provider.add(name.text.trim(), iconKey, times, reminders); }
        else { await provider.edit(existing, name.text.trim(), iconKey, times, reminders); }
        if (context.mounted) Navigator.pop(sheet);
      }, child: const Text('Save habit')),
    ])))));
  Future<void>.delayed(const Duration(milliseconds: 500), name.dispose);
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>(); final habits = context.watch<HabitProvider>().habits;
    final today = dayKey(DateTime.now());
    final done = habits.where((h) { final l=context.read<HabitProvider>().log(h.id,today); return l!=null && l.done.length>=l.total && l.total>0; }).length;
    return ListView(padding: const EdgeInsets.all(18), children: [
      Text('Welcome back, ${auth.profile?.name ?? ''}!', style: GoogleFonts.bricolageGrotesque(fontSize: 27,fontWeight: FontWeight.bold)),
      const Text('A little progress adds up.', style: TextStyle(color: muted)), const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: purple, borderRadius: BorderRadius.circular(28)),
        child: Row(children: [
          Expanded(child: Text('$done of ${habits.length} habits done today',
              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))),
          SizedBox(width: 64, height: 64, child: CircularProgressIndicator(
              value: habits.isEmpty ? 0 : done / habits.length, strokeWidth: 8,
              color: Colors.white, backgroundColor: Colors.white24)),
        ]),
      ),
      const SizedBox(height: 16), if (habits.isEmpty) const _Panel(child: Text('No habits yet. Open My Habits and add your first routine.')),
      ...habits.map((h)=>InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: ()=>Navigator.of(context).push(MaterialPageRoute<void>(builder: (_)=>HabitDetailsScreen(habit:h))),
        child:_HabitTile(habit:h, date:today))),
    ]);
  }
}
class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});
  @override Widget build(BuildContext context) {
    final habits=context.watch<HabitProvider>().habits;
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('Your routines',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
      const Text('Create habits and choose one or more reminder times.',style:TextStyle(color:muted)),
      const SizedBox(height:12),
      ...habits.map((h)=>Card(child: ListTile(leading: CircleAvatar(child: Icon(iconForHabit(h.emoji))), title: Text(h.name), subtitle: Text(h.times.isEmpty?'No times':h.times.join(' · ')),
        onTap: ()=>_habitEditor(context,h), trailing: IconButton(icon: const Icon(LucideIcons.trash2), onPressed: () async {
          final provider = context.read<HabitProvider>();
          final yes = await showDialog<bool>(context: context, builder: (d) => AlertDialog(
            title: Text('Delete ${h.name}?'), content: const Text('Its history will be deleted too.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('Cancel')),
              FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('Delete')),
            ]));
          if (yes == true) await provider.remove(h);
        })))),
      const SizedBox(height: 12), FilledButton.icon(onPressed: ()=>_habitEditor(context), icon: const Icon(LucideIcons.plus), label: const Text('Add habit')),
    ]);
  }
}
class _HabitTile extends StatelessWidget {
  final Habit habit; final String date;
  const _HabitTile({required this.habit,required this.date});
  @override Widget build(BuildContext context) {
    final provider=context.watch<HabitProvider>(); final log=provider.log(habit.id,date); final slots=habit.slots;
    final count=log?.done.length??0; final total=log?.total??slots.length; final complete=count>=total;
    return _Panel(child: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      Row(children:[CircleAvatar(backgroundColor:purple.withValues(alpha:.14),child:Icon(iconForHabit(habit.emoji),color:purple)),const SizedBox(width:12),Expanded(child:Text(habit.name,style:const TextStyle(fontWeight:FontWeight.bold))),Text('$count/$total')]),
      const SizedBox(height:8), Wrap(spacing:8,runSpacing:6,children:slots.map((slot)=>FilterChip(label:Text(slot=='day'?'Complete':slot),selected:log?.done.contains(slot)??false,
        onSelected:(_)=>provider.toggle(habit,date,slot))).toList()),
      if(complete) const Text('Completed for today',style:TextStyle(color:Colors.green)),
    ]));
  }
}
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});
  @override Widget build(BuildContext context) {
    final p=context.watch<HabitProvider>(); final habits=p.habits; final now=DateTime.now();
    final rates=List.generate(7,(i){final d=DateTime(now.year,now.month,now.day-(6-i)); if(habits.isEmpty)return 0; var done=0;
      for(final h in habits){final l=p.log(h.id,dayKey(d));if(l!=null&&l.total>0&&l.done.length>=l.total)done++;}return (done*100/habits.length).round();});
    return ListView(padding:const EdgeInsets.all(18),children:[
      const Text('Your progress',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),const SizedBox(height:8),
      _Panel(child: Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Last 7 days'),const SizedBox(height:20),
        SizedBox(height:160,child:Row(crossAxisAlignment:CrossAxisAlignment.end,children:rates.asMap().entries.map((entry) {
          final r = entry.value;
          final date = DateTime(now.year, now.month, now.day - (6 - entry.key));
          const labels = ['M','T','W','T','F','S','S'];
          return Expanded(child:Padding(padding:const EdgeInsets.symmetric(horizontal:4),child:Column(mainAxisAlignment:MainAxisAlignment.end,children:[
            Text('$r%',style:const TextStyle(fontSize:10)),const SizedBox(height:4),Container(height:110,width:20,alignment:Alignment.bottomCenter,decoration:BoxDecoration(color:purple.withValues(alpha:.12),borderRadius:BorderRadius.circular(8)),
              child: FractionallySizedBox(heightFactor: r == 0 ? 0.02 : r / 100,child:Container(decoration:BoxDecoration(color:purple,borderRadius:BorderRadius.circular(8))))),
            const SizedBox(height:6),Text(labels[date.weekday - 1],style:const TextStyle(fontSize:10))
          ])));
        }).toList()))])),
      const SizedBox(height:14),const Text('Last 14 days · completion dots',style:TextStyle(fontWeight:FontWeight.bold)),
      const SizedBox(height:10),Wrap(spacing:10,runSpacing:10,children:List.generate(14,(i){
        final d=DateTime(now.year,now.month,now.day-(13-i)); final key=dayKey(d);
        final complete=habits.isNotEmpty && habits.every((h){final l=p.log(h.id,key);return l!=null&&l.total>0&&l.done.length>=l.total;});
        return Tooltip(message:key,child:Container(width:24,height:24,decoration:BoxDecoration(shape:BoxShape.circle,color:complete?Colors.green:Theme.of(context).colorScheme.surface,border:Border.all(color:Theme.of(context).dividerColor))));
      })),
    ]);
  }
}
class HabitDetailsScreen extends StatelessWidget {
  final Habit habit;
  const HabitDetailsScreen({super.key, required this.habit});
  @override Widget build(BuildContext context) {
    final provider=context.watch<HabitProvider>(); final now=DateTime.now();
    final current=provider.habits.firstWhere((h)=>h.id==habit.id,orElse:()=>habit);
    return Scaffold(appBar:AppBar(title:Text(current.name),actions:[IconButton(onPressed:()=>_habitEditor(context,current),icon:const Icon(LucideIcons.pencil))]),
      body:ListView(padding:const EdgeInsets.all(18),children:[
        _Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Icon(iconForHabit(current.emoji),size:36,color:purple),Text(current.name,style:const TextStyle(fontSize:22,fontWeight:FontWeight.bold)),
          Text('Current streak: ${currentStreakFor(current, provider.logsFor(current.id),now)} days'),
        ])),
        const Text('Calendar history',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
        const SizedBox(height:10),
        SingleChildScrollView(scrollDirection:Axis.horizontal,child:SizedBox(width:372,child:GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:7,mainAxisSpacing:6,crossAxisSpacing:6,childAspectRatio:1),
          itemCount:42,itemBuilder:(context,i){
            final first=DateTime(now.year,now.month,1); final date=DateTime(first.year,first.month,first.day-(first.weekday-1)+i);
            final key=dayKey(date); final future=DateTime(date.year,date.month,date.day).isAfter(DateTime(now.year,now.month,now.day));
            final log=provider.log(current.id,key); final complete=log!=null&&log.total>0&&log.done.length>=log.total;
            return InkWell(onTap:future?null:()=>showDialog<void>(context:context,builder:(d)=>AlertDialog(title:Text(key),content:Wrap(spacing:6,children:current.slots.map((slot)=>FilterChip(label:Text(slot),selected:provider.log(current.id,key)?.done.contains(slot)??false,onSelected:(_){provider.toggle(current,key,slot);Navigator.pop(d);})).toList()),actions:[TextButton(onPressed:()=>Navigator.pop(d),child:const Text('Close'))])),
              child:Container(decoration:BoxDecoration(color:future?Colors.transparent:complete?Colors.green.withValues(alpha:.22):Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(9),border:Border.all(color:Theme.of(context).dividerColor.withValues(alpha:.25))),
                alignment:Alignment.center,child:Text('${date.day}',style:TextStyle(color:future?muted:null,fontSize:12))));
          }))),
        const SizedBox(height:12),const Text('Past dates can be edited. Future dates are disabled.',style:TextStyle(color:muted)),
      ]));
  }
}

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});
  @override Widget build(BuildContext context) {
    final habits=context.watch<HabitProvider>().habits;
    return ListView(padding:const EdgeInsets.all(18),children:[
      const Text('Reminders & alerts',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
      const Text('Choose times inside each habit. Android rings like an alarm until you dismiss it.'),
      const SizedBox(height:16),FilledButton.icon(onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        final message = await context.read<HabitProvider>().testNotification();
        messenger.showSnackBar(SnackBar(content: Text(message)));
      },icon:const Icon(LucideIcons.bellRing),label:const Text('Test alarm in 10 seconds')),
      const SizedBox(height:12),...habits.map((h)=>Card(child:ListTile(leading:const Icon(LucideIcons.alarmClock),title:Text(h.name),subtitle:Text(h.remindersOn?h.times.join(' · '):'Reminders off')))),
      const SizedBox(height:8),const Text('Keep alarm volume up and allow all permissions. On iPhone, reminders follow silent mode and Focus settings.',style:TextStyle(color:muted)),
    ]);
  }
}
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override Widget build(BuildContext context) {
    final auth=context.watch<AuthProvider>(); final settings=context.watch<SettingsProvider>();
    return ListView(padding:const EdgeInsets.all(18),children:[
      const Text('Profile & settings',style:TextStyle(fontSize:24,fontWeight:FontWeight.bold)),
      _Panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        Text(auth.profile?.name??'',style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),Text(auth.email??'',style:const TextStyle(color:muted)),
        const SizedBox(height:12),DropdownButtonFormField<String>(initialValue:settings.themeMode,decoration:const InputDecoration(labelText:'Appearance'),items:const [
          DropdownMenuItem(value:'system',child:Text('System')),DropdownMenuItem(value:'light',child:Text('Light')),DropdownMenuItem(value:'dark',child:Text('Dark'))],
          onChanged:(v){if(v!=null)settings.setTheme(v);}),
        const SizedBox(height:10),OutlinedButton(onPressed:()=>_rename(context),child:const Text('Change name')),
        OutlinedButton(onPressed:()=>context.read<AuthProvider>().logout(),child:const Text('Log out')),
        TextButton(onPressed:()=>_deleteAccount(context),child:const Text('Delete local account',style:TextStyle(color:Colors.red))),
      ])),
    ]);
  }
  Future<void> _rename(BuildContext context) async {
    final c=TextEditingController(text:context.read<AuthProvider>().profile?.name??'');
    await showDialog<void>(context:context,builder:(d)=>AlertDialog(title:const Text('Change name'),content:TextField(controller:c),actions:[
      TextButton(onPressed:()=>Navigator.pop(d),child:const Text('Cancel')),FilledButton(onPressed:()async{await context.read<AuthProvider>().updateName(c.text.trim());if(d.mounted)Navigator.pop(d);},child:const Text('Save'))]));
    Future<void>.delayed(const Duration(milliseconds: 500), c.dispose);
  }
  Future<void> _deleteAccount(BuildContext context) async {
    final yes=await showDialog<bool>(context:context,builder:(d)=>AlertDialog(title:const Text('Delete account?'),content:const Text('This permanently deletes this local profile, its habits and logs.'),actions:[
      TextButton(onPressed:()=>Navigator.pop(d,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(d,true),child:const Text('Delete'))]));
    if(yes==true&&context.mounted){
      await context.read<AuthProvider>().deleteAccount();
      if(!context.mounted)return;
      context.read<HabitProvider>().refreshFor(null);
    }
  }
}
class _Panel extends StatelessWidget {
  final Widget child; const _Panel({required this.child});
  @override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(16),
    decoration:BoxDecoration(color:Theme.of(context).colorScheme.surface,borderRadius:BorderRadius.circular(20),border:Border.all(color:Theme.of(context).dividerColor.withValues(alpha:.25))),child:child);
}
