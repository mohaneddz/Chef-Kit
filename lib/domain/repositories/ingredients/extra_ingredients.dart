/// Ingredients without a bundled picture, shown with an emoji.
/// Each row is: English, French, Arabic, category, emoji.
const extraIngredients = '''
Lamb|Agneau|لحم غنم|Protein|🍖
Turkey|Dinde|ديك رومي|Protein|🦃
Sardine|Sardine|سردين|Protein|🐟
Tuna|Thon|تونة|Protein|🐟
Shrimp|Crevettes|جمبري|Protein|🦐
Fish|Poisson|سمك|Protein|🐠
Chickpeas|Pois chiches|حمص|Protein|🫘
Lentils|Lentilles|عدس|Protein|🫘
White Beans|Haricots blancs|فاصوليا بيضاء|Protein|🫘
Kidney Beans|Haricots rouges|فاصوليا حمراء|Protein|🫘
Zucchini|Courgette|كوسة|Vegetables|🥒
Eggplant|Aubergine|باذنجان|Vegetables|🍆
Cucumber|Concombre|خيار|Vegetables|🥒
Lettuce|Laitue|خس|Vegetables|🥬
Mushrooms|Champignons|فطر|Vegetables|🍄
Peas|Petits pois|جلبانة|Vegetables|🫛
Turnip|Navet|لفت|Vegetables|🥔
Pumpkin|Courge|قرع|Vegetables|🎃
Celery|Céleri|كرفس|Vegetables|🥬
Cauliflower|Chou-fleur|قرنبيط|Vegetables|🥦
Cabbage|Chou|كرنب|Vegetables|🥬
Green Chili|Piment vert|فلفل حار|Vegetables|🌶️
Olives|Olives|زيتون|Vegetables|🫒
Parsley|Persil|بقدونس|Spices|🌿
Coriander|Coriandre|كزبرة|Spices|🌿
Mint|Menthe|نعناع|Spices|🌿
Thyme|Thym|زعتر|Spices|🌿
Curry Powder|Curry|كاري|Spices|🍛
Ras el Hanout|Ras el hanout|رأس الحانوت|Spices|🧂
Saffron|Safran|زعفران|Spices|🌸
Turmeric|Curcuma|كركم|Spices|🟡
Banana|Banane|موز|Fruits|🍌
Apple|Pomme|تفاح|Fruits|🍎
Orange|Orange|برتقال|Fruits|🍊
Strawberry|Fraise|فراولة|Fruits|🍓
Dates|Dattes|تمر|Fruits|🌴
Prunes|Pruneaux|برقوق مجفف|Fruits|🍑
Apricot|Abricot|مشمش|Fruits|🍑
Lime|Citron vert|ليم|Fruits|🍋
Grapes|Raisin|عنب|Fruits|🍇
Watermelon|Pastèque|دلاع|Fruits|🍉
Couscous|Couscous|كسكس|Grains|🌾
Semolina|Semoule|سميد|Grains|🌾
Freekeh|Frik|فريك|Grains|🌾
Bulgur|Boulgour|برغل|Grains|🌾
Vermicelli|Vermicelles|شعرية|Grains|🍜
Noodles|Nouilles|نودلز|Grains|🍜
Tortilla|Tortilla|تورتيلا|Grains|🫓
Pita Bread|Pain pita|خبز بيتا|Grains|🫓
Feta Cheese|Feta|جبن فيتا|Dairy|🧀
Mozzarella|Mozzarella|موزاريلا|Dairy|🧀
Parmesan|Parmesan|بارميزان|Dairy|🧀
Tahini|Tahini|طحينة|Pantry Staples|🥜
Tomato Sauce|Sauce tomate|صلصة طماطم|Pantry Staples|🥫
Dark Chocolate|Chocolat noir|شوكولاتة سوداء|Pantry Staples|🍫
Green Tea|Thé vert|شاي أخضر|Pantry Staples|🍵
Orange Blossom Water|Eau de fleur d'oranger|ماء الزهر|Extracts|💧
''';

const extraIngredientTypes = {
  'Protein': ('Protéine', 'بروتين'),
  'Vegetables': ('Légumes', 'خضروات'),
  'Spices': ('Épices', 'بهارات'),
  'Fruits': ('Fruits', 'فواكه'),
  'Grains': ('Céréales', 'حبوب'),
  'Dairy': ('Laitiers', 'ألبان'),
  'Pantry Staples': ('Articles de garde-manger', 'مواد غذائية أساسية'),
  'Extracts': ('Extraits', 'مستخلصات'),
};
