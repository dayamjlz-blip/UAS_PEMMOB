import '../models/recipe_model.dart';

const List<String> kosCategories = [
  'Semua',
  'Lauk Hemat',
  'Sayur',
  'Berkuah',
  'Mi & Nasi',
];

const List<RecipeModel> kosIndonesianRecipes = [
  RecipeModel(
    id: 'kos_001',
    name: 'Nasi Goreng Kampung Anak Kos',
    category: 'Mi & Nasi',
    area: 'Indonesia',
    thumbnail: 'assets/images/nasi_goreng.jpg',
    estimatedPrice: 8000,
    ingredients: [
      '1 piring nasi sisa semalam',
      '1 butir telur',
      '2 siung bawang merah (iris)',
      '1 siung bawang putih (iris)',
      '2 buah cabai rawit (opsional)',
      '1 sdm kecap manis',
      'Garam, penyedap, dan minyak secukupnya',
    ],
    instructions:
        '1. Panaskan sedikit minyak, orak-arik telur lalu sisihkan di pinggir wajan.\n'
        '2. Tumis bawang merah, bawang putih, dan cabai sampai harum.\n'
        '3. Masukkan nasi, aduk rata bersama telur.\n'
        '4. Tambahkan kecap manis, garam, dan penyedap. Masak sampai nasi agak kering lalu sajikan.',
  ),
  RecipeModel(
    id: 'kos_002',
    name: 'Telur Dadar Krispi Warteg',
    category: 'Lauk Hemat',
    area: 'Indonesia',
    thumbnail: 'assets/images/telur_dadar.jpg',
    estimatedPrice: 7000,
    ingredients: [
      '2 butir telur',
      '2 sdm tepung terigu / tepung bumbu',
      '3 sdm air',
      '1 batang daun bawang (iris)',
      'Garam, lada, dan minyak goreng secukupnya',
    ],
    instructions:
        '1. Kocok lepas telur bersama daun bawang, garam, dan lada.\n'
        '2. Larutkan tepung dengan air, tuang ke kocokan telur lalu aduk rata.\n'
        '3. Panaskan minyak agak banyak di wajan.\n'
        '4. Tuang adonan agak tinggi agar pinggirannya bersarang dan krispi.\n'
        '5. Balik saat bawahnya kecokelatan, masak sampai matang lalu tiriskan.',
  ),
  RecipeModel(
    id: 'kos_003',
    name: 'Tumis Kangkung Terasi Simpel',
    category: 'Sayur',
    area: 'Indonesia',
    thumbnail: 'assets/images/tumis_kangkung.jpg',
    estimatedPrice: 5000,
    ingredients: [
      '1 ikat kangkung (siangi dan cuci bersih)',
      '2 siung bawang merah (iris)',
      '1 siung bawang putih (iris)',
      '3 buah cabai merah (iris)',
      '1/2 sdt terasi instan (opsional)',
      'Saus tiram saset dan sedikit air',
    ],
    instructions:
        '1. Tumis irisan bawang, cabai, dan terasi sampai harum.\n'
        '2. Masukkan batang kangkung dulu, beri sedikit air agar cepat layu.\n'
        '3. Masukkan daun kangkung dan saus tiram.\n'
        '4. Aduk cepat dengan api besar selama 1-2 menit agar tetap hijau dan renyah.',
  ),
  RecipeModel(
    id: 'kos_004',
    name: 'Sop Tahu Bakso Bening',
    category: 'Berkuah',
    area: 'Indonesia',
    thumbnail: 'assets/images/sop_tahu_bakso.jpg',
    estimatedPrice: 8000,
    ingredients: [
      '1 kotak tahu putih (potong dadu)',
      '5 butir bakso sapi/ayam (belah dua)',
      '1 buah wortel (iris tipis)',
      '2 siung bawang putih (geprek)',
      '1 batang daun bawang',
      'Garam, lada, kaldu bubuk, dan air secukupnya',
    ],
    instructions:
        '1. Rebus air sampai mendidih bersama bawang putih geprek.\n'
        '2. Masukkan wortel, masak sampai setengah empuk.\n'
        '3. Masukkan bakso dan tahu putih.\n'
        '4. Bumbui garam, lada, dan kaldu bubuk, koreksi rasa.\n'
        '5. Taburi daun bawang sesaat sebelum api dimatikan.',
  ),
  RecipeModel(
    id: 'kos_005',
    name: 'Indomie Nyemek Kuah Kental',
    category: 'Mi & Nasi',
    area: 'Indonesia',
    thumbnail: 'assets/images/indomie_nyemek.jpg',
    estimatedPrice: 7000,
    ingredients: [
      '1 bungkus mi instan goreng',
      '1 butir telur',
      'Sawi hijau secukupnya',
      '1 sdm saus sambal',
      '1 sdm kecap manis',
      '1 gelas air',
    ],
    instructions:
        '1. Rebus air hingga mendidih, masukkan mi dan sawi.\n'
        '2. Saat air tersisa setengah, masukkan bumbu mi instan.\n'
        '3. Tambahkan saus sambal dan kecap manis, aduk rata.\n'
        '4. Masukkan telur lalu aduk pelan agar kuah mengental.\n'
        '5. Masak sampai mi matang dan kuah nyemek lalu angkat.',
  ),
  RecipeModel(
    id: 'kos_006',
    name: 'Ayam Kecap Anak Kos',
    category: 'Lauk Hemat',
    area: 'Indonesia',
    thumbnail: 'assets/images/ayam_kecap.jpg',
    estimatedPrice: 15000,
    ingredients: [
      '250 gr ayam potong kecil',
      '3 sdm kecap manis',
      '2 siung bawang putih (cincang)',
      '3 siung bawang merah (iris)',
      '1 sdm saus tiram',
      'Garam, lada, dan sedikit air',
    ],
    instructions:
        '1. Tumis bawang merah dan bawang putih sampai harum.\n'
        '2. Masukkan ayam, masak hingga berubah warna.\n'
        '3. Tambahkan kecap manis, saus tiram, garam, lada, dan sedikit air.\n'
        '4. Masak dengan api kecil sampai bumbu meresap dan kuah mengental.',
  ),
  RecipeModel(
    id: 'kos_007',
    name: 'Tempe Orek Kecap Pedas',
    category: 'Lauk Hemat',
    area: 'Indonesia',
    thumbnail: 'assets/images/tempe_orek.jpg',
    estimatedPrice: 6000,
    ingredients: [
      '1 papan tempe (potong dadu kecil)',
      '2 siung bawang putih (iris)',
      '3 siung bawang merah (iris)',
      '3 buah cabai rawit (iris)',
      '2 sdm kecap manis',
      'Garam, gula, dan minyak goreng secukupnya',
    ],
    instructions:
        '1. Goreng tempe sampai agak kering lalu tiriskan.\n'
        '2. Tumis bawang merah, bawang putih, dan cabai sampai layu.\n'
        '3. Masukkan tempe goreng, kecap manis, sedikit garam, dan gula.\n'
        '4. Aduk rata sampai bumbu lengket merata pada tempe lalu angkat.',
  ),
  RecipeModel(
    id: 'kos_008',
    name: 'Sayur Bening Bayam Jagung',
    category: 'Sayur',
    area: 'Indonesia',
    thumbnail: 'assets/images/sayur_bening.jpg',
    estimatedPrice: 5000,
    ingredients: [
      '1 ikat bayam (petik daunnya, cuci bersih)',
      '1 buah jagung manis (potong-potong)',
      '2 siung bawang merah (iris tipis)',
      'Garam, gula, dan air secukupnya',
    ],
    instructions:
        '1. Didihkan air bersama irisan bawang merah.\n'
        '2. Masukkan potongan jagung, rebus sampai empuk.\n'
        '3. Masukkan daun bayam, tambahkan garam dan sedikit gula.\n'
        '4. Masak sebentar saja (sekitar 1 menit) lalu matikan api.',
  ),
  RecipeModel(
    id: 'kos_009',
    name: 'Soto Ayam Simpel Magic Com',
    category: 'Berkuah',
    area: 'Indonesia',
    thumbnail: 'assets/images/soto_ayam.jpg',
    estimatedPrice: 14000,
    ingredients: [
      '200 gr dada ayam (suwir setelah direbus)',
      '1 bungkus bumbu soto instan',
      '1 butir telur rebus',
      'Tauge dan bihun secukupnya (seduh air panas)',
      'Daun bawang dan jeruk nipis',
    ],
    instructions:
        '1. Rebus ayam sampai matang di panci atau magic com, lalu angkat dan suwir.\n'
        '2. Masukkan bumbu soto instan ke dalam air kaldu rebusan ayam.\n'
        '3. Siapkan bihun dan tauge di mangkuk, beri suwiran ayam dan telur rebus.\n'
        '4. Siram dengan kuah soto panas, taburi daun bawang dan perasan jeruk nipis.',
  ),
  RecipeModel(
    id: 'kos_010',
    name: 'Telur Balado Praktis',
    category: 'Lauk Hemat',
    area: 'Indonesia',
    thumbnail: 'assets/images/telur_balado.jpg',
    estimatedPrice: 9000,
    ingredients: [
      '4 butir telur (rebus lalu kupas)',
      '5 buah cabai merah keriting',
      '3 siung bawang merah',
      '2 siung bawang putih',
      '1 buah tomat kecil',
      'Garam, gula, penyedap, dan minyak secukupnya',
    ],
    instructions:
        '1. Goreng sebentar telur rebus sampai berkulit lalu tiriskan.\n'
        '2. Haluskan cabai, bawang merah, bawang putih, dan tomat.\n'
        '3. Tumis bumbu halus sampai harum dan matang.\n'
        '4. Bumbui garam, gula, dan penyedap, lalu masukkan telur dan aduk rata.',
  ),
  RecipeModel(
    id: 'kos_011',
    name: 'Nasi Telur Kecap',
    category: 'Mi & Nasi',
    area: 'Indonesia',
    thumbnail: 'assets/images/nasi_telur_kecap.jpg',
    estimatedPrice: 7000,
    ingredients: [
      '1 piring nasi putih hangat',
      '1-2 butir telur',
      '1 siung bawang putih (cincang)',
      '2 sdm kecap manis',
      '1 sdt saus tiram (opsional)',
      '1 batang daun bawang (iris)',
      'Sedikit air, lada, dan minyak goreng',
    ],
    instructions:
        '1. Ceplok telur sesuai selera lalu letakkan di atas nasi hangat.\n'
        '2. Tumis bawang putih sampai harum dengan sedikit minyak.\n'
        '3. Masukkan kecap manis, saus tiram, lada, dan sedikit air, aduk cepat.\n'
        '4. Siram saus kecap hangat di atas telur dan nasi, lalu taburi daun bawang.',
  ),
  RecipeModel(
    id: 'kos_012',
    name: 'Tumis Sosis Kentang',
    category: 'Lauk Hemat',
    area: 'Indonesia',
    thumbnail: 'assets/images/tumis_sosis_kentang.jpg',
    estimatedPrice: 10000,
    ingredients: [
      '2 buah kentang (potong dadu kecil)',
      '3 buah sosis sapi/ayam (iris serong)',
      '2 siung bawang putih (cincang)',
      '2 siung bawang merah (iris)',
      '2 sdm kecap manis',
      '1 sdm saus sambal / saus tomat',
      'Garam, lada, dan minyak goreng secukupnya',
    ],
    instructions:
        '1. Goreng kentang sampai matang dan agak berkulit, lalu tiriskan.\n'
        '2. Tumis bawang merah dan bawang putih sampai harum, masukkan sosis.\n'
        '3. Masukkan kentang goreng, lalu tambahkan kecap manis dan saus.\n'
        '4. Bumbui garam dan lada, aduk rata sampai bumbu meresap lalu angkat.',
  ),
  RecipeModel(
    id: 'kos_013',
    name: 'Tahu Crispy Sambal Kecap',
    category: 'Lauk Hemat',
    area: 'Indonesia',
    thumbnail: 'assets/images/tahu_crispy_sambal_kecap.jpg',
    estimatedPrice: 6000,
    ingredients: [
      '1 kotak tahu putih (potong dadu)',
      '3 sdm tepung bumbu serbaguna',
      '3 sdm kecap manis',
      '3 buah cabai rawit (iris tipis)',
      '1 siung bawang merah (iris tipis)',
      '1/2 buah jeruk nipis / limau (opsional)',
      'Minyak goreng secukupnya',
    ],
    instructions:
        '1. Balurkan potongan tahu dengan tepung bumbu kering sampai rata.\n'
        '2. Goreng tahu dalam minyak panas hingga garing kecokelatan, lalu tiriskan.\n'
        '3. Campur kecap manis, irisan cabai rawit, bawang merah, dan perasan jeruk nipis.\n'
        '4. Sajikan tahu crispy selagi hangat dengan sambal kecap sebagai cocolan.',
  ),
  RecipeModel(
    id: 'kos_014',
    name: 'Mi Goreng Sayur',
    category: 'Mi & Nasi',
    area: 'Indonesia',
    thumbnail: 'assets/images/mi_goreng_sayur.jpg',
    estimatedPrice: 8000,
    ingredients: [
      '1 bungkus mi instan goreng atau 1 keping mi telur',
      'Sawi hijau dan kol secukupnya (iris)',
      '1/2 buah wortel (iris korek api)',
      '2 siung bawang putih (cincang)',
      '1 sdm kecap manis',
      '1 butir telur (opsional)',
      'Garam, lada, dan minyak secukupnya',
    ],
    instructions:
        '1. Rebus mi setengah matang, lalu tiriskan.\n'
        '2. Tumis bawang putih sampai harum, orak-arik telur bila pakai.\n'
        '3. Masukkan wortel, kol, dan sawi, tumis sampai agak layu.\n'
        '4. Masukkan mi, kecap manis, dan bumbu mi/garam-lada. Aduk rata lalu sajikan.',
  ),
  RecipeModel(
    id: 'kos_015',
    name: 'Perkedel Tahu',
    category: 'Lauk Hemat',
    area: 'Indonesia',
    thumbnail: 'assets/images/perkedel_tahu.jpg',
    estimatedPrice: 6000,
    ingredients: [
      '1 kotak tahu putih (hancurkan)',
      '1 butir telur',
      '2 sdm tepung terigu',
      '1 batang daun bawang (iris halus)',
      '2 siung bawang putih (haluskan)',
      'Garam, lada, kaldu bubuk, dan minyak goreng secukupnya',
    ],
    instructions:
        '1. Peras sedikit air dari tahu yang sudah dihancurkan agar tidak mudah pecah.\n'
        '2. Campur tahu, telur, tepung terigu, daun bawang, bawang putih, garam, lada, dan kaldu.\n'
        '3. Bentuk adonan menjadi bulat pipih dengan sendok.\n'
        '4. Goreng dalam minyak panas dengan api sedang sampai kuning keemasan.',
  ),
  RecipeModel(
    id: 'kos_016',
    name: 'Sayur Sop Ekonomis',
    category: 'Berkuah',
    area: 'Indonesia',
    thumbnail: 'assets/images/sayur_sop_ekonomis.jpg',
    estimatedPrice: 6000,
    ingredients: [
      '1 bungkus sayur sop kemasan (wortel, kol, kentang, buncis)',
      '2 siung bawang putih (geprek)',
      '2 siung bawang merah (iris, goreng untuk taburan)',
      '1 batang daun bawang dan seledri',
      'Garam, lada, kaldu bubuk, dan air secukupnya',
    ],
    instructions:
        '1. Didihkan air bersama bawang putih geprek.\n'
        '2. Masukkan kentang dan wortel terlebih dahulu sampai setengah empuk.\n'
        '3. Masukkan buncis dan kol, masak sampai sayur matang.\n'
        '4. Bumbui garam, lada, dan kaldu bubuk, lalu taburi daun bawang dan seledri.',
  ),
  RecipeModel(
    id: 'kos_017',
    name: 'Tempe Orek Pedas',
    category: 'Lauk Hemat',
    area: 'Indonesia',
    thumbnail: 'assets/images/tempe_orek_pedas.jpg',
    estimatedPrice: 6000,
    ingredients: [
      '1 papan tempe (iris korek api)',
      '6 buah cabai rawit merah (iris serong)',
      '3 buah cabai merah keriting (iris)',
      '3 siung bawang merah (iris)',
      '2 siung bawang putih (iris)',
      '1 sdt gula pasir, garam, penyedap, dan sedikit air',
    ],
    instructions:
        '1. Goreng irisan tempe sampai kering keemasan lalu tiriskan.\n'
        '2. Tumis bawang merah, bawang putih, dan semua cabai sampai harum matang.\n'
        '3. Beri garam, gula pasir, penyedap, dan 2 sdm air, masak sampai agak mengental.\n'
        '4. Masukkan tempe goreng, aduk cepat hingga bumbu pedas menyelimuti tempe.',
  ),
  RecipeModel(
    id: 'kos_018',
    name: 'Telur Dadar Daun Bawang',
    category: 'Lauk Hemat',
    area: 'Indonesia',
    thumbnail: 'assets/images/telur_dadar_daun_bawang.jpg',
    estimatedPrice: 6000,
    ingredients: [
      '2 butir telur ayam',
      '2 batang daun bawang (iris agak banyak)',
      '1 buah cabai merah (iris, opsional)',
      '1/4 sdt garam',
      '1/4 sdt lada bubuk',
      'Minyak goreng secukupnya',
    ],
    instructions:
        '1. Kocok lepas telur bersama garam dan lada sampai agak berbusa.\n'
        '2. Masukkan irisan daun bawang dan cabai, aduk rata.\n'
        '3. Panaskan sedikit minyak di wajan dengan api kecil ke sedang.\n'
        '4. Tuang adonan telur, balik setelah satu sisi matang, lalu angkat saat kecokelatan.',
  ),
  RecipeModel(
    id: 'kos_019',
    name: 'Nasi Goreng Teri',
    category: 'Mi & Nasi',
    area: 'Indonesia',
    thumbnail: 'assets/images/nasi_goreng_teri.jpg',
    estimatedPrice: 10000,
    ingredients: [
      '1 piring nasi putih dingin',
      '2 sdm ikan teri medan/teri nasi (cuci bersih)',
      '2 siung bawang merah (iris)',
      '2 siung bawang putih (cincang)',
      '3 buah cabai rawit (iris)',
      '1 butir telur (opsional)',
      'Lada, kaldu bubuk, dan minyak goreng secukupnya',
    ],
    instructions:
        '1. Goreng ikan teri sampai garing lalu sisihkan sebagian untuk taburan.\n'
        '2. Tumis bawang merah, bawang putih, dan cabai dengan minyak bekas goreng teri.\n'
        '3. Masukkan nasi putih, aduk rata bersama sisa teri goreng (dan telur orak-arik).\n'
        '4. Koreksi rasa dulu sebelum tambah garam karena teri sudah asin, lalu taburi teri garing.',
  ),
  RecipeModel(
    id: 'kos_020',
    name: 'Tumis Kangkung',
    category: 'Sayur',
    area: 'Indonesia',
    thumbnail: 'assets/images/tumis_kangkung_polos.jpg',
    estimatedPrice: 5000,
    ingredients: [
      '1 ikat kangkung (petik dan cuci bersih)',
      '3 siung bawang putih (cincang)',
      '2 siung bawang merah (iris)',
      '1 sdm saus tiram',
      'Garam, lada, sedikit air, dan minyak goreng',
    ],
    instructions:
        '1. Panaskan minyak, tumis bawang merah dan bawang putih sampai harum.\n'
        '2. Masukkan kangkung dan sedikit air agar cepat empuk.\n'
        '3. Tambahkan saus tiram, sedikit garam, dan lada.\n'
        '4. Aduk cepat di api besar sekitar 1-2 menit, lalu sajikan selagi hijau segar.',
  ),
  RecipeModel(
    id: 'kos_021',
    name: 'Ayam Suwir Kecap',
    category: 'Lauk Hemat',
    area: 'Indonesia',
    thumbnail: 'assets/images/ayam_suwir_kecap.jpg',
    estimatedPrice: 14000,
    ingredients: [
      '200 gr dada ayam (rebus lalu suwir-suwir)',
      '3 siung bawang merah (iris)',
      '2 siung bawang putih (cincang)',
      '2 buah cabai rawit (iris, opsional)',
      '3 sdm kecap manis',
      '1 sdm saus tiram',
      'Garam, lada, dan sedikit air kaldu rebusan ayam',
    ],
    instructions:
        '1. Tumis bawang merah, bawang putih, dan cabai sampai harum.\n'
        '2. Masukkan ayam suwir, aduk rata bersama bumbu tumis.\n'
        '3. Tambahkan kecap manis, saus tiram, garam, lada, dan sedikit air kaldu.\n'
        '4. Masak sampai air menyusut dan bumbu meresap sempurna ke dalam ayam.',
  ),
  RecipeModel(
    id: 'kos_022',
    name: 'Bihun Goreng',
    category: 'Mi & Nasi',
    area: 'Indonesia',
    thumbnail: 'assets/images/bihun_goreng.jpg',
    estimatedPrice: 8000,
    ingredients: [
      '1 keping bihun jagung (rendam air hangat lalu tiriskan)',
      '1 butir telur',
      'Kol dan sawi secukupnya (iris)',
      '2 siung bawang putih (cincang)',
      '2 sdm kecap manis',
      '1 sdt saus tiram, garam, lada, dan minyak secukupnya',
    ],
    instructions:
        '1. Campur bihun yang sudah ditiriskan dengan kecap manis agar warnanya merata.\n'
        '2. Tumis bawang putih sampai harum, orak-arik telur lalu masukkan sayuran.\n'
        '3. Masukkan bihun, bumbui saus tiram, garam, dan lada.\n'
        '4. Aduk terus di api sedang sampai bihun matang merata lalu angkat.',
  ),
  RecipeModel(
    id: 'kos_023',
    name: 'Nasi Goreng Bawang',
    category: 'Mi & Nasi',
    area: 'Indonesia',
    thumbnail: 'assets/images/nasi_goreng_bawang.jpg',
    estimatedPrice: 6000,
    ingredients: [
      '1 piring nasi putih dingin',
      '4 siung bawang putih (cincang halus)',
      '3 siung bawang merah (iris tipis)',
      '1 batang daun bawang (iris)',
      '1 sdm margarin atau minyak goreng',
      'Garam, lada, dan kaldu bubuk secukupnya',
    ],
    instructions:
        '1. Panaskan margarin atau minyak, tumis bawang merah dan bawang putih sampai wangi dan keemasan.\n'
        '2. Masukkan nasi putih, tekan-tekan agar tidak menggumpal.\n'
        '3. Bumbui garam, lada, dan kaldu bubuk, masak sambil diaduk rata.\n'
        '4. Taburi irisan daun bawang sesaat sebelum diangkat, lalu sajikan hangat.',
  ),
];

