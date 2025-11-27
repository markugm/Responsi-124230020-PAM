import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/resto_controller.dart';
import 'resto_detail.dart';

class FavoriteView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final restoCtrl = Provider.of<RestoController>(context);
    final favs = restoCtrl.favorites;

    return Scaffold(
      appBar: AppBar(title: Text("My Favorites")),
      body: favs.isEmpty
          ? Center(child: Text("Belum ada restoran favorit"))
          : ListView.builder(
              itemCount: favs.length,
              itemBuilder: (context, index) {
                final resto = favs[index];
                return ListTile(
                  leading: CachedNetworkImage(
                    imageUrl: resto.image,
                    width: 50,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => CircularProgressIndicator(),
                  ),
                  title: Text(resto.name),
                  subtitle: Text("${resto.rating} | ${resto.address}"),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      // Hapus favorit [cite: 48]
                      restoCtrl.toggleFavorite(resto);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Dihapus dari Favorit"), backgroundColor: Colors.red),
                      );
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => RestoDetailView(resto: resto)),
                    );
                  },
                );
              },
            ),
    );
  }
}