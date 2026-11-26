// Witria (ويتريا) - Arabic brain-teaser quiz.
//
// File layout (single file, top to bottom):
//   1. Entry point + palette + models
//   2. Question bank (4 categories x 20 levels: easy -> medium -> hard)
//   3. Sfx (tones generated in code) and Notifier (comeback reminders)
//   4. App shell, game state and screens (home / levels / quiz / result)
//   5. Shared doodle widgets
//   6. DoodlePainter: every illustration is vector code, no image assets
//
import 'dart:math';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Notifier.init();
  Notifier.scheduleComeback();
  runApp(const WitriaApp());
}

// ======================= Palette =======================
const Color kCream = Color(0xFFFBF7EF);
const Color kInk = Color(0xFF2E2A26);
const Color kTeal = Color(0xFF2EB8A6);
const Color kCoral = Color(0xFFFF7F66);
const Color kSunny = Color(0xFFFFD166);
const Color kSky = Color(0xFF8ED1E8);
const Color kGood = Color(0xFF4CB56B);
const Color kBad = Color(0xFFE8554E);
const Color kBrown = Color(0xFFB5835A);
const Color kGrey = Color(0xFFD5D0C6);
const Color kPink = Color(0xFFF4A6B8);
const Color kPurple = Color(0xFFA78BDA);

// ======================= Models =======================
class Question {
  final String text;
  final List<String> options;
  final int correctIndex;
  final String art; // doodle id, optional args after ':' e.g. plus:7,8

  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.art,
  });
}

class QuizCategory {
  final String name;
  final String emoji;
  final String art;
  final Color color;
  final bool lightText;
  final List<Question> questions;

  const QuizCategory({
    required this.name,
    required this.emoji,
    required this.art,
    required this.color,
    required this.lightText,
    required this.questions,
  });
}

// Difficulty by level number (1-based): 1-7 easy, 8-14 medium, 15-20 hard
int difficultyOf(int index) => index < 7 ? 0 : (index < 14 ? 1 : 2);
const List<String> kDiffNames = ['سهل', 'متوسط', 'صعب'];
const List<Color> kDiffColors = [kGood, kSunny, kCoral];