/// Cari resep lokal berdasarkan nama, kategori, atau isi bahan (opsional filter kategori).
List<RecipeModel> searchKosRecipes(String query, {String category = 'Semua'}) {
  final pool = filterKosRecipesByCategory(category);
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return pool;

  final tokens = q
      .split(RegExp(r'[,;\n]+'))
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toList();

  return pool.where((recipe) {
    final name = recipe.name.toLowerCase();
    final cat = recipe.category.toLowerCase();
    final ingredientsText = recipe.ingredients.join(' ').toLowerCase();
    if (name.contains(q) || cat.contains(q) || ingredientsText.contains(q)) {
      return true;
    }
    return tokens.any(
      (token) =>
          name.contains(token) ||
          cat.contains(token) ||
          ingredientsText.contains(token),
    );
  }).toList();
}

/// Filter resep lokal berdasarkan kategori bahasa Indonesia.
List<RecipeModel> filterKosRecipesByCategory(String category) {
  final clean = category.trim().toLowerCase();
  if (clean.isEmpty || clean == 'semua') return kosIndonesianRecipes;
  return kosIndonesianRecipes
      .where((recipe) => recipe.category.toLowerCase() == clean)
      .toList();
}

/// Cari 1 resep lokal berdasarkan ID.
RecipeModel? findKosRecipeById(String id) {
  for (final recipe in kosIndonesianRecipes) {
    if (recipe.id == id) return recipe;
  }
  return null;
}

