import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Función que realiza la petición HTTP
Future<Pokemon> fetchPokemon() async {
  final response =
      await http.get(Uri.parse('https://pokeapi.co/api/v2/pokemon/pikachu'));

  if (response.statusCode == 200) {
    // Si la petición fue exitosa, convertimos el JSON en objeto Pokemon
    return Pokemon.fromJson(jsonDecode(response.body));
  } else {
    throw Exception('No se pudo obtener la información del Pokémon');
  }
}

// Clase modelo para los datos del Pokémon
class Pokemon {
  final String name;
  final String imageUrl;
  final int weight;
  final int height;

  const Pokemon({
    required this.name,
    required this.imageUrl,
    required this.weight,
    required this.height,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    return Pokemon(
      name: json['name'],
      imageUrl: json['sprites']['front_default'],
      weight: json['weight'],
      height: json['height'],
    );
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<Pokemon> futurePokemon;

  @override
  void initState() {
    super.initState();
    futurePokemon = fetchPokemon();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Peticiones HTTP - PokeAPI',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Peticiones HTTP - PokeAPI'),
          backgroundColor: Colors.redAccent,
        ),
        body: Center(
          child: FutureBuilder<Pokemon>(
            future: futurePokemon,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                final pokemon = snapshot.data!;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.network(pokemon.imageUrl, width: 150),
                    const SizedBox(height: 20),
                    Text(
                      pokemon.name.toUpperCase(),
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text('Altura: ${pokemon.height}'),
                    Text('Peso: ${pokemon.weight}'),
                  ],
                );
              } else if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }
              return const CircularProgressIndicator();
            },
          ),
        ),
      ),
    );
  }
}
