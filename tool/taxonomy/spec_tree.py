"""The section tree: group -> section (two levels).  A section holds words directly; it is built by
merging the old 'leaf' ids that spec_rules.py still uses.  Pack keys are 'group.section.concept'.
Titles are English (fallback for every language).  Section ids that equal an old leaf id keep it."""

# (group, title, emoji, [(section, title, emoji, [old leaf ids merged into it]), ...])
TREE = [
 ('basics', 'Basics & Phrases', '👋', [
  ('greet', 'Greetings & manners', '🤝', ['greetings', 'thanks_sorry', 'etiquette']),
  ('polite_ask', 'Polite phrases', '🙋', ['polite_thanks', 'polite_requests']),
  ('polite_end', 'Wishes & closings', '💌', ['polite_closings', 'polite_replies', 'manner_traits', 'talk_verbs']),
  ('asking', 'Questions & pronouns', '❓', ['question_words', 'pronouns']),
 ]),
 ('time', 'Time & Numbers', '⏰', [
  ('numbers', 'Numbers', '🔢', ['numbers_basic', 'numbers_math_words']),
  ('calendar', 'Calendar', '📅', ['months', 'weekdays', 'seasons_events', 'day_parts']),
  ('time_words', 'Time words', '⌛', ['time_periods', 'time_flow']),
 ]),
 ('home', 'Home', '🏠', [
  ('rooms', 'Rooms', '🚪', ['house_rooms']),
  ('doors_windows', 'Doors & windows', '🪟', ['doors_windows']),
  ('living', 'Living room', '🛋️', ['living_room']),
  ('decor', 'Decor & lighting', '🕯️', ['decor_light']),
  ('bedroom', 'Bedroom', '🛏️', ['bedroom']),
  ('bathroom', 'Bathroom', '🛁', ['bathroom']),
  ('furniture', 'Furniture', '🪑', ['furniture']),
  ('bedding', 'Bedding & laundry', '🧺', ['bedding_laundry']),
  ('kitchen', 'Kitchen', '🍳', ['kitchen_dishes']),
  ('cooking_tools', 'Cooking tools', '🥄', ['cooking_tools']),
  ('kitchen_appliances', 'Kitchen appliances', '🫖', ['kitchen_appliances']),
  ('appliances', 'Devices', '🔌', ['devices_power', 'devices_gadgets']),
  ('garden_clean', 'Garden & cleaning', '🧹', ['garden_clean']),
  ('garden_tools', 'Tools & repair', '🧰', ['tools_hand', 'tools_repair']),
 ]),
 ('colors', 'Colors', '🎨', [
  ('colors', 'Basic colors', '🎨', ['colors_basic', 'colors_gems']),
  ('shades', 'Shades', '🌈', ['colors_warm', 'colors_cool']),
 ]),
 ('food', 'Food & Drink', '🍽️', [
  ('produce', 'Fruit & vegetables', '🍎', ['fruits', 'vegetables']),
  ('pantry', 'Spices & grains', '🌾', ['spices', 'grains_pantry']),
  ('dairy_bakery', 'Dairy & bakery', '🥐', ['dairy_eggs', 'bakery']),
  ('meat_sweets', 'Meat, fish & sweets', '🍗', ['meat_fish', 'sweets_snacks']),
  ('drinks', 'Drinks', '🥤', ['drinks_hot', 'drinks_cold']),
  ('cooking', 'Cooking', '👩‍🍳', ['cooking_methods', 'food_cooking']),
  ('food_ingredients', 'Everyday foods', '🥗', ['food_ingredients', 'food_taste']),
  ('restaurant', 'Restaurant', '🍴', ['restaurant_order', 'restaurant_table', 'restaurant_requests']),
 ]),
 ('body', 'Body & Health', '🩺', [
  ('body', 'The body', '🧍', ['body_head', 'body_limbs', 'body_organs']),
  ('senses_health', 'Health', '👁️', ['senses', 'health_care']),
  ('medical', 'Doctor & medicine', '🏥', ['health_conditions', 'medical_care', 'medical_symptoms', 'medicines']),
  ('care', 'Personal care', '🧼', ['care_hygiene', 'care_beauty']),
 ]),
 ('people', 'People & Feelings', '👥', [
  ('family', 'Family & friends', '👨‍👩‍👧', ['relatives_family', 'life_stages']),
  ('social', 'Social life', '🎉', ['social_life']),
  ('looks', 'Personality', '🪞', ['personality', 'appearance']),
  ('character', 'Character', '🌟', ['traits_kind', 'traits_strong']),
  ('feelings', 'Feelings', '💗', ['feelings_joy', 'feelings_sad', 'feelings_stress']),
  ('ideas', 'Ideas & society', '💡', ['ideas_core', 'ideas_society']),
 ]),
 ('daily', 'Daily Life', '🧺', [
  ('routine', 'Daily routine', '🌤️', ['routine_day', 'routine_habits']),
  ('routine_rest', 'Everyday things', '😴', ['routine_wellbeing', 'routine_items']),
  ('shopping', 'Shopping', '🛍️', ['shopping_store', 'shopping_pay']),
  ('clothing', 'Clothing', '👕', ['clothes_wear', 'clothes_accessories']),
  ('hobbies', 'Hobbies', '🎨', ['hobbies_creative', 'hobbies_active', 'hobbies_calm']),
  ('sports_play', 'Sports & play', '🏅', ['sports_fitness', 'kids_play']),
 ]),
 ('world', 'World & Nature', '🌍', [
  ('weather_env', 'Nature', '⛅', ['nature_weather', 'environment']),
  ('landscape', 'Landscapes', '⛰️', ['geography', 'plants_trees']),
  ('animals', 'Pets & farm animals', '🐾', ['animals_basic', 'farm_pets']),
  ('wild_animals', 'Wild animals', '🦁', ['wild_animals', 'birds_insects']),
  ('sea', 'Sea & water', '🌊', ['sea_life', 'water_sea']),
  ('farm', 'Farm', '🚜', ['farm']),
  ('safety', 'Safety', '⚠️', ['safety']),
 ]),
 ('travel', 'Travel & City', '🧭', [
  ('transport', 'Transport', '🚌', ['vehicles', 'transport_travel']),
  ('trip', 'Airport & hotel', '✈️', ['airport', 'hotel_tourism']),
  ('city', 'City', '🏙️', ['buildings_places', 'city_directions']),
  ('directions', 'Directions', '🧭', ['directions']),
  ('countries', 'Countries', '🗺️', ['countries_arab', 'countries_asia', 'countries_west', 'countries_terms']),
 ]),
 ('work', 'Work & School', '💼', [
  ('school', 'School', '🏫', ['school_life', 'exams_study']),
  ('subjects', 'Subjects', '📚', ['subjects']),
  ('business', 'Business', '💼', ['business', 'documents']),
  ('office_tech', 'Office & gadgets', '📞', ['office_tech', 'phone_comm']),
  ('jobs', 'Jobs', '👷', ['professions', 'workplace_tools']),
  ('jobs_sports', 'Jobs & sports', '🏆', ['jobs_sports']),
  ('tech', 'Computers & media', '💻', ['computing', 'media_news']),
 ]),
 ('science', 'Science & Math', '🔬', [
  ('math', 'Math', '➗', ['math_numbers', 'math_shapes']),
  ('shapes_sizes', 'Shapes & sizes', '🔷', ['shapes_sizes']),
  ('lab', 'Science', '🧪', ['science_lab', 'space']),
  ('materials', 'Materials', '🧱', ['materials', 'materials_shop']),
 ]),
 ('verbs', 'Verbs', '🏃', [
  ('verbs_basic', 'Essential verbs', '🏃', ['verbs_basic', 'verbs_daily_home']),
  ('verbs_daily', 'Common verbs', '✅', ['verbs_social', 'verbs_daily_misc']),
  ('verbs_work', 'Organize & improve', '🛠️', ['verbs_analyze', 'verbs_create', 'verbs_manage']),
  ('verbs_mind', 'Thinking & motion verbs', '🧠', ['verbs_mind', 'verbs_motion']),
 ]),
 ('language', 'Language', '🔤', [
  ('language_learning', 'Language learning', '🗣️', ['language_learning']),
  ('adjectives', 'Everyday adjectives', '🌤️', ['adj_everyday', 'adj_character']),
  ('opposites', 'Opposites', '↔️', ['opposites_size', 'opposites_quality']),
  ('adverbs', 'Adverbs', '⏩', ['adverbs', 'adj_work_style']),
  ('prepositions', 'Prepositions', '📍', ['prepositions', 'quantities']),
  ('links_logic', 'Contrast words', '🔗', ['links_contrast', 'links_addition']),
  ('links_time', 'Time & order words', '🕐', ['links_time', 'links_other']),
 ]),
]

# Section ids that were split into several; a saved id (rename/hide/pin) follows the first successor.
RETIRED = {'bedroom_bath': 'bedroom'}