/// Rekomendasi resep hemat berdasarkan harga termurah per porsi.
List<RecipeModel> recommendKosRecipesByBudget({
  int maxPrice = 10000,
  int limit = 6,
}) {
  final filtered =
      kosIndonesianRecipes
          .where(
            (recipe) =>
                recipe.estimatedPrice > 0 && recipe.estimatedPrice <= maxPrice,
          )
          .toList()
        ..sort((a, b) {
          final byPrice = a.estimatedPrice.compareTo(b.estimatedPrice);
          if (byPrice != 0) return byPrice;
          return a.name.compareTo(b.name);
        });
  return filtered.take(limit).toList();
}

/// Rekomendasi resep berdasarkan bahan yang dimiliki pengguna,
/// diurutkan dari persentase kecocokan tertinggi lalu harga termurah.
List<
  ({RecipeModel recipe, int matchedCount, int totalCount, double matchPercent})
>
rankKosRecipesByIngredients(
  String rawInput, {
  String category = 'Semua',
  int limit = 23,
}) {
  final tokens = rawInput
      .toLowerCase()
      .split(RegExp(r'[,;\n]+'))
      .map((item) => item.trim())
      .where((item) => item.isNotEmpty)
      .toSet()
      .toList();

  final pool = filterKosRecipesByCategory(category);
  final ranked =
      pool
          .map((recipe) {
            final text = '${recipe.name} ${recipe.ingredients.join(' ')}'
                .toLowerCase();
            final matched = tokens.isEmpty
                ? 0
                : tokens.where((token) => text.contains(token)).length;
            final percent = tokens.isEmpty
                ? 0.0
                : (matched / tokens.length) * 100.0;
            return (
              recipe: recipe,
              matchedCount: matched,
              totalCount: tokens.length,
              matchPercent: percent,
            );
          })
          .where((item) => tokens.isEmpty || item.matchedCount > 0)
          .toList()
        ..sort((a, b) {
          final byPercent = b.matchPercent.compareTo(a.matchPercent);
          if (byPercent != 0) return byPercent;
          final byMatched = b.matchedCount.compareTo(a.matchedCount);
          if (byMatched != 0) return byMatched;
          final byPrice = a.recipe.estimatedPrice.compareTo(
            b.recipe.estimatedPrice,
          );
          if (byPrice != 0) return byPrice;
          return a.recipe.name.compareTo(b.recipe.name);
        });

  return ranked.take(limit).toList();
}

