import 'package:flutter/material.dart';

class profilePage extends StatefulWidget {
  const profilePage({super.key});

  @override
  State<profilePage> createState() => _profilePageState();
}

class _profilePageState extends State<profilePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9B87C4),
      appBar: AppBar(
        title: Text("Profile Info"),
        actions: [
          IconButton(onPressed: (){
            Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const Placeholder()));
          },
              icon: Icon(Icons.settings))
        ],
      ),
      body: Column(
        children: [
          Expanded(
              child: Row(
                children: [
                  Icon(Icons.account_circle),
                  Column(
                    children: [
                      Text("Profile Name"),
                      Text("Email/Number/Rank")
                    ],
                  )
                  
                ],
              ),
          ),
          Divider(),
          Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text("Quiz Streak"),
              )),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.count(
                crossAxisCount: 7,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  for (int i = 0; i < 7; i++) _coloredBox(true)
                ],
              ),
            ),
          ),
          Divider(),
          Text("World Ranking:"),
          Text("1st"),
          Divider(),
          Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text("Leaderboard"),
              )
          ),
          Expanded(
            child: ListView.separated(
              itemCount: 11,
              itemBuilder: (context, index) => ListTile(
                title: Text("Person"),
              ),
              separatorBuilder: (context, index) => const Divider(
                height: 1,        // tight line, no extra padding
                indent: 16,
                endIndent: 16,
              ),

            ),
          )
        ],
      ),
    );
  }

  Widget _coloredBox(bool _done){
    return ColoredBox(
      color: _done? Colors.green : Colors.white60,
      child: SizedBox(
        width: 50,
        height: 50,
      ),
    );
  }
}