// ======================= Question Bank (20 per category) =======================
const List<QuizCategory> kCategories = [
  // ---------- ألغاز وذكاء ----------
  QuizCategory(
    name: 'ألغاز وذكاء',
    emoji: '🧩',
    art: 'bulb',
    color: kTeal,
    lightText: true,
    questions: [
      Question(
        text: 'ما هو الشيء الذي كلما أخذت منه كَبُر؟',
        options: ['الحفرة', 'الجبل', 'البحر', 'الشجرة'],
        correctIndex: 0,
        art: 'hole',
      ),
      Question(
        text: 'له عينٌ واحدة ولا يرى، فما هو؟',
        options: ['النظارة', 'الإبرة', 'التلسكوب', 'المرآة'],
        correctIndex: 1,
        art: 'needle',
      ),
      Question(
        text: 'له أسنان ولا يعضّ، ونرتّب به شعرنا، فما هو؟',
        options: ['التمساح', 'المشط', 'القط', 'الكلب'],
        correctIndex: 1,
        art: 'comb',
      ),
      Question(
        text: 'يمشي بلا أرجل ويدخل الأذن، فما هو؟',
        options: ['الساعة', 'الصوت', 'النملة', 'الظل'],
        correctIndex: 1,
        art: 'sound',
      ),
      Question(
        text: 'يكتب ولا يقرأ، فما هو؟',
        options: ['القلم', 'الكتاب', 'الطالب', 'الجدار'],
        correctIndex: 0,
        art: 'pencil',
      ),
      Question(
        text: 'ما الشيء الذي لا يمشي إلا بالضرب؟',
        options: ['الحصان', 'المسمار', 'الكرة', 'الطبل'],
        correctIndex: 1,
        art: 'nail',
      ),
      Question(
        text: 'له عقارب ولا يلدغ، فما هو؟',
        options: ['الساعة', 'الثعبان', 'العقرب', 'الخريطة'],
        correctIndex: 0,
        art: 'clock',
      ),
      Question(
        text: 'يحملك وتحمله في الوقت نفسه، فما هو؟',
        options: ['الحقيبة', 'الحذاء', 'الكرسي', 'القبعة'],
        correctIndex: 1,
        art: 'shoe',
      ),
      Question(
        text: 'ما هو الباب الذي لا يمكن فتحه أبداً؟',
        options: ['الباب الحديدي', 'باب البيت', 'الباب المفتوح', 'الباب القديم'],
        correctIndex: 2,
        art: 'door',
      ),
      Question(
        text: 'أي شهر من شهور السنة فيه 28 يوماً؟',
        options: ['فبراير فقط', 'شهور الصيف', 'كل الشهور', 'لا يوجد'],
        correctIndex: 2,
        art: 'calendar',
      ),
      Question(
        text: 'قبل اكتشافه، ما كان أعلى جبل في العالم؟',
        options: ['كليمنجارو', 'جبل إفرست', 'جبال الألب', 'لم يكن هناك جبل'],
        correctIndex: 1,
        art: 'mountain',
      ),
      Question(
        text: 'كم مرة تستطيع طرح الرقم 5 من الرقم 25؟',
        options: ['خمس مرات', 'أربع مرات', 'مرة واحدة فقط', 'عشر مرات'],
        correctIndex: 2,
        art: 'minus:5,1',
      ),
      Question(
        text: 'ما الشيء الذي يكون أمامك دائماً ولا تراه؟',
        options: ['الظل', 'المستقبل', 'الهواء', 'الحائط'],
        correctIndex: 1,
        art: 'road',
      ),
      Question(
        text: 'ما الشيء الذي كلما زاد نقص؟',
        options: ['العمر', 'المال', 'الطعام', 'الماء'],
        correctIndex: 0,
        art: 'candle',
      ),
      Question(
        text: 'يسمع بلا أذن ويتكلم بلا لسان، فما هو؟',
        options: ['الراديو', 'الهاتف', 'الكتاب', 'الببغاء'],
        correctIndex: 1,
        art: 'phone',
      ),
      Question(
        text: 'ما الشيء الذي تملكه ولكن غيرك يستخدمه أكثر منك؟',
        options: ['سيارتك', 'هاتفك', 'اسمك', 'بيتك'],
        correctIndex: 2,
        art: 'nametag',
      ),
      Question(
        text: 'رجل يقول وهو ينظر إلى صورة: ليس لي إخوة، لكن والد هذا الرجل هو ابن أبي. من الرجل في الصورة؟',
        options: ['أبوه', 'ابنه', 'هو نفسه', 'عمّه'],
        correctIndex: 1,
        art: 'photo',
      ),
      Question(
        text: 'ما الشيء الذي يرتفع وينخفض ولا يتحرك من مكانه؟',
        options: ['الدرج', 'البالون', 'الميزان', 'الموج'],
        correctIndex: 0,
        art: 'stairs',
      ),
      Question(
        text: 'كان معك 3 تفاحات وأخذت منها 2، كم تفاحة معك أنت؟',
        options: ['واحدة', 'اثنتان', 'ثلاث', 'صفر'],
        correctIndex: 1,
        art: 'apples:3',
      ),
      Question(
        text: 'أعطاك الطبيب 3 حبات دواء وقال لك: خذ واحدة كل نصف ساعة. كم تكفيك؟',
        options: ['ساعة ونصف', 'ساعة', 'ثلاث ساعات', 'نصف ساعة'],
        correctIndex: 1,
        art: 'pills',
      ),
    ],
  ),
  // ---------- معلومات عامة ----------
  QuizCategory(
    name: 'معلومات عامة',
    emoji: '🌍',
    art: 'globe',
    color: kSunny,
    lightText: false,
    questions: [
      Question(
        text: 'ما هي عاصمة مصر؟',
        options: ['الإسكندرية', 'القاهرة', 'أسوان', 'الجيزة'],
        correctIndex: 1,
        art: 'pyramid',
      ),
      Question(
        text: 'ما هي عاصمة اليابان؟',
        options: ['بكين', 'سول', 'طوكيو', 'بانكوك'],
        correctIndex: 2,
        art: 'fuji',
      ),
      Question(
        text: 'كم عدد قارات العالم؟',
        options: ['5', '6', '7', '8'],
        correctIndex: 2,
        art: 'globe',
      ),
      Question(
        text: 'كم عدد ألوان قوس قزح؟',
        options: ['5', '6', '7', '9'],
        correctIndex: 2,
        art: 'rainbow',
      ),
      Question(
        text: 'كم عدد لاعبي فريق كرة القدم داخل الملعب؟',
        options: ['9', '10', '11', '12'],
        correctIndex: 2,
        art: 'ball',
      ),
      Question(
        text: 'ما هو أكبر كوكب في المجموعة الشمسية؟',
        options: ['الأرض', 'المشتري', 'زحل', 'المريخ'],
        correctIndex: 1,
        art: 'planet',
      ),
      Question(
        text: 'ما هو الكوكب الأحمر؟',
        options: ['المريخ', 'الزهرة', 'عطارد', 'نبتون'],
        correctIndex: 0,
        art: 'mars',
      ),
      Question(
        text: 'ما هو أكبر محيطات العالم؟',
        options: ['الأطلسي', 'الهندي', 'المتجمد الشمالي', 'الهادئ'],
        correctIndex: 3,
        art: 'waves',
      ),
      Question(
        text: 'ما هو أطول أنهار العالم؟',
        options: ['النيل', 'الأمازون', 'الفرات', 'الدانوب'],
        correctIndex: 0,
        art: 'river',
      ),
      Question(
        text: 'ما هو أسرع حيوان بري في العالم؟',
        options: ['الأسد', 'الغزال', 'الفهد', 'الحصان'],
        correctIndex: 2,
        art: 'paw',
      ),
      Question(
        text: 'ما هي أصغر دولة في العالم؟',
        options: ['موناكو', 'الفاتيكان', 'سنغافورة', 'مالطا'],
        correctIndex: 1,
        art: 'flag',
      ),
      Question(
        text: 'ما هو المعدن السائل في درجة حرارة الغرفة؟',
        options: ['الحديد', 'الذهب', 'الألومنيوم', 'الزئبق'],
        correctIndex: 3,
        art: 'thermo',
      ),
      Question(
        text: 'كم عدد عظام جسم الإنسان البالغ تقريباً؟',
        options: ['106', '206', '306', '406'],
        correctIndex: 1,
        art: 'bone',
      ),
      Question(
        text: 'ما هو الغاز الذي تمتصه النباتات لتصنع غذاءها؟',
        options: ['الأكسجين', 'النيتروجين', 'ثاني أكسيد الكربون', 'الهيليوم'],
        correctIndex: 2,
        art: 'leaf',
      ),
      Question(
        text: 'من رسم لوحة الموناليزا؟',
        options: ['بيكاسو', 'فان جوخ', 'ليوناردو دا فينشي', 'مايكل أنجلو'],
        correctIndex: 2,
        art: 'frame',
      ),
      Question(
        text: 'ما هي أكبر صحراء حارة في العالم؟',
        options: ['صحراء النفود', 'الصحراء الكبرى', 'صحراء جوبي', 'صحراء كالاهاري'],
        correctIndex: 1,
        art: 'dunes',
      ),
      Question(
        text: 'ما هو الرمز الكيميائي للذهب؟',
        options: ['Ag', 'Fe', 'Au', 'Gd'],
        correctIndex: 2,
        art: 'gold',
      ),
      Question(
        text: 'ما هي أعلى قمة جبل في العالم؟',
        options: ['إفرست', 'كيليمانجارو', 'مونت بلان', 'الأنديز'],
        correctIndex: 0,
        art: 'mountain',
      ),
      Question(
        text: 'ما هي اللغة الأكثر انتشاراً في العالم من حيث عدد المتحدثين بها كلغة أم؟',
        options: ['الإنجليزية', 'الإسبانية', 'الصينية (الماندرين)', 'العربية'],
        correctIndex: 2,
        art: 'speech',
      ),
      Question(
        text: 'كم عدد كواكب المجموعة الشمسية؟',
        options: ['7', '8', '9', '10'],
        correctIndex: 1,
        art: 'orbit',
      ),
    ],
  ),
  // ---------- رياضيات خفيفة ----------
  QuizCategory(
    name: 'رياضيات خفيفة',
    emoji: '🔢',
    art: 'calc',
    color: kCoral,
    lightText: true,
    questions: [
      Question(
        text: 'كم ناتج 7 + 8؟',
        options: ['13', '14', '15', '16'],
        correctIndex: 2,
        art: 'plus:7,8',
      ),
      Question(
        text: 'كان معك 10 تفاحات وأكلت 4، كم بقي معك؟',
        options: ['5', '6', '7', '4'],
        correctIndex: 1,
        art: 'minus:10,4',
      ),
      Question(
        text: 'ما هو نصف العدد 50؟',
        options: ['20', '25', '30', '15'],
        correctIndex: 1,
        art: 'pie:1,2',
      ),
      Question(
        text: 'كم ناتج 5 × 4؟',
        options: ['15', '20', '25', '30'],
        correctIndex: 1,
        art: 'times:5,4',
      ),
      Question(
        text: 'وزّعنا 20 حلوى على 4 أطفال بالتساوي، كم حلوى لكل طفل؟',
        options: ['4', '5', '6', '8'],
        correctIndex: 1,
        art: 'divide:20,4',
      ),
      Question(
        text: 'كم ناتج 12 × 3؟',
        options: ['33', '36', '39', '42'],
        correctIndex: 1,
        art: 'times:12,3',
      ),
      Question(
        text: 'كم ناتج 9 × 9؟',
        options: ['72', '79', '81', '99'],
        correctIndex: 2,
        art: 'times:9,9',
      ),
      Question(
        text: 'كم ناتج 100 − 37؟',
        options: ['63', '67', '73', '53'],
        correctIndex: 0,
        art: 'numline:37,100',
      ),
      Question(
        text: 'كم يساوي 6² (ستة تربيع)؟',
        options: ['12', '26', '36', '46'],
        correctIndex: 2,
        art: 'square:6',
      ),
      Question(
        text: 'كم يساوي 15٪ من 200؟',
        options: ['15', '25', '30', '35'],
        correctIndex: 2,
        art: 'percent',
      ),
      Question(
        text: 'كم مجموع زوايا المثلث؟',
        options: ['90 درجة', '120 درجة', '180 درجة', '360 درجة'],
        correctIndex: 2,
        art: 'triangle',
      ),
      Question(
        text: 'ما هو العدد الأولي الذي يأتي بعد الرقم 7؟',
        options: ['8', '9', '10', '11'],
        correctIndex: 3,
        art: 'numline:8,12',
      ),
      Question(
        text: 'كم دقيقة في ساعتين؟',
        options: ['90', '100', '120', '180'],
        correctIndex: 2,
        art: 'clock',
      ),
      Question(
        text: 'كم ناتج 25 × 4؟',
        options: ['90', '100', '120', '150'],
        correctIndex: 1,
        art: 'coins',
      ),
      Question(
        text: 'كم ناتج 2 + 2 × 3؟',
        options: ['12', '8', '10', '7'],
        correctIndex: 1,
        art: 'calc',
      ),
      Question(
        text: 'ما مساحة مستطيل طوله 8 وعرضه 5؟',
        options: ['13', '26', '40', '45'],
        correctIndex: 2,
        art: 'rect:8,5',
      ),
      Question(
        text: 'ما محيط مربع طول ضلعه 7؟',
        options: ['14', '21', '28', '49'],
        correctIndex: 2,
        art: 'rect:7,7',
      ),
      Question(
        text: 'ما هو الجذر التربيعي للعدد 144؟',
        options: ['10', '11', '12', '14'],
        correctIndex: 2,
        art: 'sqrt',
      ),
      Question(
        text: 'ما هو العدد الزوجي الوحيد الذي هو عدد أولي؟',
        options: ['2', '4', '6', '8'],
        correctIndex: 0,
        art: 'numline:2,12',
      ),
      Question(
        text: 'سيارة تسير بسرعة 60 كم في الساعة، كم تقطع في 3 ساعات؟',
        options: ['120 كم', '150 كم', '180 كم', '200 كم'],
        correctIndex: 2,
        art: 'car',
      ),
    ],
  ),
  // ---------- أسئلة إسلامية ----------
  QuizCategory(
    name: 'أسئلة إسلامية',
    emoji: '🕌',
    art: 'crescent',
    color: kSky,
    lightText: false,
    questions: [
      Question(
        text: 'كم عدد أركان الإسلام؟',
        options: ['4', '5', '6', '7'],
        correctIndex: 1,
        art: 'pillars',
      ),
      Question(
        text: 'كم عدد سور القرآن الكريم؟',
        options: ['110', '114', '120', '99'],
        correctIndex: 1,
        art: 'quran',
      ),
      Question(
        text: 'من هو أول مؤذن في الإسلام؟',
        options: [
          'عمر بن الخطاب',
          'علي بن أبي طالب',
          'بلال بن رباح',
          'سلمان الفارسي',
        ],
        correctIndex: 2,
        art: 'minaret',
      ),
      Question(
        text: 'كم عدد الصلوات المفروضة في اليوم والليلة؟',
        options: ['3', '4', '5', '6'],
        correctIndex: 2,
        art: 'rug',
      ),
      Question(
        text: 'إلى أين يتجه المسلمون في صلاتهم؟',
        options: ['المسجد الأقصى', 'الكعبة المشرفة', 'المسجد النبوي', 'جبل عرفة'],
        correctIndex: 1,
        art: 'kaaba',
      ),
      Question(
        text: 'ما هو الشهر الذي يصومه المسلمون؟',
        options: ['شعبان', 'رجب', 'رمضان', 'محرم'],
        correctIndex: 2,
        art: 'crescent',
      ),
      Question(
        text: 'ما هي أطول سورة في القرآن الكريم؟',
        options: ['آل عمران', 'النساء', 'البقرة', 'المائدة'],
        correctIndex: 2,
        art: 'quran',
      ),
      Question(
        text: 'كم عدد أركان الإيمان؟',
        options: ['5', '6', '7', '4'],
        correctIndex: 1,
        art: 'heart',
      ),
      Question(
        text: 'ما هي أقصر سورة في القرآن الكريم؟',
        options: ['الكوثر', 'الإخلاص', 'الناس', 'الفلق'],
        correctIndex: 0,
        art: 'river',
      ),
      Question(
        text: 'كم عدد أجزاء القرآن الكريم؟',
        options: ['28', '29', '30', '31'],
        correctIndex: 2,
        art: 'quran',
      ),
      Question(
        text: 'كم عدد أبواب الجنة؟',
        options: ['7', '8', '9', '10'],
        correctIndex: 1,
        art: 'gate',
      ),
      Question(
        text: 'ما هي السورة التي نزلت فيها أول آيات من القرآن الكريم (في غار حراء)؟',
        options: ['الفاتحة', 'البقرة', 'العلق', 'الإخلاص'],
        correctIndex: 2,
        art: 'cave',
      ),
      Question(
        text: 'كم عدد الأنبياء المذكورين بأسمائهم في القرآن الكريم؟',
        options: ['20', '25', '30', '15'],
        correctIndex: 1,
        art: 'stars',
      ),
      Question(
        text: 'من هو النبي الذي ابتلعه الحوت؟',
        options: ['يونس', 'موسى', 'أيوب', 'يوسف'],
        correctIndex: 0,
        art: 'whale',
      ),
      Question(
        text: 'من هو النبي الذي بنى السفينة بأمر الله؟',
        options: ['إبراهيم', 'نوح', 'صالح', 'هود'],
        correctIndex: 1,
        art: 'ark',
      ),
      Question(
        text: 'ما هي الليلة التي نزل فيها القرآن الكريم؟',
        options: ['ليلة القدر', 'ليلة الإسراء', 'ليلة النصف من شعبان', 'ليلة عرفة'],
        correctIndex: 0,
        art: 'night',
      ),
      Question(
        text: 'ما هي السورة التي تُسمّى قلب القرآن؟',
        options: ['الرحمن', 'يس', 'الكهف', 'الملك'],
        correctIndex: 1,
        art: 'heart',
      ),
      Question(
        text: 'من هو النبي الذي ألقاه قومه في النار فكانت عليه برداً وسلاماً؟',
        options: ['موسى', 'عيسى', 'إبراهيم', 'إسماعيل'],
        correctIndex: 2,
        art: 'fire',
      ),
      Question(
        text: 'كم عدد الأنبياء أولي العزم من الرسل؟',
        options: ['3', '4', '5', '7'],
        correctIndex: 2,
        art: 'hand5',
      ),
      Question(
        text: 'ما هي السورة التي لا تبدأ بالبسملة؟',
        options: ['التوبة', 'الفاتحة', 'الكهف', 'يس'],
        correctIndex: 0,
        art: 'scroll',
      ),
    ],
  ),
];

