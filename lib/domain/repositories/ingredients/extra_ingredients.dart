/// Ingredients added after the first catalogue. Each row is: English, French,
/// Arabic, category, then `@name` for a bundled picture or an emoji where there
/// is none yet.
const extraIngredients = '''
Lamb|Agneau|لحم غنم|Protein|🍖
Merguez|Merguez|مرقاز|Protein|@merguez
Beef Strips|Lamelles de bœuf|شرائح لحم البقر|Protein|@beef
Turkey|Dinde|ديك رومي|Protein|🦃
Sardine|Sardine|سردين|Protein|🐟
Tuna|Thon|تونة|Protein|@tuna
Shrimp|Crevettes|جمبري|Protein|🦐
Fish|Poisson|سمك|Protein|🐠
Chickpeas|Pois chiches|حمص|Protein|@chickpeas
Lentils|Lentilles|عدس|Protein|@lentils
White Beans|Haricots blancs|فاصوليا بيضاء|Protein|@white_beans
Kidney Beans|Haricots rouges|فاصوليا حمراء|Protein|🫘
Zucchini|Courgette|كوسة|Vegetables|@zucchini
Eggplant|Aubergine|باذنجان|Vegetables|@eggplant
Cucumber|Concombre|خيار|Vegetables|🥒
Lettuce|Laitue|خس|Vegetables|🥬
Mushrooms|Champignons|فطر|Vegetables|🍄
Peas|Petits pois|جلبانة|Vegetables|@peas
Turnip|Navet|لفت|Vegetables|🥔
Pumpkin|Courge|قرع|Vegetables|🎃
Celery|Céleri|كرفس|Vegetables|🥬
Cauliflower|Chou-fleur|قرنبيط|Vegetables|🥦
Cabbage|Chou|كرنب|Vegetables|🥬
Green Chili|Piment vert|فلفل حار|Vegetables|🌶️
Olives|Olives|زيتون|Vegetables|@olives
Parsley|Persil|بقدونس|Spices|🌿
Coriander|Coriandre|كزبرة|Spices|@coriander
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
Couscous|Couscous|كسكس|Grains|@couscous
Semolina|Semoule|سميد|Grains|@semolina
Freekeh|Frik|فريك|Grains|🌾
Bulgur|Boulgour|برغل|Grains|🌾
Vermicelli|Vermicelles|شعرية|Grains|🍜
Noodles|Nouilles|نودلز|Grains|🍜
Tortilla|Tortilla|تورتيلا|Grains|@flatbread
Pita Bread|Pain pita|خبز بيتا|Grains|@flatbread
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
