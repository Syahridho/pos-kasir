/// Kumpulan teks antarmuka Bahasa Indonesia agar tidak ada string hardcode di widget.
class AppStrings {
  const AppStrings._();

  static const String appName = 'POS Kasir';

  // Status koneksi
  static const String statusOnline = 'Online';
  static const String statusOffline = 'Offline';

  // Tema
  static const String themeLight = 'Terang';
  static const String themeDark = 'Gelap';
  static const String themeSystem = 'Ikuti sistem';
  static const String themeToggleTooltip = 'Ubah tema tampilan';

  // Role
  static const String roleOwner = 'Owner';
  static const String roleCashier = 'Kasir';

  // Navigasi
  static const String navKasir = 'Kasir';
  static const String navProduk = 'Produk';
  static const String navKaryawan = 'Karyawan';
  static const String navPantau = 'Pantau Penjualan';
  static const String navStok = 'Stok';
  static const String navDiskon = 'Diskon';
  static const String navLaporan = 'Laporan';
  static const String navRiwayat = 'Riwayat';
  static const String navJadwalKerja = 'Jadwal Kerja';
  static const String navLainnya = 'Menu Lainnya';

  // Aksi umum
  static const String cancel = 'Batal';
  static const String save = 'Simpan';
  static const String close = 'Tutup';
  static const String retry = 'Coba lagi';
  static const String back = 'Kembali';
  static const String delete = 'Hapus';
  static const String search = 'Cari';
  static const String logout = 'Keluar';

  // Error domain
  static const String errNetwork =
      'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
  static const String errTimeout =
      'Koneksi ke server terlalu lama. Silakan coba lagi.';
  static const String errUnauthenticated =
      'Sesi Anda telah berakhir. Silakan masuk kembali.';
  static const String errPermission =
      'Anda tidak memiliki izin untuk melakukan tindakan ini.';
  static const String errServer =
      'Terjadi gangguan pada server. Silakan coba beberapa saat lagi.';
  static const String errUnknown =
      'Terjadi kesalahan yang tidak terduga. Silakan coba lagi.';
}
