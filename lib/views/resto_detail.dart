import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/resto_controller.dart';
import '../models/resto_model.dart';

class RestoDetailView extends StatelessWidget {
  final Resto resto;

  const RestoDetailView({Key? key, required this.resto}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Gunakan Consumer agar hanya widget ini yg rebuild saat state berubah
    return Consumer<RestoController>(
      builder: (context, restoCtrl, child) {
        bool isFav = restoCtrl.isFavorite(resto);

        return Scaffold(
          appBar: AppBar(title: Text(resto.name)),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CachedNetworkImage(
                  imageUrl: resto.image,
                  width: double.infinity,
                  height: 300,
                  fit: BoxFit.cover,
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("Rating: ${resto.rating} ⭐", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text(resto.address, style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                      SizedBox(height: 8),
                      Chip(label: Text(resto.category)), // [cite: 43]
                      SizedBox(height: 16),
                      Text("Description:", style: TextStyle(fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Text(resto.description), // [cite: 44]
                    ],
                  ),
                )
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            backgroundColor: isFav ? Colors.red : Colors.grey,
            child: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: Colors.white),
            onPressed: () {
              restoCtrl.toggleFavorite(resto); // Toggle Logic 
              
              // Tampilkan Snackbar
              final snackBar = SnackBar(
                content: Text(isFav ? "Dihapus dari Favorit" : "Ditambahkan ke Favorit"),
                backgroundColor: isFav ? Colors.red : Colors.green, // Logic warna 
                duration: Duration(seconds: 1),
              );
              ScaffoldMessenger.of(context).showSnackBar(snackBar);
            },
          ),
        );
      },
    );
  }
}