"""The section tree: group -> section -> leaf.  Pack keys stay 'group.leaf.concept' (two
dotted levels before the concept id), so old apps still read the packs; the middle level
(section) lives only in sections.json.  Titles are English (fallback for every language)."""

# (group, title, emoji, [(section, title, emoji, [(leaf, title, emoji), ...]), ...])
TREE = [
 ('basics', 'Basics & Phrases', '👋', [
  ('greet', 'Greetings & manners', '🤝', [
   ('greetings', 'Greetings', '👋'), ('thanks_sorry', 'Thanks & sorry', '🙏'),
   ('etiquette', 'Etiquette', '🎩'), ('manner_traits', 'Polite character', '😊'),
   ('talk_verbs', 'Speaking politely', '💬')]),
  ('polite', 'Polite phrases', '💌', [
   ('polite_thanks', 'Thanking', '🌸'), ('polite_requests', 'Asking kindly', '🙋'),
   ('polite_closings', 'Wishes & closings', '✉️'), ('polite_replies', 'Answers & apologies', '💭')]),
  ('asking', 'Questions & pronouns', '❓', [
   ('question_words', 'Question words', '❓'), ('pronouns', 'Pronouns', '👤')]),
 ]),
 ('time', 'Time & Numbers', '⏰', [
  ('numbers', 'Numbers', '🔢', [
   ('numbers_basic', 'Counting', '🔢'), ('numbers_math_words', 'Amounts & statistics', '📊')]),
  ('calendar', 'Calendar', '📅', [
   ('months', 'Months', '🗓️'), ('weekdays', 'Days & weeks', '📆'),
   ('seasons_events', 'Seasons & holidays', '🌸'), ('day_parts', 'Parts of the day', '🌅')]),
  ('time_words', 'Time words', '⌛', [
   ('time_periods', 'Periods of time', '⏳'), ('time_flow', 'Timing & schedule', '🕰️')]),
 ]),
 ('home', 'Home', '🏠', [
  ('rooms', 'Rooms', '🚪', [
   ('house_rooms', 'Parts of the house', '🏠'), ('doors_windows', 'Doors & windows', '🚪')]),
  ('living', 'Living room', '🛋️', [('living_room', 'Living room', '🛋️'), ('decor_light', 'Decor & light', '💡')]),
  ('bedroom', 'Bedroom', '🛏️', [('bedroom', 'Bedroom', '🛏️'), ('bedding_laundry', 'Bedding & laundry', '🧺')]),
  ('bathroom', 'Bathroom', '🛁', [('bathroom', 'Bathroom', '🛁')]),
  ('kitchen', 'Kitchen', '🍳', [
   ('kitchen_dishes', 'Kitchen & table', '🍽️'), ('cooking_tools', 'Cooking tools', '🥘'),
   ('kitchen_appliances', 'Kitchen appliances', '🔌')]),
  ('furniture', 'Furniture', '🪑', [('furniture', 'Furniture', '🪑')]),
  ('devices', 'Devices', '📱', [
   ('devices_gadgets', 'Gadgets & computers', '💻'), ('devices_power', 'Power & home devices', '🔋')]),
  ('garden_tools', 'Garden, cleaning & tools', '🧰', [
   ('garden_clean', 'Garden & cleaning', '🧹'), ('tools_hand', 'Hand tools', '🔧'),
   ('tools_repair', 'Repair & paint', '🎨')]),
  ('colors', 'Colors', '🎨', [
   ('colors_basic', 'Basic colors', '🌈'), ('colors_warm', 'Warm shades', '🍂'),
   ('colors_cool', 'Cool shades', '🌊'), ('colors_gems', 'Light & shiny', '💎')]),
 ]),
 ('food', 'Food & Drink', '🍽️', [
  ('produce', 'Fruit & vegetables', '🍎', [('fruits', 'Fruits', '🍎'), ('vegetables', 'Vegetables', '🥕')]),
  ('pantry', 'Spices & grains', '🌾', [('spices', 'Spices & herbs', '🌿'), ('grains_pantry', 'Grains & pantry', '🍚')]),
  ('dairy_bakery', 'Dairy & bakery', '🥐', [('dairy_eggs', 'Dairy & eggs', '🧀'), ('bakery', 'Bread & bakery', '🥖')]),
  ('meat_sweets', 'Meat, fish & sweets', '🍗', [('meat_fish', 'Meat & fish', '🍗'), ('sweets_snacks', 'Sweets & snacks', '🍰')]),
  ('drinks', 'Drinks', '🥤', [('drinks_hot', 'Tea & coffee', '☕'), ('drinks_cold', 'Cold drinks & water', '🥤')]),
  ('cooking', 'Cooking', '👩‍🍳', [
   ('cooking_methods', 'Cooking methods', '🔥'), ('food_ingredients', 'Everyday foods', '🥗'),
   ('food_cooking', 'Recipes & preparation', '📖'), ('food_taste', 'Taste & flavor', '👅')]),
  ('restaurant', 'Restaurant', '🍴', [
   ('restaurant_order', 'Ordering', '🧾'), ('restaurant_table', 'Table & cutlery', '🥄'),
   ('restaurant_requests', 'Wishes & taste', '😋')]),
 ]),
 ('body', 'Body & Health', '🩺', [
  ('body_parts', 'The body', '🧍', [
   ('body_head', 'Head & face', '🙂'), ('body_limbs', 'Arms, legs & trunk', '🦵'),
   ('body_organs', 'Organs & bones', '🫀'), ('senses', 'Senses', '👁️')]),
  ('health', 'Health', '💚', [
   ('health_conditions', 'Illnesses', '🤒'), ('health_care', 'Healthy living', '🍎')]),
  ('medical', 'Doctor & medicine', '🏥', [
   ('medical_care', 'Clinic & hospital', '🏥'), ('medical_symptoms', 'Symptoms', '🌡️'), ('medicines', 'Medicine & first aid', '💊')]),
  ('care', 'Personal care', '🧼', [('care_hygiene', 'Hygiene', '🧼'), ('care_beauty', 'Grooming & beauty', '💄')]),
 ]),
 ('people', 'People & Feelings', '👥', [
  ('family', 'Family & friends', '👨‍👩‍👧', [
   ('relatives_family', 'Family', '👨‍👩‍👧'), ('life_stages', 'Ages & people', '🧒'), ('social_life', 'Friends & occasions', '🎉')]),
  ('character', 'Character', '🌟', [
   ('personality', 'Personality', '🌟'), ('traits_kind', 'Kind traits', '💛'), ('traits_strong', 'Strong traits', '💪')]),
  ('feelings', 'Feelings', '💗', [
   ('feelings_joy', 'Joy & calm', '😊'), ('feelings_sad', 'Sadness & low mood', '😔'), ('feelings_stress', 'Worry & anger', '😟')]),
  ('looks', 'Appearance', '🪞', [('appearance', 'Appearance', '🪞')]),
 ]),
 ('daily', 'Daily Life', '🧺', [
  ('routine', 'Daily routine', '🌤️', [
   ('routine_day', 'Through the day', '🌤️'), ('routine_habits', 'Habits & planning', '📝'),
   ('routine_wellbeing', 'Rest & energy', '😴'), ('routine_items', 'Everyday things', '🎒')]),
  ('shopping', 'Shopping', '🛍️', [('shopping_store', 'In the store', '🛒'), ('shopping_pay', 'Prices & paying', '💳')]),
  ('clothing', 'Clothing', '👕', [('clothes_wear', 'Clothes', '👕'), ('clothes_accessories', 'Shoes & accessories', '👟')]),
  ('hobbies', 'Hobbies', '🎨', [
   ('hobbies_creative', 'Creative hobbies', '🎨'), ('hobbies_active', 'Active hobbies', '🚴'),
   ('hobbies_calm', 'Calm & games', '♟️'), ('sports_fitness', 'Sports & fitness', '🏅'), ('kids_play', 'Kids & play', '🧸')]),
 ]),
 ('world', 'World & Nature', '🌍', [
  ('nature', 'Nature', '🌿', [
   ('nature_weather', 'Weather & nature', '⛅'), ('geography', 'Landscapes', '⛰️'),
   ('environment', 'Environment', '♻️'), ('plants_trees', 'Plants & trees', '🌳')]),
  ('animals', 'Animals', '🐾', [
   ('animals_basic', 'Common animals', '🐾'), ('wild_animals', 'Wild animals', '🦁'),
   ('farm_pets', 'Pets & farm animals', '🐄'), ('birds_insects', 'Birds & insects', '🦋'), ('sea_life', 'Sea life', '🐟')]),
  ('farm_sea', 'Farm & water', '🚜', [('farm', 'Farm', '🚜'), ('water_sea', 'Sea & water', '🌊')]),
  ('safety', 'Safety', '⚠️', [('safety', 'Safety', '⚠️')]),
 ]),
 ('travel', 'Travel & City', '🧭', [
  ('transport', 'Transport', '🚌', [('vehicles', 'Vehicles', '🚗'), ('transport_travel', 'Travel & transport', '🚆')]),
  ('trip', 'Airport & hotel', '✈️', [('airport', 'Airport', '🛫'), ('hotel_tourism', 'Hotel & tourism', '🏨')]),
  ('city', 'City', '🏙️', [
   ('buildings_places', 'Buildings & places', '🏛️'), ('city_directions', 'Streets & city', '🚏'), ('directions', 'Directions', '🧭')]),
  ('countries', 'Countries', '🗺️', [
   ('countries_arab', 'Arab countries', '🕌'), ('countries_asia', 'Asia', '🏯'),
   ('countries_west', 'Europe & beyond', '🌎'), ('countries_terms', 'Country words', '🏳️')]),
 ]),
 ('work', 'Work & School', '💼', [
  ('school', 'School', '🎒', [
   ('school_life', 'In school', '🏫'), ('exams_study', 'Exams & study', '📝'), ('subjects', 'Subjects', '📚')]),
  ('office', 'Business & office', '🏢', [
   ('business', 'Business', '💼'), ('documents', 'Documents', '📄'), ('office_tech', 'Office & gadgets', '🖨️'), ('phone_comm', 'Phone & messages', '📞')]),
  ('jobs', 'Jobs', '👷', [
   ('professions', 'Professions', '🧑‍⚕️'), ('workplace_tools', 'Workplace tools', '🏗️'), ('jobs_sports', 'Jobs & sports', '🏆')]),
  ('tech', 'Computers & media', '💻', [('computing', 'Computers', '💻'), ('media_news', 'Media & news', '📰')]),
 ]),
 ('science', 'Science & Math', '🔬', [
  ('math', 'Math', '➗', [('math_numbers', 'Numbers & operations', '➕'), ('math_shapes', 'Geometry', '📐'), ('shapes_sizes', 'Shapes & sizes', '🔷')]),
  ('lab', 'Science', '🧪', [('science_lab', 'Laboratory', '🧪'), ('space', 'Space', '🪐')]),
  ('materials', 'Materials', '🧱', [('materials', 'Materials', '🧱'), ('materials_shop', 'Market & materials', '🛒')]),
 ]),
 ('language', 'Language', '🔤', [
  ('learning', 'Learning languages', '🗣️', [('language_learning', 'Language learning', '🗣️')]),
  ('verbs', 'Verbs', '🏃', [
   ('verbs_basic', 'Essential verbs', '🏃'), ('verbs_daily_home', 'Home & routine verbs', '🏠'),
   ('verbs_social', 'Talking & meeting verbs', '💬'), ('verbs_daily_misc', 'Common verbs', '✅'),
   ('verbs_analyze', 'Analyze & check', '🔍'), ('verbs_create', 'Design & build', '🛠️'), ('verbs_manage', 'Organize & improve', '📋'),
   ('verbs_mind', 'Thinking verbs', '🧠'), ('verbs_motion', 'Motion verbs', '🚶')]),
  ('describing', 'Describing', '🎨', [
   ('adj_everyday', 'Everyday adjectives', '🌤️'), ('adj_character', 'Character adjectives', '🌟'),
   ('adj_work_style', 'Work-style adjectives', '📈'), ('opposites_size', 'Opposites: space', '↔️'),
   ('opposites_quality', 'Opposites: quality', '☯️'), ('adverbs', 'Adverbs', '⏩')]),
  ('grammar', 'Small words', '🔗', [
   ('prepositions', 'Prepositions', '📍'), ('quantities', 'Quantities', '⚖️'),
   ('links_contrast', 'Contrast words', '↔️'), ('links_addition', 'Addition & result', '➕'),
   ('links_time', 'Time & order words', '🕐'), ('links_other', 'Other link words', '🔗')]),
 ]),
]
