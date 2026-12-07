class BookModel {
  final String id;
  final String title;
  final String author;
  final double price;
  final String imagePath;
  final String category;
  final String synopsis;
  bool isWishlisted;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.imagePath,
    required this.category,
    this.synopsis = '',
    this.isWishlisted = false,
  });

  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      author: map['author']?.toString() ?? '',
      category: map['category']?.toString() ?? 'Mindset',
      price: (map['price'] is num)
          ? (map['price'] as num).toDouble()
          : double.tryParse(map['price']?.toString() ?? '0') ?? 0.0,
      imagePath: map['image_url']?.toString() ?? map['imagePath']?.toString() ?? '',
      synopsis: map['synopsis']?.toString() ?? '',
      isWishlisted: false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category': category,
      'price': price,
      'image_url': imagePath,
      'synopsis': synopsis,
    };
  }
}

// Data dummy buku sebagai fallback jika offline/sebelum sync
final List<BookModel> dummyBooks = [
  BookModel(
    id: '1',
    title: 'Atomic Habits',
    author: 'James Clear',
    price: 108000,
    imagePath: 'alibooks/buku/atomic-habits.png',
    category: 'Productivity',
    synopsis:
        'Atomic Habits karya James Clear adalah buku pengembangan diri yang membahas bagaimana perubahan kecil (atomis) yang dilakukan secara konsisten dapat menghasilkan perubahan besar dalam hidup. Melalui kerangka Four Laws of Behavior Change, Clear menjelaskan cara membangun kebiasaan baik dan menghilangkan kebiasaan buruk secara efektif.',
  ),
  BookModel(
    id: '2',
    title: 'Filosofi Teras',
    author: 'Henry Manampiring',
    price: 95000,
    imagePath: 'alibooks/buku/filosofi-teras.png',
    category: 'Mindset',
    synopsis:
        'Filosofi Teras adalah pengantar filsafat Stoa (Stoisisme) yang dikemas secara praktis dan relevan untuk mengatasi kekhawatiran, overthinking, serta emosi negatif dalam kehidupan sehari-hari.',
  ),
  BookModel(
    id: '3',
    title: 'Bicara Ada Seninya',
    author: 'Larry King',
    price: 85000,
    imagePath: 'alibooks/buku/bicara-ada-seninya.png',
    category: 'Communication',
    synopsis:
        'Bicara Ada Seninya membagikan rahasia komunikasi efektif dari sang maestro wawancara legendaris, bagaimana berbicara dengan percaya diri kepada siapa saja, kapan saja, dan dalam situasi apa saja.',
  ),
  BookModel(
    id: '4',
    title: 'Bodo Amat',
    author: 'Mark Manson',
    price: 89000,
    imagePath: 'alibooks/buku/bodo-amat.png',
    category: 'Mindset',
    synopsis:
        'Sebuah Seni untuk Bersikap Bodo Amat adalah panduan realistis untuk fokus pada hal-hal yang benar-benar bermakna dalam hidup, dan melepaskan tekanan untuk selalu merasa positif di segala situasi.',
  ),
  BookModel(
    id: '5',
    title: 'Berani Tidak Disukai',
    author: 'Ichiro Kishimi',
    price: 99000,
    imagePath: 'alibooks/buku/berani-tidak-disukai.png',
    category: 'Mindset',
    synopsis:
        'Berani Tidak Disukai mengupas psikologi Alfred Adler melalui dialog filosofis tentang bagaimana membebaskan diri dari ekspektasi orang lain dan menemukan kebahagiaan sejati.',
  ),
  BookModel(
    id: '6',
    title: 'Psychology of Money',
    author: 'Morgan Housel',
    price: 115000,
    imagePath: 'alibooks/buku/psychology-of-money.png',
    category: 'Finance',
    synopsis:
        'The Psychology of Money mengajarkan bahwa kesuksesan finansial bukan hanya soal kepintaran matematika atau rumus keuangan, melainkan tentang bagaimana perilaku dan psikologi kita memperlakukan uang.',
  ),
  BookModel(
    id: '7',
    title: 'Think and Grow Rich',
    author: 'Napoleon Hill',
    price: 79000,
    imagePath: 'alibooks/buku/think-and-grow-rich.png',
    category: 'Finance',
    synopsis:
        'Karya klasik legendaris tentang rahasia keberhasilan dan kekayaan dari tokoh-tokoh paling sukses di dunia, berlandaskan kekuatan pikiran, tekad, dan rencana yang terorganisir.',
  ),
  BookModel(
    id: '8',
    title: 'Thinking Fast and Slow',
    author: 'Daniel Kahneman',
    price: 125000,
    imagePath: 'alibooks/buku/thinking-fast-and-slow.png',
    category: 'Productivity',
    synopsis:
        'Pemenang Nobel Daniel Kahneman membedah dua sistem yang mengendalikan cara berpikir manusia: Sistem 1 yang cepat dan intuitif, serta Sistem 2 yang lambat, logis, dan analitis.',
  ),
  BookModel(
    id: '9',
    title: 'How to Win Friends',
    author: 'Dale Carnegie',
    price: 92000,
    imagePath: 'alibooks/buku/win-friends.png',
    category: 'Communication',
    synopsis:
        'Panduan abadi hubungan antarmanusia dan pengaruh interpersonal yang telah membantu jutaan orang meraih kesuksesan dalam bisnis maupun kehidupan pribadi.',
  ),
];
