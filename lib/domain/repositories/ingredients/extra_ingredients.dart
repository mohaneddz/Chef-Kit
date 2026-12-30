/// Ingredients added after the first catalogue. Each row is: English, French,
/// Arabic, category, then `@name` for a bundled picture or an emoji where there
/// is none yet.
const extraIngredients = '''
Lamb|Agneau|لحم غنم|Protein|@lamb
Merguez|Merguez|مرقاز|Protein|@merguez
Beef Strips|Lamelles de bœuf|شرائح لحم البقر|Protein|@beef
Turkey|Dinde|ديك رومي|Protein|@turkey
Sardine|Sardine|سردين|Protein|@sardine
Tuna|Thon|تونة|Protein|@tuna
Shrimp|Crevettes|جمبري|Protein|@shrimp
Fish|Poisson|سمك|Protein|@fish
Chickpeas|Pois chiches|حمص|Protein|@chickpeas
Lentils|Lentilles|عدس|Protein|@lentils
White Beans|Haricots blancs|فاصوليا بيضاء|Protein|@white_beans
Kidney Beans|Haricots rouges|فاصوليا حمراء|Protein|@kidney_beans
Zucchini|Courgette|كوسة|Vegetables|@zucchini
Eggplant|Aubergine|باذنجان|Vegetables|@eggplant
Cucumber|Concombre|خيار|Vegetables|@cucumber
Lettuce|Laitue|خس|Vegetables|@lettuce
Mushrooms|Champignons|فطر|Vegetables|@mushrooms
Peas|Petits pois|جلبانة|Vegetables|@peas
Turnip|Navet|لفت|Vegetables|@turnip
Pumpkin|Courge|قرع|Vegetables|@pumpkin
Celery|Céleri|كرفس|Vegetables|@celery
Cauliflower|Chou-fleur|قرنبيط|Vegetables|@cauliflower
Cabbage|Chou|كرنب|Vegetables|@cabbage
Green Chili|Piment vert|فلفل حار|Vegetables|@green_chili
Olives|Olives|زيتون|Vegetables|@olives
Parsley|Persil|بقدونس|Spices|@parsley
Coriander|Coriandre|كزبرة|Spices|@coriander
Mint|Menthe|نعناع|Spices|@mint
Thyme|Thym|زعتر|Spices|@thyme
Curry Powder|Curry|كاري|Spices|@curry_powder
Ras el Hanout|Ras el hanout|رأس الحانوت|Spices|@ras_el_hanout
Saffron|Safran|زعفران|Spices|@saffron
Turmeric|Curcuma|كركم|Spices|@turmeric
Banana|Banane|موز|Fruits|@banana
Apple|Pomme|تفاح|Fruits|@apple
Orange|Orange|برتقال|Fruits|@orange
Strawberry|Fraise|فراولة|Fruits|@strawberry
Dates|Dattes|تمر|Fruits|@dates
Prunes|Pruneaux|برقوق مجفف|Fruits|@prunes
Apricot|Abricot|مشمش|Fruits|@apricot
Lime|Citron vert|ليم|Fruits|@lime
Grapes|Raisin|عنب|Fruits|@grapes
Watermelon|Pastèque|دلاع|Fruits|@watermelon
Couscous|Couscous|كسكس|Grains|@couscous
Semolina|Semoule|سميد|Grains|@semolina
Freekeh|Frik|فريك|Grains|@freekeh
Bulgur|Boulgour|برغل|Grains|@bulgur
Vermicelli|Vermicelles|شعرية|Grains|@vermicelli
Noodles|Nouilles|نودلز|Grains|@noodles
Tortilla|Tortilla|تورتيلا|Grains|@flatbread
Pita Bread|Pain pita|خبز بيتا|Grains|@flatbread
Feta Cheese|Feta|جبن فيتا|Dairy|@feta
Mozzarella|Mozzarella|موزاريلا|Dairy|@mozzarella
Parmesan|Parmesan|بارميزان|Dairy|@parmesan
Tahini|Tahini|طحينة|Pantry Staples|@tahini
Tomato Sauce|Sauce tomate|صلصة طماطم|Pantry Staples|@tomato_sauce
Dark Chocolate|Chocolat noir|شوكولاتة سوداء|Pantry Staples|@dark_chocolate
Green Tea|Thé vert|شاي أخضر|Pantry Staples|@green_tea
Orange Blossom Water|Eau de fleur d'oranger|ماء الزهر|Extracts|@orange_blossom_water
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
