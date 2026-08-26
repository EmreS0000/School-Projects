// import 'package:flutter/material.dart';
// // 1.ders
// void main() {
//   runApp(const MainApp());
// }

// class MainApp extends StatelessWidget {
//   const MainApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//      home: Scaffold( //uygulamanın başlangıç noktası siyah ekran olmaması için kullanılır
//       appBar: AppBar( //appbar uygulamanın üst kısmında bulunan çubuktur
//         title: const Text('Flutter Uygulamam'),
//         backgroundColor: Colors.blue, //appbar arka plan rengini belirler
//         foregroundColor: Colors.white, //appbar yazı rengini belirler
//         centerTitle: true, // başlık ortaya gelsin mi gelemsin mi karar verdiğiöiz boolean değeridir
//         leading: const Text("Menü"), // yan tarafa menu butonu ekleme gibi işler için
//         actions: [], // buna henüz geçmedik widget listesi alıyor
//       ),
//       body: const Center( //body uygulamanın gövdesini oluşturur
//         child: Text("Merhaba Flutter!"), // Center widget'ı içindeki widget'ı ortalar
//      ),
//      floatingActionButton: FloatingActionButton(
      
//       onPressed: () {},
//       child: const Icon(Icons.add), // FloatingActionButton içindeki ikon yada text içine istediğini yaz
//       ),
//      // Scaffold widget'ı uygulamanın temel yapısını oluşturur
//       ),      
//     );
//   }
 
// }
// 2.ders stateful widget'lar
// import 'package:flutter/material.dart';
// void main() {
//   runApp(const MainApp());
// }

// class MainApp extends StatefulWidget {
//   const MainApp({super.key});
//   @override
//   State<StatefulWidget> createState() {
//     // TODO: implement createState
//     throw UnimplementedError();
//   }
// }
// class _MainAppState extends State<MainApp> {
//   int sayac = 0; // stateful widget'larda değişken tanımlarken bu şekilde tanımlıyoruz
// // const kullandığımız yerlerde dinamik görüntüleme yapamıyoruz yo string kullanrak sadece sabit yerlerde kullanabiliriz
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//        body: Center(child:  Column( //column text yanına button koymaya yarar
//         children: [
//           Text(sayac.toString()),
//           ElevatedButton(onPressed: (){
//         //    print("tıklandı"); // örnek methodun geldiği yer
//      //   sayac++; // butona tıklandığında sayacı 1 artır
//      //   print(sayac); // sayacı konsola yazdır
//           setState(() { // stateful widget'larda ekranda değişkeni değiştirmek için setState kullanılır
//             sayac++;
//           });
//           },
//           child: const Text("tıkla"),)
//         ],
//        )),
//       ),
//     );
//   }
// }
// 3.ders font ve renkler
// import 'package:flutter/material.dart';
// void main() {
//   runApp(const MainApp());
// }

// class MainApp extends StatefulWidget {
//   const MainApp({super.key});
//   @override
//   State<StatefulWidget> createState() {
//     return _MainAppState();
//   }
// }
// class _MainAppState extends State<MainApp> {
//   int sayac = 0; // stateful widget'larda değişken tanımlarken bu şekilde tanımlıyoruz
// // const kullandığımız yerlerde dinamik görüntüleme yapamıyoruz yo string kullanrak sadece sabit yerlerde kullanabiliriz
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       home: Scaffold(
//        body: Center(child:  Column(
//         mainAxisAlignment: MainAxisAlignment.center, //column text yanına button koymaya yarar
//         children: [
//           Text(sayac.toString()),
//           Text("Merhaba Flutter", style: TextStyle(
//             fontSize: 30, // yazı büyüklüğü
//             color: Colors.blue, // yazı rengi
//             fontWeight: FontWeight.bold, // yazı kalınlığı
//             fontStyle: FontStyle.italic, // yazı stili
//             decoration: TextDecoration.underline, // yazı altı çizgi
//             decorationColor: Colors.deepPurple, // alt çizgi rengi
//             decorationStyle: TextDecorationStyle.solid, // alt çizgi stili
//             letterSpacing: 5, //harfler arası boşluk
//             wordSpacing: 10, //kelimeler arası boşluk
//             shadows: [ //gölge efekti
//               Shadow(
//                 color: Colors.black,
//                 offset: Offset(0,0),
//                 blurRadius: 60,
//               )
//             ]
//           ),),
          
//         ],
//        )),
//       ),
//     );
//   }
// }
// 4.ders 
// import 'package:flutter/material.dart';
// void main() {
//   runApp(const MainApp());
// }

// class MainApp extends StatefulWidget {
//   const MainApp({super.key});
//   @override
//   State<StatefulWidget> createState() {
//     return _MainAppState();
//   }
// }
// class _MainAppState extends State<MainApp> {
//   int sayac = 0; // stateful widget'larda değişken tanımlarken bu şekilde tanımlıyoruz
// // const kullandığımız yerlerde dinamik görüntüleme yapamıyoruz yo string kullanrak sadece sabit yerlerde kullanabiliriz
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(    //tüm uygulamaya yaymak için MaterialApp kullanılır
//     theme: ThemeData( //uygulama genelinde tema ayarları yapmaya yarar,
    
//     ),
//       home: Scaffold(
//        body: Center(child:  Column(
//         mainAxisAlignment: MainAxisAlignment.center, //column text yanına button koymaya yarar
//         children: [
//           Text(sayac.toString()),
//           Text("Merhaba Flutter", style: TextStyle(
//             fontSize: 30, // yazı büyüklüğü
//           //  fontFamily: , // yazı tipi dışarıdan indirilip pubsec yal içine ekleyerek yapılıyor
//             color: Colors.blue, // yazı rengi
//             fontWeight: FontWeight.bold, // yazı kalınlığı
//             fontStyle: FontStyle.italic, // yazı stili
//             decoration: TextDecoration.underline, // yazı altı çizgi
//             decorationColor: Colors.deepPurple, // alt çizgi rengi
//             decorationStyle: TextDecorationStyle.solid, // alt çizgi stili
//             letterSpacing: 5, //harfler arası boşluk
//             wordSpacing: 10, //kelimeler arası boşluk
//             shadows: [ //gölge efekti
//               Shadow(
//                 color: Colors.black,
//                 offset: Offset(0,0),
//                 blurRadius: 60,
//               )
//             ]
//           ),),
          
//         ],
//        )),
//       ),
//     );
//   }
// }
// 5. ders resimler
import 'package:flutter/material.dart';
void main() {
  runApp(const MainApp());
}

class MainApp extends StatefulWidget {
  const MainApp({super.key});
  @override
  State<StatefulWidget> createState() {
    return _MainAppState();
  }
}
class _MainAppState extends State<MainApp> {
  int sayac = 0; // stateful widget'larda değişken tanımlarken bu şekilde tanımlıyoruz
// const kullandığımız yerlerde dinamik görüntüleme yapamıyoruz yo string kullanrak sadece sabit yerlerde kullanabiliriz
  @override
  Widget build(BuildContext context) {
    return MaterialApp(    //tüm uygulamaya yaymak için MaterialApp kullanılır
    theme: ThemeData( //uygulama genelinde tema ayarları yapmaya yarar,
    
    ),
      home: Scaffold(
       body: Center(child: Image(image:   AssetImage("lib/assets/images/resim.png") //resim ekleme
       ),
      ),
    ),
    );
  }
}