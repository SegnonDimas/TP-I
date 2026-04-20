import 'package:flutter/material.dart';
import 'personality_detail_page.dart';

class PersonalityListPage extends StatelessWidget {
  const PersonalityListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final types = [
      'ISTJ', 'ISFJ', 'INFJ', 'INTJ',
      'ISTP', 'ISFP', 'INFP', 'INTP',
      'ESTP', 'ESFP', 'ENFP', 'ENTP',
      'ESTJ', 'ESFJ', 'ENFJ', 'ENTJ',
    ];

    var screen = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: const Text('Les 16 Personnalités')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: screen<400 ? 2 : screen<600 ? 3 : screen<1000? 4 : 6,
          childAspectRatio: 0.8,
          crossAxisSpacing: 15,
          mainAxisSpacing: 0,
        ),
        itemCount: types.length,
        itemBuilder: (context, index) {
          final type = types[index];
          return InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => PersonalityDetailPage(mbtiType: type)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  flex : 5,
                  child: Hero(
                    tag: type,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(Radius.circular(16)),
                      child: Image.asset(
                        'assets/images/${type.toLowerCase()}.png',
                        //height: screen * 0.25,
                        errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, size: 60, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                //const SizedBox(height: 12),
                /*Flexible(
                  flex: 2,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      type,
                      style:  TextStyle(fontSize: screen<400?18: screen*0.03, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),*/
              ],
            ),
          );
        },
      ),
    );
  }
}
