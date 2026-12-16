import 'dart:io';

import 'package:flutter/material.dart';

import '../../models/resep.dart';

class KartuResep extends StatelessWidget {
  const KartuResep({
    super.key,
    required this.resep,
    required this.onTap,
    required this.onFavorit,
    this.favorit = false,
  });

  final Resep resep;
  final VoidCallback onTap;
  final VoidCallback onFavorit;
  final bool favorit; // true = ikon bookmark terisi

  Widget _placeholder() {
    return Container(
      width: 100,
      height: 100,
      color: Colors.grey.shade300,
      child: const Icon(Icons.restaurant, size: 36),
    );
  }

  Widget _gambar() {
    final path = resep.gambar;
    if (path == null || path.isEmpty) return _placeholder();
    return Image.file(
      File(path),
      width: 100,
      height: 100,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => _placeholder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            _gambar(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resep.judul.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      resep.deskripsi,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: onFavorit,
              icon: Icon(
                favorit ? Icons.bookmark : Icons.bookmark_border,
                color: favorit ? Colors.orange : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}