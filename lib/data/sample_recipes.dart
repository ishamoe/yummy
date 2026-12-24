import '../models/recipe.dart';

/// Rich starter recipes with English, French, and Arabic translations.
/// Used in Demo Mode before Firebase is connected, and can be uploaded
/// to Firestore in one tap from the Admin Dashboard.
final List<Recipe> sampleRecipes = [
  Recipe(
    id: 'demo_chicken_tajine',
    title: const LocalizedText(
      en: 'Moroccan Chicken Tajine with Olives',
      fr: 'Tajine de poulet aux olives et citron confit',
      ar: 'طاجين الدجاج بالزيتون والحامض المصير',
    ),
    description: const LocalizedText(
      en: 'Tender spiced chicken simmered with preserved lemon, green olives, and warm saffron sauce.',
      fr: 'Poulet fondant mijoté aux épices, citron confit, olives vertes et sauce au safran.',
      ar: 'دجاج متبل ومطهو على نار هادئة مع الحامض المصير والزيتون الأخضر وصلصة الزعفران.',
    ),
    imageUrl:
        'https://images.unsplash.com/photo-1541518763669-27fef04b14ea?auto=format&fit=crop&w=1000&q=80',
    category: 'moroccan',
    difficulty: 'medium',
    dietTags: const ['halal', 'gluten_free', 'dairy_free'],
    prepTimeMinutes: 15,
    cookTimeMinutes: 45,
    servings: 4,
    isFeatured: true,
    createdAt: DateTime(2026, 1, 10),
    ingredients: const [
      RecipeIngredient(
        name: LocalizedText(en: 'chicken pieces', fr: 'morceaux de poulet', ar: 'قطع دجاج'),
        metricAmount: 800,
        metricUnit: 'g',
        usAmount: 1.75,
        usUnit: 'lb',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'onions, thinly sliced', fr: 'oignons émincés', ar: 'بصل مقطع شرائح'),
        metricAmount: 2,
        usAmount: 2,
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'green olives', fr: 'olives vertes', ar: 'زيتون أخضر'),
        metricAmount: 120,
        metricUnit: 'g',
        usAmount: 0.75,
        usUnit: 'cup',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'preserved lemon', fr: 'citron confit', ar: 'حامض مصير'),
        metricAmount: 1,
        usAmount: 1,
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'olive oil', fr: 'huile d\'olive', ar: 'زيت زيتون'),
        metricAmount: 45,
        metricUnit: 'ml',
        usAmount: 3,
        usUnit: 'tbsp',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'ginger, turmeric & saffron mix', fr: 'gingembre, curcuma & safran', ar: 'زنجبيل وكركم وزعفران'),
        metricAmount: 2,
        metricUnit: 'tsp',
        usAmount: 2,
        usUnit: 'tsp',
      ),
    ],
    steps: const [
      RecipeStep(
        instruction: LocalizedText(
          en: 'Mix the olive oil, garlic, ginger, turmeric, saffron, salt, and pepper in a bowl. Coat the chicken pieces well.',
          fr: 'Mélangez l\'huile d\'olive, l\'ail, le gingembre, le curcuma, le safran, le sel et le poivre. Enrobez le poulet.',
          ar: 'اخلط زيت الزيتون مع التوابل والثوم والملح وتبل قطع الدجاج جيداً.',
        ),
        timerMinutes: 5,
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Heat the tajine (or deep skillet) over medium heat. Arrange the sliced onions at the bottom and place the chicken on top.',
          fr: 'Chauffez le tajine à feu moyen. Disposez les oignons émincés au fond puis ajoutez le poulet.',
          ar: 'ضع البصل في قاع الطاجين على نار متوسطة ثم رتب قطع الدجاج فوقه.',
        ),
        timerMinutes: 5,
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Add half a cup of water, cover, and simmer gently until the chicken is very tender and the sauce thickens.',
          fr: 'Ajoutez un demi-verre d\'eau, couvrez et laissez mijoter doucement jusqu\'à ce que le poulet soit fondant.',
          ar: 'أضف نصف كوب ماء، غط الطاجين واتركه يطهى على نار هادئة حتى ينضج الدجاج.',
        ),
        timerMinutes: 35,
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Top with green olives and preserved lemon wedges. Simmer uncovered for 5 minutes and serve hot with warm bread.',
          fr: 'Ajoutez les olives vertes et le citron confit. Laissez mijoter 5 minutes à découvert et servez chaud.',
          ar: 'أضف الزيتون الأخضر وشرائح الحامض المصير واتركه 5 دقائق ثم قدمه ساخناً مع الخبز.',
        ),
        timerMinutes: 5,
      ),
    ],
  ),
  Recipe(
    id: 'demo_garlic_pasta',
    title: const LocalizedText(
      en: 'Creamy Garlic Butter Pasta',
      fr: 'Pâtes crémeuses au beurre d\'ail',
      ar: 'معكرونة كريمية بالثوم والزبدة',
    ),
    description: const LocalizedText(
      en: 'Rich, silky restaurant-style pasta ready in just 20 minutes using everyday pantry staples.',
      fr: 'Des pâtes onctueuses prêtes en seulement 20 minutes avec des ingrédients simples.',
      ar: 'معكرونة لذيذة وكريمية جاهزة في 20 دقيقة فقط بمكونات بسيطة ومتوفرة.',
    ),
    imageUrl:
        'https://images.unsplash.com/photo-1621996346565-e3dbc646d9a9?auto=format&fit=crop&w=1000&q=80',
    category: 'dinner',
    difficulty: 'easy',
    dietTags: const ['vegetarian', 'halal'],
    prepTimeMinutes: 5,
    cookTimeMinutes: 15,
    servings: 2,
    isFeatured: false,
    createdAt: DateTime(2026, 1, 9),
    ingredients: const [
      RecipeIngredient(
        name: LocalizedText(en: 'spaghetti or fettuccine', fr: 'spaghetti ou fettuccine', ar: 'معكرونة سباغيتي أو فيتوتشيني'),
        metricAmount: 250,
        metricUnit: 'g',
        usAmount: 9,
        usUnit: 'oz',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'unsalted butter', fr: 'beurre doux', ar: 'زبدة'),
        metricAmount: 45,
        metricUnit: 'g',
        usAmount: 3,
        usUnit: 'tbsp',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'garlic cloves, minced', fr: 'gousses d\'ail hachées', ar: 'فصوص ثوم مفرومة'),
        metricAmount: 4,
        usAmount: 4,
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'heavy cream', fr: 'crème liquide', ar: 'كريمة الطبخ'),
        metricAmount: 180,
        metricUnit: 'ml',
        usAmount: 0.75,
        usUnit: 'cup',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'grated parmesan cheese', fr: 'parmesan râpé', ar: 'جبن بارميزان مبشور'),
        metricAmount: 60,
        metricUnit: 'g',
        usAmount: 0.5,
        usUnit: 'cup',
      ),
    ],
    steps: const [
      RecipeStep(
        instruction: LocalizedText(
          en: 'Boil the pasta in salted water until al dente. Reserve half a cup of pasta water before draining.',
          fr: 'Faites cuire les pâtes al dente dans l\'eau salée. Gardez un demi-verre d\'eau de cuisson.',
          ar: 'اسلق المعكرونة في ماء مملح حتى تنضج، واحتفظ بنصف كوب من ماء السلق.',
        ),
        timerMinutes: 10,
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Melt butter in a large pan over medium heat. Sauté minced garlic until fragrant (do not brown).',
          fr: 'Faites fondre le beurre et faites revenir l\'ail haché jusqu\'à ce qu\'il soit parfumé.',
          ar: 'ذوب الزبدة في مقلاة وأضف الثوم المفروم حتى تفوح رائحته دون أن يحترق.',
        ),
        timerMinutes: 2,
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Pour in the cream and simmer gently. Whisk in parmesan until smooth, then toss with pasta and splash of pasta water.',
          fr: 'Versez la crème, ajoutez le parmesan et mélangez avec les pâtes et un peu d\'eau de cuisson.',
          ar: 'أضف الكريمة والجبن وحرك حتى تتماسك الصلصة ثم أضف المعكرونة وقدمها فوراً.',
        ),
        timerMinutes: 3,
      ),
    ],
  ),
  Recipe(
    id: 'demo_fluffy_pancakes',
    title: const LocalizedText(
      en: 'Fluffy Honey Pancakes',
      fr: 'Pancakes moelleux au miel',
      ar: 'بانكيك هش بالعسل',
    ),
    description: const LocalizedText(
      en: 'Golden, cloud-like breakfast pancakes topped with honey, butter, and fresh berries.',
      fr: 'Des pancakes dorés et ultra moelleux servis avec du miel et des fruits rouges.',
      ar: 'بانكيك ذهبي وخفيف للفطور مع العسل والفواكه الطازجة.',
    ),
    imageUrl:
        'https://images.unsplash.com/photo-1528207776546-365bb710ee93?auto=format&fit=crop&w=1000&q=80',
    category: 'breakfast',
    difficulty: 'easy',
    dietTags: const ['vegetarian', 'halal'],
    prepTimeMinutes: 10,
    cookTimeMinutes: 10,
    servings: 3,
    isFeatured: false,
    createdAt: DateTime(2026, 1, 8),
    ingredients: const [
      RecipeIngredient(
        name: LocalizedText(en: 'all-purpose flour', fr: 'farine', ar: 'دقيق أبيض'),
        metricAmount: 190,
        metricUnit: 'g',
        usAmount: 1.5,
        usUnit: 'cup',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'milk', fr: 'lait', ar: 'حليب'),
        metricAmount: 240,
        metricUnit: 'ml',
        usAmount: 1,
        usUnit: 'cup',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'large egg', fr: 'œuf', ar: 'بيضة'),
        metricAmount: 1,
        usAmount: 1,
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'baking powder', fr: 'levure chimique', ar: 'خميرة الحلويات'),
        metricAmount: 2,
        metricUnit: 'tsp',
        usAmount: 2,
        usUnit: 'tsp',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'sugar', fr: 'sucre', ar: 'سكر'),
        metricAmount: 30,
        metricUnit: 'g',
        usAmount: 2,
        usUnit: 'tbsp',
      ),
    ],
    steps: const [
      RecipeStep(
        instruction: LocalizedText(
          en: 'Whisk flour, baking powder, sugar, and a pinch of salt together in a large bowl.',
          fr: 'Mélangez la farine, la levure, le sucre et une pincée de sel dans un saladier.',
          ar: 'اخلط الدقيق وخميرة الحلويات والسكر ورشة ملح في وعاء كبير.',
        ),
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Whisk in the milk, egg, and melted butter until just combined. Small lumps are totally fine!',
          fr: 'Ajoutez le lait, l\'œuf et le beurre fondu. Mélangez sans trop travailler la pâte.',
          ar: 'أضف الحليب والبيضة والزبدة المذابة وحرك برفق حتى تتجانس المكونات.',
        ),
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Cook 1/4 cup scoops on a lightly oiled pan over medium-low heat. Flip when bubbles appear and cook until golden.',
          fr: 'Faites cuire à feu doux. Retournez dès que des bulles apparaissent jusqu\'à dorure.',
          ar: 'اطه الخليط على نار هادئة واقلب البانكيك عند ظهور الفقاعات حتى يتحمر.',
        ),
        timerMinutes: 3,
      ),
    ],
  ),
  Recipe(
    id: 'demo_avocado_bowl',
    title: const LocalizedText(
      en: 'Mediterranean Chickpea Bowl',
      fr: 'Bowl méditerranéen aux pois chiches',
      ar: 'طبق الحمص المتوسطي الصحي',
    ),
    description: const LocalizedText(
      en: 'Vibrant roasted chickpeas, crisp cucumber, tomatoes, avocado, and creamy lemon-tahini dressing.',
      fr: 'Pois chiches rôtis, concombre croquant, tomates, avocat et sauce tahini citronnée.',
      ar: 'حمص محمص مع الخيار والطماطم والأفوكادو وصلصة الليمون والطحينة.',
    ),
    imageUrl:
        'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?auto=format&fit=crop&w=1000&q=80',
    category: 'lunch',
    difficulty: 'easy',
    dietTags: const ['vegan', 'vegetarian', 'gluten_free', 'dairy_free', 'halal'],
    prepTimeMinutes: 10,
    cookTimeMinutes: 12,
    servings: 2,
    isFeatured: false,
    createdAt: DateTime(2026, 1, 7),
    ingredients: const [
      RecipeIngredient(
        name: LocalizedText(en: 'cooked chickpeas', fr: 'pois chiches cuits', ar: 'حمص مسلوق'),
        metricAmount: 240,
        metricUnit: 'g',
        usAmount: 1.5,
        usUnit: 'cup',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'ripe avocado, sliced', fr: 'avocat mûr', ar: 'أفوكادو مقطع'),
        metricAmount: 1,
        usAmount: 1,
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'cherry tomatoes, halved', fr: 'tomates cerises', ar: 'طماطم كرزية'),
        metricAmount: 150,
        metricUnit: 'g',
        usAmount: 1,
        usUnit: 'cup',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'cucumber, diced', fr: 'concombre en dés', ar: 'خيار مقطع'),
        metricAmount: 1,
        usAmount: 1,
      ),
    ],
    steps: const [
      RecipeStep(
        instruction: LocalizedText(
          en: 'Toss dry chickpeas with olive oil, paprika, cumin, and salt. Pan-roast until crisp.',
          fr: 'Enrobez les pois chiches d\'huile d\'olive, paprika et cumin puis faites-les dorer à la poêle.',
          ar: 'قلب الحمص مع زيت الزيتون والكمون والبابريكا وحمصه في مقلاة حتى يصبح مقرمشاً.',
        ),
        timerMinutes: 10,
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Arrange tomatoes, cucumber, and avocado in bowls. Top with warm chickpeas and drizzle with lemon juice and olive oil.',
          fr: 'Disposez les légumes dans des bols, ajoutez les pois chiches et arrosez de citron.',
          ar: 'رتب الخضار في طبق التقديم وأضف الحمص الدافئ مع عصير الليمون وزيت الزيتون.',
        ),
      ),
    ],
  ),
  Recipe(
    id: 'demo_choco_mug',
    title: const LocalizedText(
      en: '2-Minute Chocolate Lava Cake',
      fr: 'Fondant au chocolat express (2 min)',
      ar: 'كيك الشوكولاتة السائل في دقيقتين',
    ),
    description: const LocalizedText(
      en: 'Warm, gooey chocolate cake baked straight in a mug when a sweet craving hits.',
      fr: 'Un fondant au chocolat coulant prêt en 2 minutes au micro-ondes.',
      ar: 'كيك شوكولاتة دافئ ولذيذ يُحضر في كوب خلال دقيقتين فقط.',
    ),
    imageUrl:
        'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?auto=format&fit=crop&w=1000&q=80',
    category: 'dessert',
    difficulty: 'easy',
    dietTags: const ['vegetarian', 'halal'],
    prepTimeMinutes: 3,
    cookTimeMinutes: 2,
    servings: 1,
    isFeatured: false,
    createdAt: DateTime(2026, 1, 6),
    ingredients: const [
      RecipeIngredient(
        name: LocalizedText(en: 'all-purpose flour', fr: 'farine', ar: 'دقيق'),
        metricAmount: 30,
        metricUnit: 'g',
        usAmount: 3,
        usUnit: 'tbsp',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'cocoa powder', fr: 'cacao en poudre', ar: 'كاكاو بودرة'),
        metricAmount: 15,
        metricUnit: 'g',
        usAmount: 2,
        usUnit: 'tbsp',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'sugar', fr: 'sucre', ar: 'سكر'),
        metricAmount: 25,
        metricUnit: 'g',
        usAmount: 2,
        usUnit: 'tbsp',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'milk', fr: 'lait', ar: 'حليب'),
        metricAmount: 45,
        metricUnit: 'ml',
        usAmount: 3,
        usUnit: 'tbsp',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'dark chocolate squares', fr: 'carrés de chocolat noir', ar: 'مكعبات شوكولاتة داكنة'),
        metricAmount: 2,
        usAmount: 2,
      ),
    ],
    steps: const [
      RecipeStep(
        instruction: LocalizedText(
          en: 'Stir flour, cocoa powder, sugar, and a tiny pinch of baking powder in a microwave-safe mug.',
          fr: 'Mélangez la farine, le cacao, le sucre et une pincée de levure dans un mug.',
          ar: 'اخلط الدقيق والكاكاو والسكر ورشة خميرة داخل كوب مناسب للميكروويف.',
        ),
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Add milk and 1 tbsp melted butter or oil. Mix smooth, then press chocolate squares into the center.',
          fr: 'Ajoutez le lait et 1 c. à s. d\'huile. Enfoncez les carrés de chocolat au centre.',
          ar: 'أضف الحليب وملعقة زيت واخلط جيداً ثم ضع مكعبات الشوكولاتة في الوسط.',
        ),
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Microwave for 60 to 75 seconds. Let cool for 1 minute before digging in!',
          fr: 'Cuisez 60 à 75 secondes au micro-ondes. Laissez tiédir 1 minute.',
          ar: 'أدخله الميكروويف لمدة 60 إلى 75 ثانية واتركه يبرد دقيقة قبل التقديم.',
        ),
        timerMinutes: 1,
      ),
    ],
  ),
  Recipe(
    id: 'demo_mint_tea',
    title: const LocalizedText(
      en: 'Classic Moroccan Mint Tea',
      fr: 'Thé à la menthe marocain',
      ar: 'أتاي مغربي بالنعناع',
    ),
    description: const LocalizedText(
      en: 'Fragrant gunpowder green tea infused with fresh spearmint and poured high for signature foam.',
      fr: 'Thé vert gunpowder infusé à la menthe fraîche et servi avec une belle mousse.',
      ar: 'شاي أخضر مغربي أصيل بالنعناع الطازج ورغوة مثالية.',
    ),
    imageUrl:
        'https://images.unsplash.com/photo-1576092768241-dec231879fc3?auto=format&fit=crop&w=1000&q=80',
    category: 'drink',
    difficulty: 'easy',
    dietTags: const ['vegan', 'vegetarian', 'gluten_free', 'dairy_free', 'halal'],
    prepTimeMinutes: 5,
    cookTimeMinutes: 8,
    servings: 4,
    isFeatured: false,
    createdAt: DateTime(2026, 1, 5),
    ingredients: const [
      RecipeIngredient(
        name: LocalizedText(en: 'gunpowder green tea', fr: 'thé vert gunpowder', ar: 'شاي أخضر حبوب'),
        metricAmount: 2,
        metricUnit: 'tsp',
        usAmount: 2,
        usUnit: 'tsp',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'fresh mint bunch', fr: 'bouquet de menthe fraîche', ar: 'ربطة نعناع طازج'),
        metricAmount: 1,
        usAmount: 1,
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'boiling water', fr: 'eau bouillante', ar: 'ماء مغلي'),
        metricAmount: 750,
        metricUnit: 'ml',
        usAmount: 3,
        usUnit: 'cup',
      ),
      RecipeIngredient(
        name: LocalizedText(en: 'sugar (to taste)', fr: 'sucre (selon goût)', ar: 'سكر حسب الذوق'),
        metricAmount: 35,
        metricUnit: 'g',
        usAmount: 3,
        usUnit: 'tbsp',
      ),
    ],
    steps: const [
      RecipeStep(
        instruction: LocalizedText(
          en: 'Rinse the green tea leaves with a splash of boiling water, swirl, and discard the water to remove bitterness.',
          fr: 'Rincez le thé vert avec un peu d\'eau bouillante puis jetez cette première eau.',
          ar: 'اشطف حبوب الشاي بقليل من الماء المغلي وتخلص من الماء الأول لإزالة المرارة.',
        ),
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Add the remaining boiling water, sugar, and fresh mint leaves. Steep gently over low heat for 4 minutes.',
          fr: 'Ajoutez le reste d\'eau bouillante, le sucre et la menthe. Laissez infuser à feu doux.',
          ar: 'أضف باقي الماء المغلي والسكر والنعناع واتركه يغلي قليلاً على نار هادئة.',
        ),
        timerMinutes: 4,
      ),
      RecipeStep(
        instruction: LocalizedText(
          en: 'Pour one glass and return it to the teapot twice to mix evenly. Pour from high up to create the classic foam!',
          fr: 'Reversez un verre dans la théière deux fois, puis servez de haut pour former la mousse.',
          ar: 'أعد صب كأس من الشاي في البراد مرتين، ثم اسكبه من الأعلى لتشكيل الرغوة.',
        ),
      ),
    ],
  ),
];
