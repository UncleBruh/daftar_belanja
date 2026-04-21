import 'package:flutter/material.dart'; // Mengimpor komponen visual Flutter.
import 'package:daftar_belanja/services/shopping_services.dart'; // Mengimpor file service agar UI kita bisa memakai fungsi get/add/remove tadi.
class ShoppingListScreen extends StatefulWidget { // Harus Stateful karena isi layar ini akan berubah-ubah (listnya bisa bertambah panjang atau pendek).
  const ShoppingListScreen({super.key});
  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState(); // Menginisiasi state (kondisi) UI saat ini.
}
class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final TextEditingController _controller = TextEditingController(); // Alat untuk "menguping" dan mengambil teks yang sedang diketik pengguna di kolom TextField.
  final ShoppingService _shoppingService = ShoppingService(); // Menciptakan satu copy/instance dari class ShoppingService untuk memanggil rumus database.
  @override
  Widget build(BuildContext context) { // Fungsi untuk menggambar elemen layar.
    return Scaffold( // Menyediakan kanvas dasar layar seperti tempat untuk judul (appBar) dan isi utama (body).
      appBar: AppBar( // Membuat pita bagian atas aplikasi.
        title: const Text('Daftar Belanja'), // Memberi teks "Daftar Belanja" di pita atas.
      ),
      body: Column( // Menyusun komponen dari atas ke bawah.
        children: [ 
          Padding( // Memberikan spasi jarak (margin) agar tidak menempel di tepi layar.
            padding: const EdgeInsets.all(10.0), // Jarak spasi sebesar 10 pixel di kiri, kanan, atas, dan bawah.
            child: Row( // Menyusun kolom ketik (TextField) dan tombol "Tambah" bersebelahan secara horizontal.
              children: [
                Expanded( // Membuat kotak input menjadi elastis dan memenuhi semua sisa ruang kosong di sebelah kiri tombol.
                  child: TextField( // Widget kolom untuk mengetik teks.
                    controller: _controller, // Menyambungkan TextField ini dengan controller yang kita buat di atas tadi agar tulisannya bisa ditangkap sistem.
                    decoration: const InputDecoration( // Modifikasi tampilan kolom teks.
                        hintText: 'Masukkan nama barang'), // Memunculkan teks abu-abu pudar saat kolom masih kosong.
                  ), 
                ), 
                IconButton( // Membuat tombol tanpa kotak, hanya berupa icon.
                  icon: const Icon(Icons.add), // Memilih gambar icon "Tanda Tambah" (+).
                  onPressed: () { // Aksi apa yang harus terjadi saat tombol ini dipencet?
                    _shoppingService.addShoppingItem(_controller.text); // Memanggil fungsi tambah data ke database dengan mengirim teks yang ada di dalam controller.
                    _controller.clear(); // Setelah ditambahkan ke database, teks di kolom otomatis dihapus agar pengguna tidak perlu hapus manual.
                  },
                ), 
              ],
            ), 
          ), 
          Expanded( // Membuat area list di bawah ini bisa memenuhi sisa layar yang tersedia sampai ke paling bawah.
            child: StreamBuilder<Map<String, String>>( // Sangat penting: Mendengarkan perubahan data secara langsung dari Stream. Jika ada perubahan di database, bagian ini otomatis merender ulang layarnya.
              stream: _shoppingService.getShoppingList(), // Menyambungkan pipa data (stream) ke fungsi ambil data milik database.
              builder: (context, snapshot) { // Menentukan apa yang harus digambar berdasarkan status data dari stream.
                if (snapshot.hasData) { // Kondisi ke-1: Apakah data dari internet sukses didapat?
                  Map<String, String> items = snapshot.data!; // Memindahkan isi data tersebut ke sebuah variabel sementara bernama 'items'. Tanda seru (!) itu jaminan bahwa datanya tidak null.
                  return ListView.builder( // Membangun daftar urut vertikal yang efisien dalam memori (karena sistem hanya merender list yang kelihatan di layar hp saja).
                    itemCount: snapshot.data!.length, // Menghitung total barang yang ada untuk menentukan jumlah baris list yang harus dibuat.
                    itemBuilder: (context, index) { // Logika menggambar per 1 baris.
                      final key = items.keys.elementAt(index); // Mengambil ID rahasia bawaan Firebase untuk barang pada urutan (index) tertentu.
                      final item = items[key]; // Mengambil nama barang sesungguhnya untuk ditampilkan ke layar.
                      return ListTile( // Komponen Flutter siap pakai untuk membuat format daftar standar (Ada teks besar, dan icon di ujung kanannya).
                        title: Text(item!), // Teks utamanya adalah nama barang.
                        trailing: IconButton( // Tombol di ujung kanan baris.
                          icon: const Icon(Icons.delete), // Menggunakan ikon tong sampah.
                          onPressed: () { // Aksi saat tong sampah ditekan.
                            _shoppingService.removeShoppingItem(key); // Memanggil fungsi hapus barang dan mengirim kunci/ID unik barang tersebut ke Firebase agar tidak salah hapus.
                          },
                        ), 
                      ); 
                    },
                  ); 
                } else if (snapshot.hasError) { // Kondisi ke-2: Bagaimana jika koneksinya error?
                  return Center(child: Text("Error: ${snapshot.error}")); // Memunculkan teks error di tengah layar agar ketahuan apa masalahnya.
                } else { // Kondisi ke-3: Bagaimana jika data masih dalam perjalanan dari internet (loading)?
                  return const Center(child: CircularProgressIndicator()); // Munculkan roda berputar (animasi loading) di tengah layar.
                }
              },
            ), 
          ), 
        ],
      ),
    );
  }
}