// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Wakanime';

  @override
  String get appSubtitle => 'Pengelola Watchlist Anime Offline';

  @override
  String get navHome => 'Beranda';

  @override
  String get navSeasons => 'Musim';

  @override
  String get navSchedule => 'Jadwal';

  @override
  String get navSettings => 'Pengaturan';

  @override
  String get searchWatchlistHint => 'Cari watchlist...';

  @override
  String get searchSeasonalHint => 'Cari anime musiman...';

  @override
  String get clearSearchTooltip => 'Hapus Pencarian';

  @override
  String get clearSearchAction => 'Hapus Pencarian';

  @override
  String get filterAll => 'Semua';

  @override
  String get noAnimeInWatchlistTitle => 'Belum Ada Anime di Watchlist';

  @override
  String get noAnimeInWatchlistMessage =>
      'Watchlist Anda kosong. Tambahkan anime dari halaman Musim untuk melacaknya di sini.';

  @override
  String get browseSeasonsAction => 'Jelajahi Musim';

  @override
  String get noAnimeFoundTitle => 'Anime Tidak Ditemukan';

  @override
  String noAnimeWithStatusMessage(String status) {
    return 'Tidak ada anime dengan status \"$status\".';
  }

  @override
  String noWatchlistMatchMessage(String query) {
    return 'Tidak ada anime watchlist yang cocok dengan \"$query\".';
  }

  @override
  String get previousSeasonTooltip => 'Musim Sebelumnya';

  @override
  String get nextSeasonTooltip => 'Musim Berikutnya';

  @override
  String get addAnimeLabel => 'Tambah Anime';

  @override
  String get importFromApiLabel => 'Impor dari API';

  @override
  String get importingLabel => 'Mengimpor...';

  @override
  String importingSeasonTitle(String season) {
    return 'Mengimpor $season...';
  }

  @override
  String get seasonalAnimeHeader => 'Anime Musiman';

  @override
  String titlesCount(int count) {
    return '$count Judul';
  }

  @override
  String get noAnimeForSeasonTitle => 'Belum Ada Anime untuk Musim Ini';

  @override
  String noAnimeForSeasonMessage(String season) {
    return 'Belum ada anime yang tercatat untuk $season.';
  }

  @override
  String noSeasonMatchMessage(String query) {
    return 'Tidak ada anime di musim ini yang cocok dengan \"$query\".';
  }

  @override
  String noAnimeFoundForSeasonMessage(String season) {
    return 'Tidak ada anime ditemukan untuk $season.';
  }

  @override
  String importedWithMissingImages(
    int total,
    int inserted,
    int updated,
    int failed,
  ) {
    return 'Mengimpor $total anime ($inserted baru, $updated diperbarui), tetapi $failed gambar tidak tersedia.';
  }

  @override
  String importedSuccess(int total, String season, int inserted, int updated) {
    return 'Berhasil mengimpor $total anime untuk $season ($inserted baru, $updated diperbarui).';
  }

  @override
  String importFetchingPage(int page) {
    return 'Mengambil halaman $page...';
  }

  @override
  String importFetchingPageOf(int page, int total) {
    return 'Mengambil halaman $page dari $total...';
  }

  @override
  String importPreparingImages(int done, int total) {
    return 'Menyiapkan gambar ($done/$total)...';
  }

  @override
  String get importSavingDatabase => 'Menyimpan ke database lokal...';

  @override
  String get importErrorNoInternet =>
      'Tidak ada koneksi internet. Data yang ada tidak diubah.';

  @override
  String get importErrorTimeout =>
      'Koneksi habis waktu saat mengambil data anime. Data yang ada tidak diubah.';

  @override
  String get importErrorNetwork =>
      'Terjadi kesalahan jaringan saat menghubungi Tenrai API. Data yang ada tidak diubah.';

  @override
  String get importErrorSsl =>
      'Koneksi aman ke Tenrai API gagal. Data yang ada tidak diubah.';

  @override
  String get importErrorRateLimit =>
      'Batas permintaan Tenrai API tercapai. Silakan coba lagi sebentar. Data yang ada tidak diubah.';

  @override
  String get importErrorUnexpectedResponse =>
      'Menerima respons tidak terduga dari Tenrai API. Data yang ada tidak diubah.';

  @override
  String get importErrorMalformedData =>
      'Format data musim dari Tenrai API tidak valid. Data yang ada tidak diubah.';

  @override
  String get importErrorDatabase =>
      'Gagal menyimpan anime impor ke database lokal. Data yang ada tidak diubah.';

  @override
  String importErrorHttp(int statusCode) {
    return 'Impor gagal (HTTP $statusCode). Data yang ada tidak diubah.';
  }

  @override
  String get importErrorGeneric => 'Impor gagal. Data yang ada tidak diubah.';

  @override
  String get noScheduledAnimeTitle => 'Belum Ada Jadwal Anime';

  @override
  String get noScheduledAnimeMessage =>
      'Belum ada anime watchlist musim ini yang memiliki hari rilis.';

  @override
  String get noWatchlistThisSeasonTitle =>
      'Belum Ada Anime Watchlist Musim Ini';

  @override
  String get noWatchlistThisSeasonMessage =>
      'Tambahkan anime musim ini ke watchlist Anda dari halaman Musim untuk melihat jadwal rilis mingguannya.';

  @override
  String get appearanceSection => 'Tampilan';

  @override
  String get systemDefault => 'Bawaan Sistem';

  @override
  String get followSystemThemeSubtitle => 'Ikuti mode gelap/terang sistem';

  @override
  String get lightTheme => 'Tema Terang';

  @override
  String get darkTheme => 'Tema Gelap';

  @override
  String get languageSection => 'Bahasa';

  @override
  String get followDeviceLanguageSubtitle => 'Ikuti bahasa perangkat Android';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get timezoneSection => 'Zona Waktu';

  @override
  String timezoneFollowDeviceSubtitle(String timezone) {
    return 'Gunakan zona waktu perangkat Android ($timezone)';
  }

  @override
  String get timezoneManual => 'Zona Waktu Manual';

  @override
  String get selectTimezoneTitle => 'Pilih Zona Waktu';

  @override
  String get searchTimezoneHint =>
      'Cari zona waktu IANA (mis. Asia/Jakarta)...';

  @override
  String get noTimezoneFound => 'Zona waktu yang cocok tidak ditemukan.';

  @override
  String get databaseStatsSection => 'Statistik Database';

  @override
  String get totalAnimeStored => 'Total Anime Tersimpan';

  @override
  String get watchlistEntries => 'Entri Watchlist';

  @override
  String get dataManagementSection => 'Pengelolaan Data';

  @override
  String get clearAllData => 'Hapus Semua Data';

  @override
  String get clearAllDataSubtitle => 'Hapus seluruh catatan anime dan gambar';

  @override
  String get clearAllDataConfirmTitle => 'Hapus Semua Data';

  @override
  String get clearAllDataConfirmMessage =>
      'Apakah Anda yakin ingin menghapus semua data anime dan watchlist? Tindakan ini juga akan menghapus semua gambar poster secara permanen dan tidak dapat dibatalkan.';

  @override
  String get cancelAction => 'Batal';

  @override
  String get clearAllAction => 'Hapus Semua';

  @override
  String get allDataCleared => 'Semua data telah dihapus';

  @override
  String get aboutSection => 'Tentang';

  @override
  String get animeDetailsTitle => 'Detail Anime';

  @override
  String get editAnimeTooltip => 'Edit Anime';

  @override
  String get animeNotFound => 'Anime tidak ditemukan';

  @override
  String get addToWatchlist => 'Tambah ke Watchlist';

  @override
  String get changeWatchlistStatus => 'Ubah Status Watchlist';

  @override
  String get currentLabel => 'Saat Ini';

  @override
  String get removeFromWatchlist => 'Hapus dari Watchlist';

  @override
  String watchlistStatusUpdated(String status) {
    return 'Status watchlist diubah menjadi $status';
  }

  @override
  String get removedFromWatchlist => 'Dihapus dari Watchlist';

  @override
  String get tvSeriesLabel => 'TV Series';

  @override
  String get platformsTitle => 'Platform';

  @override
  String get noPlatformsAdded => 'Belum ada platform';

  @override
  String openPlatformTooltip(String platform) {
    return 'Buka $platform';
  }

  @override
  String get couldNotOpenUrl => 'Tidak dapat membuka URL tontonan';

  @override
  String get broadcastTitle => 'Jadwal Tayang';

  @override
  String get notSpecified => 'Tidak ditentukan';

  @override
  String get addAnimeTitle => 'Tambah Anime';

  @override
  String get editAnimeTitle => 'Edit Anime';

  @override
  String get basicInformationSection => 'Informasi Dasar';

  @override
  String get broadcastSection => 'Jadwal Tayang';

  @override
  String get streamingPlatformsSection => 'Platform Streaming';

  @override
  String get watchlistSection => 'Watchlist';

  @override
  String get coverSection => 'Sampul';

  @override
  String get noPoster => 'Tanpa Poster';

  @override
  String get selectImage => 'Pilih Gambar';

  @override
  String get changeImage => 'Ganti Gambar';

  @override
  String get removeImageTooltip => 'Hapus Gambar';

  @override
  String get removeImageAction => 'Hapus Gambar';

  @override
  String get titleRequiredLabel => 'Judul *';

  @override
  String get titleHint => 'Masukkan judul anime';

  @override
  String get titleRequiredError => 'Judul wajib diisi';

  @override
  String get seasonRequiredLabel => 'Musim *';

  @override
  String get yearRequiredLabel => 'Tahun *';

  @override
  String get yearRequiredError => 'Tahun wajib diisi';

  @override
  String get invalidYearError => 'Tahun tidak valid';

  @override
  String get releaseDayLabel => 'Hari Rilis';

  @override
  String get releaseTimeLabel => 'Jam Rilis';

  @override
  String get releaseTimeHint => 'Pilih jam (mis. 23:30)';

  @override
  String get releaseTimezoneLabel => 'Zona Waktu Siaran';

  @override
  String get releaseTimezoneHint => 'Pilih zona waktu sumber siaran';

  @override
  String get sourceBroadcastLabel => 'Jadwal siaran sumber';

  @override
  String yourTimezonePreviewLabel(String timezone, String schedule) {
    return 'Zona waktu Anda ($timezone): $schedule';
  }

  @override
  String get statusLabel => 'Status';

  @override
  String get notInWatchlist => 'Tidak di Watchlist';

  @override
  String get saveAnimeAction => 'Simpan Anime';

  @override
  String get saveChangesAction => 'Simpan Perubahan';

  @override
  String get deleteAnimeAction => 'Hapus Anime';

  @override
  String get deleteAnimeConfirmTitle => 'Hapus Anime';

  @override
  String deleteAnimeConfirmMessage(String title) {
    return 'Apakah Anda yakin ingin menghapus \"$title\"? Tindakan ini juga akan menghapusnya dari watchlist dan menghapus gambarnya.';
  }

  @override
  String get deleteAction => 'Hapus';

  @override
  String get animeAddedSuccess => 'Anime berhasil ditambahkan!';

  @override
  String get animeUpdatedSuccess => 'Anime berhasil diperbarui!';

  @override
  String get animeDeletedSuccess => 'Anime dihapus';

  @override
  String failedToSaveAnime(String error) {
    return 'Gagal menyimpan anime: $error';
  }

  @override
  String failedToUpdateAnime(String error) {
    return 'Gagal memperbarui anime: $error';
  }

  @override
  String get noStreamingPlatformsAdded => 'Belum ada platform streaming.';

  @override
  String platformItemLabel(int index) {
    return 'Platform $index';
  }

  @override
  String get removePlatformTooltip => 'Hapus Platform';

  @override
  String get platformNameLabel => 'Nama Platform';

  @override
  String get platformNameHint => 'mis. Crunchyroll, Netflix Indonesia';

  @override
  String get platformNameRequiredError =>
      'Nama platform wajib diisi jika URL terisi';

  @override
  String get duplicatePlatformError => 'Nama platform duplikat';

  @override
  String get directWatchUrlLabel => 'URL Tontonan Langsung';

  @override
  String get directWatchUrlHint => 'https://...';

  @override
  String get addPlatformAction => 'Tambah Platform';

  @override
  String get weekdayMonday => 'Senin';

  @override
  String get weekdayTuesday => 'Selasa';

  @override
  String get weekdayWednesday => 'Rabu';

  @override
  String get weekdayThursday => 'Kamis';

  @override
  String get weekdayFriday => 'Jumat';

  @override
  String get weekdaySaturday => 'Sabtu';

  @override
  String get weekdaySunday => 'Minggu';
}