/// Rekomendasi menu serupa untuk ditampilkan di detail resep.
List<RecipeModel> getSimilarKosRecipes(RecipeModel target, {int limit = 4}) {
  const stopWords = {
    'air',
    'garam',
    'gula',
    'lada',
    'minyak',
    'goreng',
    'secukupnya',
    'sedikit',
    'opsional',
    'bubuk',
    'kaldu',
    'penyedap',
    'iris',
    'cincang',
    'halus',
    'potong',
  };

  Set<String> extractTokens(RecipeModel item) {
    return item.ingredients
        .join(' ')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 4 && !stopWords.contains(w))
        .toSet();
  }

  final baseTokens = extractTokens(target);
  final scored =
      kosIndonesianRecipes.where((recipe) => recipe.id != target.id).map((
        recipe,
      ) {
        var score = 0;
        if (recipe.category.toLowerCase() == target.category.toLowerCase()) {
          score += 3;
        }
        final shared = extractTokens(recipe).intersection(baseTokens).length;
        score += shared;
        return (recipe: recipe, score: score);
      }).toList()..sort((a, b) {
        final byScore = b.score.compareTo(a.score);
        if (byScore != 0) return byScore;
        return a.recipe.estimatedPrice.compareTo(b.recipe.estimatedPrice);
      });

  return scored.take(limit).map((e) => e.recipe).toList();
}