// ======================= Fun feedback lines =======================
const List<String> kPraise = [
  'إجابة صحيحة! أحسنت 👏',
  'برافو عليك! 🎉',
  'صحيحة! دماغك شغالة 🔥',
  'ممتاز! استمر 💪',
  'عاش! إجابة مظبوطة ⭐',
];

const List<String> kOops = [
  'إجابة خاطئة.. ركّز أكثر 😅',
  'للأسف غلط! المرة الجاية 💫',
  'مش دي الإجابة 😬',
  'قريب.. بس مش صح 🙈',
];

// ======================= Sounds (built in code, no files) =======================
class Sfx {
  static final AudioPlayer _player = AudioPlayer();
  static bool enabled = true;

  static final Uint8List good = _wav([
    [660.0, 0.11],
    [880.0, 0.11],
    [1175.0, 0.2],
  ]);
  static final Uint8List bad = _wav([
    [220.0, 0.16],
    [165.0, 0.28],
  ]);
  static final Uint8List tap = _wav([
    [500.0, 0.05],
  ]);

  static Uint8List _wav(List<List<double>> notes) {
    const int rate = 22050;
    final List<int> samples = <int>[];
    for (final List<double> n in notes) {
      final int count = (rate * n[1]).round();
      for (int i = 0; i < count; i++) {
        final double t = i / rate;
        final double fadeIn = min(1.0, i / 150.0);
        final double fadeOut = min(1.0, (count - i) / 500.0);
        final double env = min(fadeIn, fadeOut);
        samples.add((sin(2 * pi * n[0] * t) * env * 0.45 * 32767).round());
      }
    }
    final ByteData d = ByteData(44 + samples.length * 2);
    void str(int off, String s) {
      for (int i = 0; i < s.length; i++) {
        d.setUint8(off + i, s.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    d.setUint32(4, 36 + samples.length * 2, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    d.setUint32(16, 16, Endian.little);
    d.setUint16(20, 1, Endian.little);
    d.setUint16(22, 1, Endian.little);
    d.setUint32(24, rate, Endian.little);
    d.setUint32(28, rate * 2, Endian.little);
    d.setUint16(32, 2, Endian.little);
    d.setUint16(34, 16, Endian.little);
    str(36, 'data');
    d.setUint32(40, samples.length * 2, Endian.little);
    for (int i = 0; i < samples.length; i++) {
      d.setInt16(44 + i * 2, samples[i], Endian.little);
    }
    return d.buffer.asUint8List();
  }

  static Future<void> play(Uint8List bytes) async {
    if (!enabled) return;
    try {
      await _player.stop();
      await _player.play(BytesSource(bytes));
    } catch (_) {}
  }
}

// ======================= Re-engagement notifications =======================
class Notifier {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const List<String> _msgs = [
    'وحشتنا! ارجع لويتريا وكمّل التحدي 🧠',
    'دماغك محتاجة تمرين النهاردة 💪 تعالى العب شوية',
    'فيه أسئلة جديدة مستنياك في ويتريا 🔥',
  ];

  static Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      const InitializationSettings settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(settings);
      final AndroidFlutterLocalNotificationsPlugin? android =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {}
  }

  // Cancels old reminders and sets new ones 3 and 7 days from now.
  // Called every time the app opens, resumes or goes to background,
  // so a reminder only shows up if the player really stayed away.
  static Future<void> scheduleComeback() async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
      const NotificationDetails details = NotificationDetails(
        android: AndroidNotificationDetails(
          'comeback',
          'تذكير باللعب',
          channelDescription: 'تذكير لما تغيب عن اللعبة فترة',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      );
      final Random r = Random();
      final tz.TZDateTime now = tz.TZDateTime.now(tz.UTC);
      await _plugin.zonedSchedule(
        1,
        'ويتريا 🧠',
        _msgs[r.nextInt(_msgs.length)],
        now.add(const Duration(days: 3)),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      await _plugin.zonedSchedule(
        2,
        'ويتريا 🧠',
        _msgs[r.nextInt(_msgs.length)],
        now.add(const Duration(days: 7)),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {}
  }
}

// ======================= App =======================
class WitriaApp extends StatelessWidget {
  const WitriaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ويتريا',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kCream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kTeal,
          brightness: Brightness.light,
        ).copyWith(surface: kCream, primary: kTeal, secondary: kCoral),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const GameRoot(),
    );
  }
}

enum _Screen { home, levels, quiz, result }

class GameRoot extends StatefulWidget {
  const GameRoot({super.key});

  @override
  State<GameRoot> createState() => _GameRootState();
}

class _GameRootState extends State<GameRoot> with WidgetsBindingObserver {
  _Screen _screen = _Screen.home;
  QuizCategory? _category;
  int _index = 0;
  int _startIndex = 0;
  int _score = 0;
  int _totalStars = 0;
  int? _selected;
  bool _answered = false;
  bool _quick = false;
  String _feedback = '';
  int _advanceToken = 0;
  final Random _rng = Random();
  final Map<String, Set<int>> _done = <String, Set<int>>{};

  static const List<String> _letters = ['أ', 'ب', 'ج', 'د'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.resumed ||
        state == AppLifecycleState.detached) {
      Notifier.scheduleComeback();
    }
  }

  void _startQuiz(QuizCategory category, {int startAt = 0, bool quick = false}) {
    Sfx.play(Sfx.tap);
    setState(() {
      _advanceToken++;
      _category = category;
      _quick = quick;
      _startIndex = startAt;
      _index = startAt;
      _score = 0;
      _selected = null;
      _answered = false;
      _feedback = '';
      _screen = _Screen.quiz;
    });
  }

  void _startQuick() {
    final List<Question> all = <Question>[];
    for (final QuizCategory c in kCategories) {
      all.addAll(c.questions);
    }
    all.shuffle(_rng);
    final QuizCategory quick = QuizCategory(
      name: 'تحدي سريع',
      emoji: '⚡',
      art: 'bulb',
      color: kSunny,
      lightText: false,
      questions: all.take(10).toList(),
    );
    _startQuiz(quick, quick: true);
  }

  void _goHome() {
    setState(() {
      _advanceToken++;
      _screen = _Screen.home;
      _category = null;
    });
  }

  void _goLevels() {
    setState(() {
      _advanceToken++;
      _screen = _quick ? _Screen.home : _Screen.levels;
    });
  }

  void _onAnswer(int i) {
    final QuizCategory? cat = _category;
    if (_answered || cat == null) return;
    final Question q = cat.questions[_index];
    final bool correct = i == q.correctIndex;
    Sfx.play(correct ? Sfx.good : Sfx.bad);
    setState(() {
      _answered = true;
      _selected = i;
      if (correct) {
        _score++;
        _totalStars++;
        if (!_quick) {
          _done.putIfAbsent(cat.name, () => <int>{}).add(_index);
        }
      }
      final List<String> lines = correct ? kPraise : kOops;
      _feedback = lines[_rng.nextInt(lines.length)];
    });
    final int token = ++_advanceToken;
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted || token != _advanceToken) return;
      setState(() {
        if (_index >= cat.questions.length - 1) {
          _screen = _Screen.result;
        } else {
          _index++;
          _selected = null;
          _answered = false;
          _feedback = '';
        }
      });
    });
  }

  String _resultMessage(double ratio) {
    if (ratio >= 0.9) return 'عبقري! أداء أسطوري 🏆';
    if (ratio >= 0.7) return 'ممتاز! قريب جداً من العلامة الكاملة 🌟';
    if (ratio >= 0.5) return 'جيد! تحتاج شوية تدريب 💪';
    if (ratio >= 0.3) return 'لا بأس.. حاول مرة تانية 👍';
    return 'ولا يهمك! جرّب تاني وهتتحسن 🎯';
  }

  String _resultEmoji(double ratio) {
    if (ratio >= 0.9) return '🏆';
    if (ratio >= 0.7) return '🌟';
    if (ratio >= 0.5) return '💪';
    if (ratio >= 0.3) return '👍';
    return '🎯';
  }

  @override
  Widget build(BuildContext context) {
    switch (_screen) {
      case _Screen.home:
        return _buildHome();
      case _Screen.levels:
        return _buildLevels();
      case _Screen.quiz:
        return _buildQuiz();
      case _Screen.result:
        return _buildResult();
    }
  }

  Widget _statChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: kSunny,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kInk, width: 2.5),
        boxShadow: const [
          BoxShadow(color: kInk, offset: Offset(0, 3), blurRadius: 0),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: kInk,
        ),
      ),
    );
  }

  // ======================= Home =======================
  Widget _buildHome() {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                children: [
                  _statChip('⭐ $_totalStars'),
                  const Spacer(),
                  DoodleIconButton(
                    icon: Sfx.enabled ? Icons.volume_up : Icons.volume_off,
                    onTap: () => setState(() => Sfx.enabled = !Sfx.enabled),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 190,
                height: 133,
                child: CustomPaint(painter: DoodlePainter('brain')),
              ),
              Transform.rotate(
                angle: -0.02,
                child: const Text(
                  'ويتريا',
                  style: TextStyle(
                    fontSize: 58,
                    fontWeight: FontWeight.w900,
                    color: kTeal,
                    shadows: [
                      Shadow(color: kInk, offset: Offset(4, 4), blurRadius: 0),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'فكّر.. العب.. اتحدّى',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 22),
              DoodleButton(
                color: kCoral,
                onTap: _startQuick,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('⚡', style: TextStyle(fontSize: 26)),
                    SizedBox(width: 10),
                    Text(
                      'تحدي سريع (10 أسئلة)',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'الأقسام',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.82,
                children: [
                  for (final QuizCategory cat in kCategories)
                    _categoryCard(cat),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _categoryCard(QuizCategory cat) {
    final Color fg = cat.lightText ? Colors.white : kInk;
    final int done = _done[cat.name]?.length ?? 0;
    return DoodleButton(
      color: cat.color,
      onTap: () {
        Sfx.play(Sfx.tap);
        setState(() {
          _category = cat;
          _screen = _Screen.levels;
        });
      },
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kInk, width: 2.5),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: DoodlePainter(cat.art),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            cat.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              color: fg,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$done / ${cat.questions.length} مستوى',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg.withOpacity(0.85),
            ),
          ),
        ],
      ),
    );
  }

  // ======================= Levels =======================
  Widget _buildLevels() {
    final QuizCategory cat = _category ?? kCategories.first;
    final Set<int> done = _done[cat.name] ?? <int>{};
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                  DoodleIconButton(icon: Icons.arrow_back, onTap: _goHome),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${cat.emoji} ${cat.name}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                  ),
                  _statChip('⭐ $_totalStars'),
                ],
              ),
              const SizedBox(height: 18),
              for (int d = 0; d < 3; d++) ...[
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10, top: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: kDiffColors[d],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: kInk, width: 2.5),
                    ),
                    child: Text(
                      kDiffNames[d],
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                  ),
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.start,
                  children: [
                    for (int i = 0; i < cat.questions.length; i++)
                      if (difficultyOf(i) == d)
                        _levelBubble(cat, i, done.contains(i)),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _levelBubble(QuizCategory cat, int i, bool done) {
    return GestureDetector(
      onTap: () => _startQuiz(cat, startAt: i),
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: done ? kGood : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: kInk, width: 3),
          boxShadow: const [
            BoxShadow(color: kInk, offset: Offset(0, 4), blurRadius: 0),
          ],
        ),
        alignment: Alignment.center,
        child: done
            ? const Icon(Icons.check, color: Colors.white, size: 28)
            : Text(
                '${i + 1}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
      ),
    );
  }

  // ======================= Quiz =======================
  Widget _buildQuiz() {
    final QuizCategory cat = _category ?? kCategories.first;
    final Question q = cat.questions[_index];
    final double progress = (_index + 1) / cat.questions.length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  DoodleIconButton(icon: Icons.arrow_back, onTap: _goLevels),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _quick
                          ? '⚡ سؤال ${_index + 1} من ${cat.questions.length}'
                          : 'مستوى ${_index + 1} · ${kDiffNames[difficultyOf(_index)]}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: kInk,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _statChip('⭐ $_score'),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: kInk, width: 2.5),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FractionallySizedBox(
                      widthFactor: progress,
                      child: Container(color: kTeal),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: kInk, width: 3),
                    boxShadow: const [
                      BoxShadow(color: kInk, offset: Offset(5, 5), blurRadius: 0),
                    ],
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: kCream,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: DoodlePainter(q.art),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        flex: 4,
                        child: Center(
                          child: SingleChildScrollView(
                            child: Text(
                              q.text,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: kInk,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (int i = 0; i < q.options.length; i++) ...[
                DoodleButton(
                  color: _answerColor(i, q),
                  onTap: _answered ? null : () => _onAnswer(i),
                  vertical: 11,
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _answerLetterBg(i, q),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _letters[i],
                          style: TextStyle(
                            color: _answerLetterFg(i, q),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          q.options[i],
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: _answerTextColor(i, q),
                          ),
                        ),
                      ),
                      if (_answered && i == q.correctIndex)
                        const Text('✅', style: TextStyle(fontSize: 20))
                      else if (_answered && i == _selected)
                        const Text('❌', style: TextStyle(fontSize: 20)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                height: 46,
                child: _answered
                    ? Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _selected == q.correctIndex ? kGood : kBad,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: kInk, width: 2.5),
                        ),
                        child: Text(
                          _feedback,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _answerColor(int i, Question q) {
    if (!_answered) return Colors.white;
    if (i == q.correctIndex) return kGood;
    if (i == _selected) return kBad;
    return Colors.white;
  }

  Color _answerTextColor(int i, Question q) {
    if (!_answered) return kInk;
    if (i == q.correctIndex || i == _selected) return Colors.white;
    return kInk;
  }

  Color _answerLetterBg(int i, Question q) {
    if (!_answered) return kInk;
    if (i == q.correctIndex || i == _selected) return Colors.white;
    return kInk;
  }

  Color _answerLetterFg(int i, Question q) {
    if (!_answered) return Colors.white;
    if (i == q.correctIndex) return kGood;
    if (i == _selected) return kBad;
    return Colors.white;
  }

  // ======================= Result =======================
  Widget _buildResult() {
    final QuizCategory cat = _category ?? kCategories.first;
    final int played = cat.questions.length - _startIndex;
    final double ratio = played == 0 ? 0 : _score / played;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: ratio >= 0.5 ? kTeal : kCoral,
                  shape: BoxShape.circle,
                  border: Border.all(color: kInk, width: 4),
                  boxShadow: const [
                    BoxShadow(color: kInk, offset: Offset(6, 6), blurRadius: 0),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  _resultEmoji(ratio),
                  style: const TextStyle(fontSize: 72),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                '$_score من $played',
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _resultMessage(ratio),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: kInk,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${cat.emoji} ${cat.name}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: kInk.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 36),
              DoodleButton(
                color: kTeal,
                onTap: () {
                  if (_quick) {
                    _startQuick();
                  } else {
                    _startQuiz(cat, startAt: _startIndex);
                  }
                },
                child: const Center(
                  child: Text(
                    'العب تاني 🔁',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (!_quick) ...[
                DoodleButton(
                  color: kSunny,
                  onTap: () => setState(() => _screen = _Screen.levels),
                  child: const Center(
                    child: Text(
                      'المستويات 🗺️',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: kInk,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              DoodleButton(
                color: Colors.white,
                onTap: _goHome,
                child: const Center(
                  child: Text(
                    'الرئيسية 🏠',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================= Doodle widgets =======================
class DoodleButton extends StatefulWidget {
  final Widget child;
  final Color color;
  final VoidCallback? onTap;
  final double radius;
  final double vertical;

  const DoodleButton({
    super.key,
    required this.child,
    required this.color,
    this.onTap,
    this.radius = 18,
    this.vertical = 16,
  });

  @override
  State<DoodleButton> createState() => _DoodleButtonState();
}

class _DoodleButtonState extends State<DoodleButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final bool enabled = widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      onTapDown: enabled ? (_) => setState(() => _down = true) : null,
      onTapUp: enabled ? (_) => setState(() => _down = false) : null,
      onTapCancel: enabled ? () => setState(() => _down = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(0, _down ? 5 : 0, 0),
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: widget.vertical, horizontal: 16),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: kInk, width: 3),
          boxShadow: [
            BoxShadow(
              color: kInk,
              offset: Offset(0, _down ? 0 : 5),
              blurRadius: 0,
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

class DoodleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const DoodleIconButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kInk, width: 2.5),
          boxShadow: const [
            BoxShadow(color: kInk, offset: Offset(0, 3), blurRadius: 0),
          ],
        ),
        child: Icon(icon, color: kInk, size: 22),
      ),
    );
  }
}

// ======================= Doodle illustrations (drawn in code, zero image files) =======================
Paint _fp(Color c) => Paint()
  ..color = c
  ..style = PaintingStyle.fill;

Paint _sp([double w = 3]) => Paint()
  ..color = kInk
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _rr(Canvas c, Rect r, Color col, [double rad = 8, double w = 3]) {
  final RRect rr = RRect.fromRectAndRadius(r, Radius.circular(rad));
  c.drawRRect(rr, _fp(col));
  c.drawRRect(rr, _sp(w));
}

void _ov(Canvas c, Rect r, Color col, [double w = 3]) {
  c.drawOval(r, _fp(col));
  c.drawOval(r, _sp(w));
}

void _ci(Canvas c, Offset o, double r, Color col, [double w = 3]) {
  c.drawCircle(o, r, _fp(col));
  c.drawCircle(o, r, _sp(w));
}

void _pg(Canvas c, List<Offset> pts, Color col, [bool close = true]) {
  final Path p = Path()..moveTo(pts[0].dx, pts[0].dy);
  for (int i = 1; i < pts.length; i++) {
    p.lineTo(pts[i].dx, pts[i].dy);
  }
  if (close) p.close();
  c.drawPath(p, _fp(col));
  c.drawPath(p, _sp());
}

void _ln(Canvas c, Offset a, Offset b, [double w = 3]) {
  c.drawLine(a, b, _sp(w));
}

void _path(Canvas c, Path p, Color col) {
  c.drawPath(p, _fp(col));
  c.drawPath(p, _sp());
}

void _txt(Canvas c, String s, Offset center, double size,
    [Color color = kInk]) {
  final TextPainter tp = TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w900,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
}

Path _starPath(Offset ctr, double r) {
  final Path p = Path();
  for (int i = 0; i < 10; i++) {
    final double rad = i.isEven ? r : r * 0.45;
    final double ang = -pi / 2 + i * pi / 5;
    final double x = ctr.dx + rad * cos(ang);
    final double y = ctr.dy + rad * sin(ang);
    if (i == 0) {
      p.moveTo(x, y);
    } else {
      p.lineTo(x, y);
    }
  }
  p.close();
  return p;
}

Path _heartPath(Offset ctr, double s) {
  final Path p = Path();
  p.moveTo(ctr.dx, ctr.dy + s * 0.9);
  p.cubicTo(ctr.dx - s * 1.8, ctr.dy - s * 0.2, ctr.dx - s * 0.9,
      ctr.dy - s * 1.4, ctr.dx, ctr.dy - s * 0.4);
  p.cubicTo(ctr.dx + s * 0.9, ctr.dy - s * 1.4, ctr.dx + s * 1.8,
      ctr.dy - s * 0.2, ctr.dx, ctr.dy + s * 0.9);
  p.close();
  return p;
}

Path _crescentPath(Offset ctr, double r) {
  final Path a = Path()..addOval(Rect.fromCircle(center: ctr, radius: r));
  final Path b = Path()
    ..addOval(Rect.fromCircle(
        center: ctr + Offset(r * 0.45, -r * 0.1), radius: r * 0.82));
  return Path.combine(PathOperation.difference, a, b);
}

void _dots(Canvas c, int n, double x, double y, double r, Color col,
    {int cols = 4, int crossed = 0}) {
  final double step = r * 2.5;
  for (int i = 0; i < n; i++) {
    final Offset o = Offset(x + (i % cols) * step, y + (i ~/ cols) * step);
    _ci(c, o, r, col, 2.2);
    if (i >= n - crossed) {
      _ln(c, o + Offset(-r, -r), o + Offset(r, r), 2.6);
      _ln(c, o + Offset(r, -r), o + Offset(-r, r), 2.6);
    }
  }
}

int _ai(List<String> a, int i, int d) =>
    i < a.length ? (int.tryParse(a[i]) ?? d) : d;

class DoodlePainter extends CustomPainter {
  final String art;
  const DoodlePainter(this.art);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final double s = min(size.width / 200, size.height / 140);
    canvas.save();
    canvas.translate((size.width - 200 * s) / 2, (size.height - 140 * s) / 2);
    canvas.scale(s, s);
    final List<String> parts = art.split(':');
    final List<String> args =
        parts.length > 1 ? parts[1].split(',') : <String>[];
    try {
      _draw(canvas, parts[0], args);
    } catch (_) {}
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant DoodlePainter old) => old.art != art;

  void _draw(Canvas c, String id, List<String> a) {
    switch (id) {
      // ---------------- riddles ----------------
      case 'hole':
        _rr(c, const Rect.fromLTWH(10, 85, 180, 50), kBrown, 6);
        _ov(c, const Rect.fromLTWH(55, 82, 90, 28), kInk);
        _pg(c, const [Offset(150, 30), Offset(160, 30), Offset(150, 85)], kGrey);
        _rr(c, const Rect.fromLTWH(140, 15, 30, 22), kGrey, 5);
        _ci(c, const Offset(30, 80), 12, kBrown);
        _ci(c, const Offset(172, 82), 10, kBrown);
        _txt(c, '؟', const Offset(100, 40), 36);
        break;
      case 'needle':
        _ln(c, const Offset(40, 115), const Offset(160, 25), 5);
        _ov(c, const Rect.fromLTWH(150, 15, 14, 24), kCream);
        final Path th = Path()
          ..moveTo(157, 27)
          ..cubicTo(190, 50, 120, 70, 150, 100)
          ..cubicTo(170, 120, 110, 125, 90, 120);
        c.drawPath(th, _sp(2.5)..color = kCoral);
        break;
      case 'comb':
        _rr(c, const Rect.fromLTWH(25, 40, 150, 30), kSunny, 8);
        for (int i = 0; i < 11; i++) {
          _ln(c, Offset(33.0 + i * 13.4, 70), Offset(33.0 + i * 13.4, 108), 3);
        }
        for (int i = 0; i < 3; i++) {
          final Path h = Path()
            ..moveTo(50.0 + i * 45, 12)
            ..quadraticBezierTo(70.0 + i * 45, 30, 50.0 + i * 45, 40);
          c.drawPath(h, _sp(3)..color = kBrown);
        }
        break;
      case 'sound':
        _ov(c, const Rect.fromLTWH(110, 25, 60, 90), kPink);
        c.drawArc(const Rect.fromLTWH(125, 50, 30, 40), 0, 4.5, false, _sp(2.5));
        for (int i = 0; i < 3; i++) {
          final double r = 18.0 + i * 16;
          c.drawArc(Rect.fromCircle(center: const Offset(85, 70), radius: r),
              2.4, 1.4, false, _sp(3.5)..color = kTeal);
        }
        _ci(c, const Offset(40, 70), 8, kSunny);
        break;
      case 'pencil':
        c.save();
        c.translate(100, 70);
        c.rotate(-0.6);
        _rr(c, const Rect.fromLTWH(-70, -14, 100, 28), kSunny, 4);
        _pg(c, const [Offset(30, -14), Offset(65, 0), Offset(30, 14)], kBrown);
        _rr(c, const Rect.fromLTWH(-90, -14, 20, 28), kPink, 6);
        _ln(c, const Offset(-70, -14), const Offset(-70, 14));
        c.restore();
        final Path sq = Path()
          ..moveTo(20, 125)
          ..quadraticBezierTo(45, 100, 70, 125)
          ..quadraticBezierTo(90, 140, 110, 120);
        c.drawPath(sq, _sp(2.5)..color = kTeal);
        break;
      case 'nail':
        _rr(c, const Rect.fromLTWH(10, 100, 180, 30), kBrown, 4);
        _rr(c, const Rect.fromLTWH(92, 25, 16, 6), kGrey, 2);
        _rr(c, const Rect.fromLTWH(96, 30, 8, 72), kGrey, 2);
        c.save();
        c.translate(135, 30);
        c.rotate(0.5);
        _rr(c, const Rect.fromLTWH(-8, -5, 16, 55), kBrown, 3);
        _rr(c, const Rect.fromLTWH(-30, -20, 60, 28), kGrey, 5);
        c.restore();
        break;
      case 'clock':
        _ci(c, const Offset(100, 70), 55, Colors.white);
        for (int i = 0; i < 12; i++) {
          final double an = i * pi / 6;
          _ln(c, Offset(100 + 44 * sin(an), 70 - 44 * cos(an)),
              Offset(100 + 50 * sin(an), 70 - 50 * cos(an)), 3);
        }
        _ln(c, const Offset(100, 70), const Offset(100, 35), 4);
        _ln(c, const Offset(100, 70), const Offset(125, 82), 4);
        _ci(c, const Offset(100, 70), 4, kInk);
        break;
      case 'shoe':
        _pg(c, const [
          Offset(30, 40), Offset(80, 40), Offset(90, 70), Offset(160, 80),
          Offset(175, 105), Offset(25, 105),
        ], kCoral);
        _rr(c, const Rect.fromLTWH(22, 102, 158, 14), kInk, 5);
        _ln(c, const Offset(82, 52), const Offset(100, 56), 2.5);
        _ln(c, const Offset(86, 62), const Offset(106, 66), 2.5);
        break;
      case 'door':
        _rr(c, const Rect.fromLTWH(55, 10, 90, 120), kBrown, 10);
        _rr(c, const Rect.fromLTWH(68, 24, 64, 40), const Color(0xFFD9A77B), 6);
        _rr(c, const Rect.fromLTWH(68, 74, 64, 44), const Color(0xFFD9A77B), 6);
        _ci(c, const Offset(132, 75), 6, kSunny);
        break;
      case 'calendar':
        _rr(c, const Rect.fromLTWH(40, 15, 120, 115), Colors.white, 10);
        _rr(c, const Rect.fromLTWH(40, 15, 120, 28), kCoral, 10);
        _ci(c, const Offset(70, 15), 5, kInk);
        _ci(c, const Offset(130, 15), 5, kInk);
        for (int r = 0; r < 3; r++) {
          for (int k = 0; k < 5; k++) {
            c.drawCircle(Offset(60.0 + k * 20, 62.0 + r * 20), 3, _fp(kGrey));
          }
        }
        _txt(c, '28', const Offset(100, 105), 20);
        break;
      case 'mountain':
        _pg(c, const [Offset(5, 130), Offset(70, 30), Offset(135, 130)], kGrey);
        _pg(c, const [Offset(80, 130), Offset(135, 55), Offset(195, 130)],
            const Color(0xFFB9B2A4));
        _pg(c, const [Offset(52, 58), Offset(70, 30), Offset(88, 58),
          Offset(76, 52), Offset(70, 60), Offset(62, 52)], Colors.white);
        _ln(c, const Offset(70, 30), const Offset(70, 12), 2.5);
        _pg(c, const [Offset(70, 12), Offset(90, 18), Offset(70, 24)], kCoral);
        break;
      case 'road':
        _pg(c, const [Offset(90, 20), Offset(110, 20), Offset(185, 130),
          Offset(15, 130)], kGrey);
        for (int i = 0; i < 4; i++) {
          final double y = 35.0 + i * 24;
          _ln(c, Offset(100, y), Offset(100, y + 10), 3.5);
        }
        _txt(c, '؟', const Offset(100, 10), 24);
        break;
      case 'candle':
        _rr(c, const Rect.fromLTWH(78, 55, 44, 75), Colors.white, 6);
        _ln(c, const Offset(100, 55), const Offset(100, 42), 3);
        final Path fl = Path()
          ..moveTo(100, 12)
          ..quadraticBezierTo(122, 30, 100, 42)
          ..quadraticBezierTo(78, 30, 100, 12);
        _path(c, fl, kSunny);
        _ov(c, const Rect.fromLTWH(82, 68, 10, 22), kSky, 2);
        break;
      case 'phone':
        _rr(c, const Rect.fromLTWH(70, 12, 60, 116), kInk, 12);
        _rr(c, const Rect.fromLTWH(77, 24, 46, 84), kSky, 4, 2);
        _ci(c, const Offset(100, 118), 4, kGrey, 2);
        for (int i = 0; i < 2; i++) {
          c.drawArc(Rect.fromCircle(center: const Offset(140, 40), radius: 14.0 + i * 12),
              -0.9, 1.8, false, _sp(3)..color = kTeal);
        }
        break;
      case 'nametag':
        _rr(c, const Rect.fromLTWH(30, 30, 140, 80), kSunny, 12);
        _ci(c, const Offset(100, 38), 5, Colors.white, 2.5);
        _rr(c, const Rect.fromLTWH(50, 55, 100, 40), Colors.white, 6, 2.5);
        _ln(c, const Offset(62, 75), const Offset(138, 75), 3);
        _ln(c, const Offset(70, 85), const Offset(125, 85), 2.5);
        _ln(c, const Offset(100, 38), const Offset(100, 8), 2.5);
        break;
      case 'photo':
        _rr(c, const Rect.fromLTWH(40, 15, 120, 110), kBrown, 6);
        _rr(c, const Rect.fromLTWH(52, 27, 96, 86), kSky, 3, 2);
        _ci(c, const Offset(100, 55), 14, kSunny, 2.5);
        _pg(c, const [Offset(70, 113), Offset(100, 72), Offset(130, 113)],
            kTeal);
        _txt(c, '؟', const Offset(150, 20), 30);
        break;
      case 'stairs':
        _pg(c, const [
          Offset(20, 125), Offset(20, 100), Offset(60, 100), Offset(60, 75),
          Offset(100, 75), Offset(100, 50), Offset(140, 50), Offset(140, 25),
          Offset(180, 25), Offset(180, 125),
        ], kGrey);
        _ci(c, const Offset(75, 55), 8, kCoral, 2.5);
        _ln(c, const Offset(75, 63), const Offset(75, 75), 3);
        break;
      case 'apples':
        final int n = _ai(a, 0, 3);
        _dots(c, n, 60, 60, 16, kBad, cols: 3);
        _ln(c, const Offset(50, 125), const Offset(150, 125), 3);
        break;
      case 'pills':
        for (int i = 0; i < 3; i++) {
          c.save();
          c.translate(45.0 + i * 45, 50);
          c.rotate(0.5 + i * 0.3);
          _rr(c, const Rect.fromLTWH(-10, -22, 20, 44), kCoral, 10);
          _rr(c, const Rect.fromLTWH(-10, -22, 20, 22), Colors.white, 10);
          c.restore();
        }
        _ci(c, const Offset(100, 105), 22, Colors.white);
        _ln(c, const Offset(100, 105), const Offset(100, 90), 3);
        _ln(c, const Offset(100, 105), const Offset(112, 108), 3);
        break;
      // ---------------- general knowledge ----------------
      case 'pyramid':
        _ci(c, const Offset(160, 30), 16, kSunny);
        _pg(c, const [Offset(10, 120), Offset(80, 25), Offset(150, 120)],
            const Color(0xFFE9C77B));
        _pg(c, const [Offset(80, 25), Offset(150, 120), Offset(110, 120)],
            const Color(0xFFD9AE55));
        _pg(c, const [Offset(120, 120), Offset(160, 70), Offset(195, 120)],
            const Color(0xFFE9C77B));
        _rr(c, const Rect.fromLTWH(0, 118, 200, 20), kSunny, 2);
        break;
      case 'fuji':
        _ci(c, const Offset(100, 38), 26, kBad);
        _pg(c, const [Offset(10, 125), Offset(100, 45), Offset(190, 125)],
            kSky);
        _pg(c, const [Offset(70, 72), Offset(100, 45), Offset(130, 72),
          Offset(115, 68), Offset(100, 78), Offset(85, 68)], Colors.white);
        _rr(c, const Rect.fromLTWH(0, 122, 200, 18), kGood, 2);
        break;
      case 'globe':
        _ci(c, const Offset(100, 70), 55, kSky);
        _path(c, Path()
          ..moveTo(70, 40)
          ..quadraticBezierTo(95, 30, 105, 50)
          ..quadraticBezierTo(90, 70, 75, 62)
          ..close(), kGood);
        _path(c, Path()
          ..moveTo(110, 75)
          ..quadraticBezierTo(140, 65, 145, 90)
          ..quadraticBezierTo(125, 115, 112, 100)
          ..close(), kGood);
        c.drawOval(const Rect.fromLTWH(70, 15, 60, 110), _sp(2));
        _ln(c, const Offset(45, 70), const Offset(155, 70), 2);
        break;
      case 'rainbow':
        const List<Color> cols = [
          Color(0xFFE8554E), Color(0xFFFF9B54), Color(0xFFFFD166),
          Color(0xFF4CB56B), Color(0xFF2EB8A6), Color(0xFF5B8DEF),
          Color(0xFFA78BDA),
        ];
        for (int i = 0; i < 7; i++) {
          c.drawArc(
              Rect.fromCircle(center: const Offset(100, 120), radius: 90.0 - i * 9),
              pi, pi, false, _sp(9)..color = cols[i]);
        }
        _ov(c, const Rect.fromLTWH(5, 105, 50, 28), Colors.white);
        _ov(c, const Rect.fromLTWH(145, 105, 50, 28), Colors.white);
        break;
      case 'ball':
        _rr(c, const Rect.fromLTWH(0, 112, 200, 28), kGood, 2);
        _ci(c, const Offset(100, 68), 48, Colors.white);
        _pg(c, const [Offset(100, 50), Offset(117, 62), Offset(110, 82),
          Offset(90, 82), Offset(83, 62)], kInk);
        _ln(c, const Offset(100, 50), const Offset(100, 24), 2.5);
        _ln(c, const Offset(117, 62), const Offset(142, 55), 2.5);
        _ln(c, const Offset(83, 62), const Offset(58, 55), 2.5);
        _ln(c, const Offset(110, 82), const Offset(125, 105), 2.5);
        _ln(c, const Offset(90, 82), const Offset(75, 105), 2.5);
        break;
      case 'planet':
      case 'mars':
        final bool red = id == 'mars';
        _ci(c, const Offset(100, 70), 52, red ? kBad : const Color(0xFFF2B26B));
        if (red) {
          _ci(c, const Offset(80, 55), 8, const Color(0xFFC53F38), 2);
          _ci(c, const Offset(115, 85), 11, const Color(0xFFC53F38), 2);
          _ci(c, const Offset(122, 52), 5, const Color(0xFFC53F38), 2);
        } else {
          c.drawArc(Rect.fromCircle(center: const Offset(100, 70), radius: 40),
              0.5, 2.1, false, _sp(5)..color = const Color(0xFFD38B45));
          c.drawArc(Rect.fromCircle(center: const Offset(100, 70), radius: 28),
              0.3, 2.5, false, _sp(5)..color = const Color(0xFFD38B45));
          _ov(c, const Rect.fromLTWH(110, 75, 24, 14), kBad, 2.5);
        }
        _ci(c, const Offset(24, 25), 5, kSunny, 2);
        _ci(c, const Offset(176, 115), 4, kSunny, 2);
        break;
      case 'waves':
        _rr(c, const Rect.fromLTWH(0, 55, 200, 85), kSky, 4);
        for (int r = 0; r < 3; r++) {
          final Path w = Path()..moveTo(0, 75.0 + r * 25);
          for (int k = 0; k < 5; k++) {
            w.quadraticBezierTo(20.0 + k * 40, 62.0 + r * 25, 40.0 + k * 40,
                75.0 + r * 25);
          }
          c.drawPath(w, _sp(3));
        }
        _pg(c, const [Offset(100, 10), Offset(100, 55), Offset(135, 55)],
            Colors.white);
        _ln(c, const Offset(100, 8), const Offset(100, 60), 3);
        _pg(c, const [Offset(85, 55), Offset(115, 55), Offset(108, 66), Offset(92, 66)], kCoral);
        break;
      case 'river':
        _rr(c, const Rect.fromLTWH(0, 0, 200, 140), const Color(0xFFBFE3A8), 4, 0);
        final Path rv = Path()
          ..moveTo(30, 0)
          ..cubicTo(90, 40, 20, 80, 80, 110)
          ..cubicTo(120, 130, 160, 120, 180, 140);
        c.drawPath(rv, _sp(26)..color = kSky);
        c.drawPath(rv, _sp(2.5)..color = Colors.white);
        _pg(c, const [Offset(140, 40), Offset(155, 15), Offset(170, 40)], kGood);
        _ln(c, const Offset(155, 40), const Offset(155, 52), 3);
        break;
      case 'paw':
        _ov(c, const Rect.fromLTWH(65, 65, 70, 58), kBrown);
        _ov(c, const Rect.fromLTWH(30, 50, 28, 36), kBrown);
        _ov(c, const Rect.fromLTWH(62, 18, 28, 38), kBrown);
        _ov(c, const Rect.fromLTWH(110, 18, 28, 38), kBrown);
        _ov(c, const Rect.fromLTWH(142, 50, 28, 36), kBrown);
        _ln(c, const Offset(6, 40), const Offset(24, 40), 3);
        _ln(c, const Offset(0, 60), const Offset(20, 60), 3);
        break;
      case 'flag':
        _ln(c, const Offset(60, 15), const Offset(60, 130), 5);
        _pg(c, const [Offset(60, 20), Offset(150, 20), Offset(135, 45),
          Offset(150, 70), Offset(60, 70)], kBad);
        _ci(c, const Offset(95, 45), 12, Colors.white, 2.5);
        _ci(c, const Offset(60, 132), 7, kInk);
        break;
      case 'thermo':
        _rr(c, const Rect.fromLTWH(88, 10, 24, 90), Colors.white, 12);
        _ci(c, const Offset(100, 108), 20, kGrey);
        _rr(c, const Rect.fromLTWH(95, 45, 10, 62), kGrey, 4, 2);
        for (int i = 0; i < 5; i++) {
          _ln(c, Offset(118, 25.0 + i * 14), Offset(130, 25.0 + i * 14), 2.5);
        }
        break;
      case 'bone':
        c.save();
        c.translate(100, 70);
        c.rotate(-0.5);
        _rr(c, const Rect.fromLTWH(-60, -9, 120, 18), Colors.white, 6);
        for (final Offset o in const [
          Offset(-64, -10), Offset(-64, 10), Offset(64, -10), Offset(64, 10),
        ]) {
          _ci(c, o, 12, Colors.white);
        }
        _rr(c, const Rect.fromLTWH(-52, -6, 104, 12), Colors.white, 5, 0);
        c.restore();
        break;
      case 'leaf':
        _path(c, Path()
          ..moveTo(40, 110)
          ..cubicTo(30, 30, 120, 10, 170, 30)
          ..cubicTo(170, 90, 110, 130, 40, 110), kGood);
        _ln(c, const Offset(40, 110), const Offset(140, 50), 3);
        _ci(c, const Offset(150, 100), 22, Colors.white, 2.5);
        _txt(c, 'CO₂', const Offset(150, 100), 14);
        break;
      case 'frame':
        _rr(c, const Rect.fromLTWH(40, 8, 120, 124), kSunny, 6, 4);
        _rr(c, const Rect.fromLTWH(52, 20, 96, 100), const Color(0xFFE9D9B5), 3, 2);
        _ci(c, const Offset(100, 58), 20, const Color(0xFFE6B995));
        _path(c, Path()
          ..moveTo(62, 120)
          ..quadraticBezierTo(100, 70, 138, 120)
          ..close(), kBrown);
        break;
      case 'dunes':
        _ci(c, const Offset(150, 35), 22, kSunny);
        _path(c, Path()
          ..moveTo(0, 120)
          ..quadraticBezierTo(50, 55, 105, 100)
          ..quadraticBezierTo(150, 70, 200, 115)
          ..lineTo(200, 140)
          ..lineTo(0, 140)
          ..close(), const Color(0xFFE9C77B));
        _path(c, Path()
          ..moveTo(0, 135)
          ..quadraticBezierTo(60, 95, 120, 130)
          ..lineTo(200, 140)
          ..lineTo(0, 140)
          ..close(), const Color(0xFFD9AE55));
        break;
      case 'gold':
        _pg(c, const [Offset(40, 110), Offset(65, 55), Offset(135, 55),
          Offset(160, 110)], kSunny);
        _pg(c, const [Offset(65, 55), Offset(135, 55), Offset(120, 40),
          Offset(80, 40)], const Color(0xFFFFE9A8));
        _txt(c, 'Au', const Offset(100, 85), 24);
        _starPaint(c, const Offset(170, 30), 10);
        _starPaint(c, const Offset(30, 35), 8);
        break;
      case 'speech':
        _rr(c, const Rect.fromLTWH(15, 15, 110, 55), kTeal, 16);
        _pg(c, const [Offset(40, 70), Offset(35, 90), Offset(60, 70)], kTeal);
        _rr(c, const Rect.fromLTWH(75, 70, 110, 55), kSunny, 16);
        _pg(c, const [Offset(160, 125), Offset(168, 135), Offset(150, 125)], kSunny);
        for (int i = 0; i < 3; i++) {
          _ci(c, Offset(45.0 + i * 22, 42), 4, Colors.white, 2);
          _ci(c, Offset(110.0 + i * 22, 97), 4, kInk, 2);
        }
        break;
      case 'orbit':
        _ci(c, const Offset(100, 70), 14, kSunny);
        for (int i = 0; i < 8; i++) {
          final double rx = 22.0 + i * 10;
          final double ry = 14.0 + i * 7;
          c.drawOval(Rect.fromCenter(center: const Offset(100, 70), width: rx * 2, height: ry * 2),
              _sp(1.2)..color = kGrey);
          final double an = i * 0.9 + 0.5;
          _ci(c, Offset(100 + rx * cos(an), 70 + ry * sin(an)), 4.5,
              i.isEven ? kCoral : kTeal, 2);
        }
        break;
      // ---------------- math ----------------
      case 'plus':
        final int n1 = _ai(a, 0, 3);
        final int n2 = _ai(a, 1, 3);
        _dots(c, n1, 18, 40, 9, kBad, cols: 3);
        _txt(c, '+', const Offset(100, 70), 34, kCoral);
        _dots(c, n2, 122, 40, 9, kTeal, cols: 3);
        break;
      case 'minus':
        final int m1 = _ai(a, 0, 5);
        final int m2 = _ai(a, 1, 2);
        _dots(c, m1, 38, 40, 12, kBad, cols: 5, crossed: m2);
        break;
      case 'times':
        final int cols2 = _ai(a, 0, 3);
        final int rows2 = _ai(a, 1, 3);
        final double cell = min(180.0 / cols2, 120.0 / rows2);
        final double ox = (200 - cell * cols2) / 2;
        final double oy = (140 - cell * rows2) / 2;
        for (int r = 0; r < rows2; r++) {
          for (int k = 0; k < cols2; k++) {
            _rr(c, Rect.fromLTWH(ox + k * cell + 1.5, oy + r * cell + 1.5,
                cell - 3, cell - 3), (r + k).isEven ? kTeal : kSky, 3, 1.8);
          }
        }
        break;
      case 'divide':
        final int tot = _ai(a, 0, 8);
        final int grp = _ai(a, 1, 2);
        final int per = tot ~/ max(grp, 1);
        final double bw = 180.0 / grp;
        for (int g = 0; g < grp; g++) {
          _rr(c, Rect.fromLTWH(10 + g * bw + 3, 25, bw - 6, 90), Colors.white, 8);
          _dots(c, per, 10 + g * bw + bw * 0.25, 45, 6, kSunny, cols: 2);
        }
        break;
      case 'pie':
        final int num = _ai(a, 0, 1);
        final int den = _ai(a, 1, 2);
        _ci(c, const Offset(100, 70), 55, Colors.white);
        const Rect pr = Rect.fromLTWH(45, 15, 110, 110);
        final double sw = 2 * pi / den;
        c.drawArc(pr, -pi / 2, sw * num, true, _fp(kCoral));
        for (int i = 0; i < den; i++) {
          final double an = -pi / 2 + i * sw;
          _ln(c, const Offset(100, 70),
              Offset(100 + 55 * cos(an), 70 + 55 * sin(an)), 2.5);
        }
        c.drawCircle(const Offset(100, 70), 55, _sp());
        break;
      case 'numline':
        final int at = _ai(a, 0, 5);
        final int mx = _ai(a, 1, 10);
        _ln(c, const Offset(15, 85), const Offset(185, 85), 4);
        for (int i = 0; i <= 10; i++) {
          _ln(c, Offset(20.0 + i * 16, 78), Offset(20.0 + i * 16, 92), 2.5);
        }
        final double px = 20 + 160.0 * at / mx;
        _ci(c, Offset(px, 55), 14, kCoral);
        _pg(c, [Offset(px - 6, 66), Offset(px + 6, 66), Offset(px, 80)], kCoral);
        _txt(c, '؟', Offset(px, 55), 16, Colors.white);
        break;
      case 'square':
        final int sd = _ai(a, 0, 4);
        final double cl = 110.0 / sd;
        for (int r = 0; r < sd; r++) {
          for (int k = 0; k < sd; k++) {
            _rr(c, Rect.fromLTWH(45 + k * cl + 1, 15 + r * cl + 1, cl - 2, cl - 2),
                kSunny, 2, 1.8);
          }
        }
        _txt(c, '$sd', Offset(30, 70), 20);
        _txt(c, '$sd', const Offset(100, 133), 20);
        break;
      case 'triangle':
        _pg(c, const [Offset(100, 15), Offset(185, 120), Offset(15, 120)], kSky);
        c.drawArc(Rect.fromCircle(center: const Offset(100, 15), radius: 22), 1.1, 0.9, false, _sp(3)..color = kCoral);
        c.drawArc(Rect.fromCircle(center: const Offset(185, 120), radius: 22), 3.14 , 0.85, false, _sp(3)..color = kGood);
        c.drawArc(Rect.fromCircle(center: const Offset(15, 120), radius: 22), -0.9, 0.9, false, _sp(3)..color = kPurple);
        _txt(c, '؟', const Offset(100, 78), 28);
        break;
      case 'percent':
        _ci(c, const Offset(60, 70), 42, kSunny);
        _txt(c, '%', const Offset(60, 70), 52);
        _rr(c, const Rect.fromLTWH(115, 30, 70, 80), kGood, 8);
        _ci(c, const Offset(150, 70), 16, kSunny, 2.5);
        break;
      case 'calc':
        _rr(c, const Rect.fromLTWH(55, 8, 90, 124), kPurple, 12);
        _rr(c, const Rect.fromLTWH(64, 18, 72, 28), Colors.white, 5, 2.5);
        for (int r = 0; r < 4; r++) {
          for (int k = 0; k < 3; k++) {
            _rr(c, Rect.fromLTWH(65.0 + k * 24, 55.0 + r * 18, 18, 13),
                k == 2 ? kSunny : Colors.white, 4, 2);
          }
        }
        _txt(c, '؟', const Offset(120, 32), 18);
        break;
      case 'rect':
        final int w1 = _ai(a, 0, 4);
        final int h1 = _ai(a, 1, 3);
        final double u = min(140.0 / w1, 90.0 / h1);
        final double rw = u * w1;
        final double rh = u * h1;
        final double rx0 = (200 - rw) / 2;
        final double ry0 = (140 - rh) / 2;
        _rr(c, Rect.fromLTWH(rx0, ry0, rw, rh), kSky, 3);
        for (int i = 1; i < w1; i++) {
          _ln(c, Offset(rx0 + i * u, ry0), Offset(rx0 + i * u, ry0 + rh), 1.2);
        }
        for (int i = 1; i < h1; i++) {
          _ln(c, Offset(rx0, ry0 + i * u), Offset(rx0 + rw, ry0 + i * u), 1.2);
        }
        _txt(c, '$w1', Offset(100, ry0 - 10), 18);
        _txt(c, '$h1', Offset(rx0 - 14, 70), 18);
        break;
      case 'sqrt':
        final Path sr = Path()
          ..moveTo(35, 75)
          ..lineTo(50, 70)
          ..lineTo(68, 115)
          ..lineTo(92, 20)
          ..lineTo(170, 20);
        c.drawPath(sr, _sp(6)..color = kTeal);
        _txt(c, '؟', const Offset(130, 60), 38);
        break;
      case 'coins':
        for (int s = 0; s < 4; s++) {
          for (int i = 0; i < 4; i++) {
            _ov(c, Rect.fromLTWH(20.0 + s * 42, 100.0 - i * 14, 36, 16),
                kSunny, 2.5);
          }
        }
        _txt(c, '25', const Offset(100, 20), 22);
        break;
      case 'car':
        _rr(c, const Rect.fromLTWH(35, 60, 130, 35), kCoral, 10);
        _pg(c, const [Offset(60, 60), Offset(80, 35), Offset(125, 35),
          Offset(145, 60)], kCoral);
        _pg(c, const [Offset(70, 58), Offset(85, 40), Offset(100, 40), Offset(100, 58)], kSky);
        _pg(c, const [Offset(106, 58), Offset(106, 40), Offset(122, 40), Offset(136, 58)], kSky);
        _ci(c, const Offset(65, 98), 14, kInk);
        _ci(c, const Offset(135, 98), 14, kInk);
        _ci(c, const Offset(65, 98), 5, kGrey, 2);
        _ci(c, const Offset(135, 98), 5, kGrey, 2);
        _ln(c, const Offset(5, 65), const Offset(25, 65), 3);
        _ln(c, const Offset(0, 80), const Offset(22, 80), 3);
        _txt(c, '60', const Offset(100, 125), 18);
        break;
      // ---------------- islamic ----------------
      case 'pillars':
        _pg(c, const [Offset(15, 40), Offset(100, 8), Offset(185, 40)], kSunny);
        for (int i = 0; i < 5; i++) {
          _rr(c, Rect.fromLTWH(25.0 + i * 32, 42, 18, 75), Colors.white, 3);
        }
        _rr(c, const Rect.fromLTWH(10, 117, 180, 16), kSunny, 3);
        break;
      case 'quran':
        _path(c, Path()
          ..moveTo(100, 40)
          ..quadraticBezierTo(60, 25, 20, 38)
          ..lineTo(20, 115)
          ..quadraticBezierTo(60, 102, 100, 118)
          ..close(), kGood);
        _path(c, Path()
          ..moveTo(100, 40)
          ..quadraticBezierTo(140, 25, 180, 38)
          ..lineTo(180, 115)
          ..quadraticBezierTo(140, 102, 100, 118)
          ..close(), kGood);
        c.drawPath(_starPath(const Offset(60, 75), 16), _fp(kSunny));
        c.drawPath(_starPath(const Offset(60, 75), 16), _sp(2.5));
        c.drawPath(_starPath(const Offset(140, 75), 16), _fp(kSunny));
        c.drawPath(_starPath(const Offset(140, 75), 16), _sp(2.5));
        break;
      case 'minaret':
        _rr(c, const Rect.fromLTWH(80, 45, 40, 85), Colors.white, 4);
        _path(c, Path()
          ..moveTo(75, 45)
          ..quadraticBezierTo(100, 0, 125, 45)
          ..close(), kTeal);
        _ln(c, const Offset(100, 12), const Offset(100, 2), 3);
        _rr(c, const Rect.fromLTWH(70, 62, 60, 8), kSunny, 3);
        _rr(c, const Rect.fromLTWH(93, 85, 14, 24), kInk, 6);
        _path(c, Path()
          ..moveTo(140, 130)
          ..quadraticBezierTo(165, 80, 190, 130)
          ..close(), kSunny);
        break;
      case 'rug':
        _rr(c, const Rect.fromLTWH(35, 12, 130, 116), kCoral, 10);
        _rr(c, const Rect.fromLTWH(47, 24, 106, 92), kSunny, 6, 2);
        _path(c, Path()
          ..moveTo(75, 100)
          ..lineTo(75, 62)
          ..quadraticBezierTo(100, 25, 125, 62)
          ..lineTo(125, 100)
          ..close(), kTeal);
        for (int i = 0; i < 6; i++) {
          _ln(c, Offset(45.0 + i * 22, 128), Offset(45.0 + i * 22, 137), 2.5);
        }
        break;
      case 'kaaba':
        _pg(c, const [Offset(45, 45), Offset(125, 45), Offset(125, 125),
          Offset(45, 125)], kInk);
        _pg(c, const [Offset(125, 45), Offset(165, 30), Offset(165, 110),
          Offset(125, 125)], const Color(0xFF4A443E));
        _pg(c, const [Offset(45, 45), Offset(125, 45), Offset(165, 30),
          Offset(85, 30)], const Color(0xFF4A443E));
        _rr(c, const Rect.fromLTWH(45, 62, 80, 10), kSunny, 2, 2);
        _rr(c, const Rect.fromLTWH(60, 85, 20, 40), kSunny, 3, 2);
        break;
      case 'crescent':
        _ci(c, const Offset(100, 70), 58, const Color(0xFF3B6EA5), 0);
        c.drawPath(_crescentPath(const Offset(95, 70), 42), _fp(kSunny));
        c.drawPath(_crescentPath(const Offset(95, 70), 42), _sp());
        _starPaint(c, const Offset(138, 62), 13);
        break;
      case 'gate':
        _rr(c, const Rect.fromLTWH(30, 20, 140, 110), const Color(0xFFE9C77B), 8);
        _path(c, Path()
          ..moveTo(55, 130)
          ..lineTo(55, 70)
          ..quadraticBezierTo(100, 5, 145, 70)
          ..lineTo(145, 130)
          ..close(), kGood);
        _ln(c, const Offset(100, 30), const Offset(100, 130), 3);
        _ci(c, const Offset(92, 85), 4, kSunny, 2);
        _ci(c, const Offset(108, 85), 4, kSunny, 2);
        _txt(c, '8', const Offset(165, 12), 16);
        break;
      case 'cave':
        _rr(c, const Rect.fromLTWH(0, 0, 200, 140), const Color(0xFF2B3A67), 4, 0);
        _starPaint(c, const Offset(30, 25), 9);
        _starPaint(c, const Offset(165, 30), 7);
        _path(c, Path()
          ..moveTo(0, 140)
          ..lineTo(0, 90)
          ..quadraticBezierTo(100, -20, 200, 90)
          ..lineTo(200, 140)
          ..close(), const Color(0xFF8B7355));
        _path(c, Path()
          ..moveTo(70, 140)
          ..lineTo(70, 105)
          ..quadraticBezierTo(100, 60, 130, 105)
          ..lineTo(130, 140)
          ..close(), kInk);
        _ci(c, const Offset(100, 115), 6, kSunny, 2);
        break;
      case 'stars':
        _starPaint(c, const Offset(100, 40), 30);
        _starPaint(c, const Offset(45, 95), 20);
        _starPaint(c, const Offset(155, 95), 20);
        _starPaint(c, const Offset(30, 30), 9);
        _starPaint(c, const Offset(175, 28), 11);
        _starPaint(c, const Offset(100, 120), 10);
        break;
      case 'whale':
        _path(c, Path()
          ..moveTo(20, 85)
          ..quadraticBezierTo(40, 25, 110, 40)
          ..quadraticBezierTo(165, 50, 165, 90)
          ..quadraticBezierTo(90, 125, 20, 85)
          ..close(), kSky);
        _path(c, Path()
          ..moveTo(160, 80)
          ..quadraticBezierTo(185, 60, 192, 40)
          ..quadraticBezierTo(182, 78, 195, 100)
          ..quadraticBezierTo(170, 98, 158, 92)
          ..close(), kSky);
        _ci(c, const Offset(55, 68), 4, kInk);
        c.drawArc(Rect.fromCircle(center: const Offset(50, 80), radius: 20), 0.3, 1.2, false, _sp(2.5));
        _ln(c, const Offset(80, 38), const Offset(80, 15), 2.5);
        _ln(c, const Offset(80, 15), const Offset(68, 6), 2.5);
        _ln(c, const Offset(80, 15), const Offset(92, 6), 2.5);
        _rr(c, const Rect.fromLTWH(0, 118, 200, 22), kTeal, 2);
        break;
      case 'ark':
        _rr(c, const Rect.fromLTWH(60, 50, 80, 35), kBrown, 4);
        _rr(c, const Rect.fromLTWH(85, 28, 30, 24), const Color(0xFFD9A77B), 4);
        _path(c, Path()
          ..moveTo(15, 80)
          ..lineTo(185, 80)
          ..quadraticBezierTo(165, 120, 135, 120)
          ..lineTo(65, 120)
          ..quadraticBezierTo(35, 120, 15, 80)
          ..close(), kBrown);
        for (int i = 0; i < 3; i++) {
          _ci(c, Offset(75.0 + i * 25, 68), 5, Colors.white, 2);
        }
        for (int i = 0; i < 6; i++) {
          _ln(c, Offset(15.0 + i * 35, 10), Offset(8.0 + i * 35, 28), 2.5);
        }
        _ln(c, const Offset(0, 125), const Offset(200, 125), 3);
        break;
      case 'night':
        _rr(c, const Rect.fromLTWH(0, 0, 200, 140), const Color(0xFF2B3A67), 4, 0);
        c.drawPath(_crescentPath(const Offset(60, 50), 34), _fp(kSunny));
        c.drawPath(_crescentPath(const Offset(60, 50), 34), _sp());
        _starPaint(c, const Offset(130, 35), 12);
        _starPaint(c, const Offset(165, 75), 9);
        _starPaint(c, const Offset(110, 85), 8);
        _starPaint(c, const Offset(30, 105), 7);
        _path(c, Path()
          ..moveTo(0, 140)
          ..lineTo(0, 118)
          ..quadraticBezierTo(60, 100, 120, 125)
          ..quadraticBezierTo(160, 112, 200, 120)
          ..lineTo(200, 140)
          ..close(), kInk);
        break;
      case 'heart':
        c.drawPath(_heartPath(const Offset(100, 62), 38), _fp(kBad));
        c.drawPath(_heartPath(const Offset(100, 62), 38), _sp());
        _starPaint(c, const Offset(100, 62), 14);
        break;
      case 'fire':
        _path(c, Path()
          ..moveTo(100, 8)
          ..cubicTo(150, 50, 165, 90, 130, 125)
          ..cubicTo(110, 140, 90, 140, 70, 125)
          ..cubicTo(35, 95, 55, 55, 100, 8)
          ..close(), kCoral);
        _path(c, Path()
          ..moveTo(100, 55)
          ..cubicTo(130, 85, 135, 105, 118, 122)
          ..cubicTo(108, 130, 92, 130, 82, 122)
          ..cubicTo(65, 105, 75, 85, 100, 55)
          ..close(), kSunny);
        break;
      case 'hand5':
        _rr(c, const Rect.fromLTWH(60, 70, 80, 60), kPink, 14);
        for (int i = 0; i < 4; i++) {
          _rr(c, Rect.fromLTWH(60.0 + i * 20, 20.0 + (i == 0 || i == 3 ? 12 : 0), 17,
              60), kPink, 8);
        }
        c.save();
        c.translate(60, 100);
        c.rotate(-0.9);
        _rr(c, const Rect.fromLTWH(-45, -9, 55, 18), kPink, 9);
        c.restore();
        break;
      case 'scroll':
        _rr(c, const Rect.fromLTWH(45, 20, 110, 100), const Color(0xFFF2E3BF), 4);
        _ov(c, const Rect.fromLTWH(35, 12, 130, 18), kBrown);
        _ov(c, const Rect.fromLTWH(35, 110, 130, 18), kBrown);
        for (int i = 0; i < 4; i++) {
          _ln(c, Offset(62, 45.0 + i * 16), Offset(138, 45.0 + i * 16), 2.5);
        }
        break;
      // ---------------- misc / icons ----------------
      case 'bulb':
        _ci(c, const Offset(100, 60), 40, kSunny);
        _rr(c, const Rect.fromLTWH(82, 98, 36, 22), kGrey, 5);
        _ln(c, const Offset(86, 108), const Offset(114, 108), 2.5);
        _ln(c, const Offset(100, 8), const Offset(100, -2), 3);
        _ln(c, const Offset(50, 25), const Offset(42, 17), 3);
        _ln(c, const Offset(150, 25), const Offset(158, 17), 3);
        _txt(c, '؟', const Offset(100, 60), 36);
        break;
      case 'brain':
        _ci(c, const Offset(78, 62), 36, kPink);
        _ci(c, const Offset(122, 62), 36, kPink);
        _ci(c, const Offset(100, 38), 28, kPink);
        _ci(c, const Offset(100, 88), 28, kPink);
        _ln(c, const Offset(100, 20), const Offset(100, 112), 3);
        c.drawArc(Rect.fromCircle(center: const Offset(78, 62), radius: 16), 3.5, 2.6, false, _sp(2.5));
        c.drawArc(Rect.fromCircle(center: const Offset(122, 62), radius: 16), 3.7, 2.6, false, _sp(2.5));
        _ci(c, const Offset(88, 55), 4, kInk, 2);
        _ci(c, const Offset(112, 55), 4, kInk, 2);
        _starPaint(c, const Offset(165, 25), 10);
        _starPaint(c, const Offset(30, 105), 8);
        break;
      default:
        _txt(c, '؟', const Offset(100, 70), 60);
    }
  }

  void _starPaint(Canvas c, Offset o, double r) {
    c.drawPath(_starPath(o, r), _fp(kSunny));
    c.drawPath(_starPath(o, r), _sp(2.2));
  }
}
