import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // Remis tout en haut avec les autres
import 'firebase_options.dart'; // Le fichier magique généré automatiquement

void main() async {
  // Assure la liaison des widgets Flutter avant l'initialisation de Firebase
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialisation de Firebase avec les clés générées automatiquement
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mon Projet Santé',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suivi Médical - Firebase'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // On écoute en temps réel la collection 'utilisateurs' de Firestore
        stream: FirebaseFirestore.instance.collection('utilisateurs').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Une erreur est survenue 🤔'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // Si aucune donnée n'est trouvée
          if (snapshot.data == null || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('Aucun utilisateur trouvé dans la base.'));
          }

          // Récupération de la liste des documents (utilisateurs)
          final documents = snapshot.data!.docs;

          return ListView.builder(
            itemCount: documents.length,
            itemBuilder: (context, index) {
              // Extraction des champs de notre document Firebase
              final user = documents[index].data() as Map<String, dynamic>;
              
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text('${user['prenomUtilisateur'] ?? ''} ${user['nomUtilisateur'] ?? ''}'),
                  subtitle: Text(user['email'] ?? 'Pas d\'email'),
                  trailing: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      user['typeUtilisateur']?['libelle'] ?? 'Inconnu',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}