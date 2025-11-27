import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/resto_controller.dart';
import 'resto_detail.dart';
import 'favorite.dart';

class RestoListView extends StatefulWidget {
  final String endpoint;
  const RestoListView({super.key, required this.endpoint});

  @override
  _RestoListViewState createState() => _RestoListViewState();
}

class _RestoListViewState extends State<RestoListView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RestoController>(
        context,
        listen: false,
      ).fetchResto(widget.endpoint);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthController>(context);

    return Consumer<RestoController>(
      builder: (context, restoCtrl, child) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello, ${auth.currentUsername}",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                ),
                Text(
                  "Resto List",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(Icons.favorite),
                tooltip: "Halaman Favorit",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => FavoriteView()),
                  );
                },
              ),
              IconButton(
                icon: Icon(Icons.logout),
                onPressed: () {
                  auth.logout();
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil('/', (route) => false);
                },
              ),
            ],
          ),
          body: Column(
            children: [
              // --- REVISI BAGIAN FILTER GENRE ---
              if (restoCtrl.categories.isNotEmpty)
                Container(
                  height: 60,
                  width: double.infinity, // Pastikan lebar penuh
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    // Tambahkan physics agar pasti bisa discroll
                    physics: BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    itemCount: restoCtrl.categories.length,
                    itemBuilder: (context, index) {
                      final category = restoCtrl.categories[index];
                      final isSelected = restoCtrl.selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: isSelected,
                          selectedColor: Colors.deepPurple,
                          backgroundColor: Colors.grey.shade200,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                          onSelected: (bool selected) {
                            if (selected) restoCtrl.filterByCategory(category);
                          },
                        ),
                      );
                    },
                  ),
                ),

              // Bagian List Film
              Expanded(
                child: Builder(
                  builder: (context) {
                    if (restoCtrl.isLoading) {
                      return Center(child: CircularProgressIndicator());
                    }

                    if (restoCtrl.resto.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.food_bank_rounded,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text("Tidak ada resto ditemukan."),
                            TextButton(
                              onPressed: () =>
                                  restoCtrl.fetchResto(widget.endpoint),
                              child: Text("Refresh"),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        await restoCtrl.fetchResto(widget.endpoint);
                      },
                      child: GridView.builder(
                        padding: EdgeInsets.all(12),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.65,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: restoCtrl.resto.length,
                        itemBuilder: (context, index) {
                          final resto = restoCtrl.resto[index];
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => RestoDetailView(resto: resto),
                                ),
                              );
                            },
                            child: Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // --- REVISI GAMBAR ---
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(12),
                                      ),
                                      child: CachedNetworkImage(
                                        imageUrl: resto.image,
                                        fit: BoxFit.cover,
                                        width: double.infinity,
                                        // Loading Placeholder
                                        placeholder: (context, url) =>
                                            Container(
                                              color: Colors.grey[200],
                                              child: Center(
                                                child: Icon(
                                                  Icons.image,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ),
                                        // Error Placeholder (Kalau link rusak)
                                        errorWidget: (context, url, error) =>
                                            Container(
                                              color: Colors.grey[300],
                                              width: double.infinity,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Icon(
                                                    Icons.movie,
                                                    size: 40,
                                                    color: Colors.grey[600],
                                                  ),
                                                  SizedBox(height: 4),
                                                  Text(
                                                    "No Image",
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: Colors.grey[700],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          resto.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.star,
                                              color: Colors.amber,
                                              size: 14,
                                            ),
                                            SizedBox(width: 4),
                                            Text(
                                              "${resto.rating}",
                                              style: TextStyle(fontSize: 12),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 4),
                                        Text(
                                          resto
                                              .category, // Menampilkan genre aslinya
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Colors.blueAccent,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
