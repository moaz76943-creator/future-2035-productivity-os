"""Old branch -> new leaf rules.  A value is a leaf id (whole branch) or a list of
(leaf, 'cid cid glob*') tried in order; the last entry has None = everything left.
Tokens are fnmatch patterns on the concept id."""

R = {
 # ---- common words (frequency pilot): ideas & society get their own section ----
 'world.common_01': [
  ('ideas_society', 'culture district industry information population production property region technology construction movement performance position public social style peace director life'),
  ('adj_everyday', 'additional available bad best crazy different favorite final large little local main medical modern natural nice perfect personal positive private quick real same similar specific western alone'),
  ('nature_weather', 'air'), ('hobbies_creative', 'album'), ('body_head', 'body'), ('kitchen_dishes', 'box'),
  ('relatives_family', 'children female human'), ('food_ingredients', 'food'), ('house_rooms', 'home'),
  ('media_news', 'movie picture'), ('geography', 'rock'), ('professions', 'job king'),
  ('transport_travel', 'station track'), ('city_directions', 'place site'), ('shopping_store', 'store'),
  ('ideas_core', None)],
 # ---- basics / time ----
 'basics.greetings': 'greetings',
 'basics.numbers': 'numbers_basic',
 'life.greetings_manners': [
  ('greetings', 'afternoon bye dear evening farewell fine good goodbye greet greetings hello hi later miss mister morning name night okay salute salutations sir title welcome welcoming introduce introduction invite regards'),
  ('thanks_sorry', 'acknowledge apologize apology appreciate appreciation commend compliment complimentary excuse felicitations gratitude pardon please praise sorry thank thanks reciprocate esteem honor offer'),
  ('etiquette', 'decorous decorum deference dignity diplomacy discreet etiquette formal formality gesture informality manners propriety protocol refinement rapport tact politeness courtesy civility'),
  ('talk_verbs', 'answer inquire listen reply respect respond speak address friend consideration'),
  ('manner_traits', None)],
 'study.polite_phrases': [
  ('polite_thanks', 'thank_* *thank* *grateful* *appreciat* *obliged* *honored* you_are_welcome no_problem no_worries with_appreciation'),
  ('polite_requests', 'could_you* would_* may_i* please* kindly* i_kindly* i_would_like* if_you_dont_mind let_me_know please_let_me_know should_you_need_anything i_look_forward*'),
  ('polite_closings', '*regards* *sincerely* *yours* respectfully best_wishes take_care see_you_later have_a_nice_day goodbye good_* hello how_are_you nice_to_meet_you i_wish_you_success'),
  ('polite_replies', None)],
 'study.questions_pron': [
  ('question_words', 'how what when where which who whose why whatever whenever wherever that this these those another anyone anything someone something everyone everything each both'),
  ('pronouns', None)],
 'study.numbers_time': [
  ('numbers_basic', 'zero one ten hundred thousand'),
  ('numbers_math_words', 'average benchmark percentage mean median ratio rate statistics throughput frequency finite'),
  ('time_periods', 'annual annum biannual biennial calendar centennial century day decade epoch epochal era fiscal hour millennium minute month period quadrennial quarter quarterly second semester triennial trimester week year autumn spring summer winter afternoon evening morning night midnight today tomorrow yesterday'),
  ('time_flow', None)],
 'study.calendar': [
  ('months', 'january february march april may june july august september october november december'),
  ('weekdays', 'monday tuesday wednesday thursday friday saturday sunday week weekday weekend day day_of_the_month daily weekly monthly yearly last_week next_week calendar hijri_calendar'),
  ('seasons_events', 'autumn spring summer winter season holiday eid eid_al_adha eid_al_fitr ramadan new_year leap_year century decade year month'),
  ('day_parts', None)],
 # ---- home ----
 'home.house_rooms': 'house_rooms', 'home.doors_windows': 'doors_windows',
 'home.living': 'living_room', 'home.decor_light': 'decor_light',
 'home.bedroom': 'bedroom', 'home.bedding_laundry': 'bedding_laundry',
 'home.bathroom': 'bathroom', 'home.kitchen': 'kitchen_dishes',
 'home.cooking_tools': 'cooking_tools', 'home.appliances': 'kitchen_appliances',
 'home.furniture': 'furniture', 'home.garden_clean': 'garden_clean',
 'home.electronics': [
  ('devices_power', 'air_conditioner battery charge charger charging_cable cable fan heater microwave plug plug_in power_bank power_cut refrigerator remote_battery remote_control socket solar_panel switch turn_off turn_on vacuum_cleaner water_heater electric_kettle'),
  ('devices_gadgets', None)],
 'home.tools_repair': [
  ('tools_hand', 'chisel drill hacksaw hammer hand_drill ladder metal_file pliers pipe_wrench putty_knife safety_goggles sandpaper saw screwdriver shovel spanner spirit_level tape_measure toolbox vise wrench tool workshop measure'),
  ('tools_repair', None)],
 'home.colors': [
  ('colors_basic', 'black blue brown gray green orange pink purple red white yellow gold silver beige cream dark light navy sky_blue lime cyan magenta tan violet'),
  ('colors_warm', 'amber apricot auburn bisque bronze carmine chestnut cinnamon copper coral crimson fawn fuchsia garnet goldenrod maroon mustard ochre peach rose ruby russet saffron salmon scarlet sepia sienna umber vermilion wheat sand'),
  ('colors_cool', 'azure aquamarine celadon cerulean charcoal chartreuse cobalt cornflower emerald indigo jade lavender lilac malachite mauve mint moss olive periwinkle plum slate steel taupe teal turquoise ultramarine viridian'),
  ('colors_gems', None)],
 # ---- food ----
 'life.produce': [
  ('fruits', 'apple apricot banana blueberry cherry coconut cranberry custard_apple dragon_fruit fig fruit_basket grape grapes guava jackfruit kiwi lemon lychee mango melon papaya peach pear pineapple plum pomegranate raspberry raw_mango ripe star_fruit strawberry tangerine unripe watermelon'),
  ('vegetables', None)],
 'life.spices_grains': [
  ('spices', 'asafoetida bay_leaf black_pepper cardamom carom_seeds cinnamon clove coriander cumin dried_ginger fennel garam_masala garlic_clove ginger ginger_root mint mustard_seeds nutmeg parsley poppy_seeds red_chili_powder saffron_spice thyme turmeric rock_salt salt sea_salt'),
  ('grains_pantry', None)],
 'life.dairy_bakery': [
  ('dairy_eggs', 'butter cheddar cheese cheese_slice condensed_milk cottage_cheese cream cream_cheese curd fresh_cheese fresh_cream ghee lassi mozzarella paneer powdered_milk sour_cream whipped_cream yogurt egg boiled_egg fried_egg omelette'),
  ('bakery', None)],
 'life.drinks': [
  ('drinks_hot', 'black_tea cardamom_tea coffee cup_of_tea espresso ginger_tea green_tea herbal_tea hot_chocolate hot_drink instant_coffee milk_tea mint_tea spiced_tea tea tea_bag warm_water sugar_in_tea'),
  ('drinks_cold', None)],
 'life.meat_fish': 'meat_fish', 'life.sweets_snacks': 'sweets_snacks',
 'life.cooking_methods': 'cooking_methods',
 'life.food_drink': [
  ('food_taste', 'appetite aroma bland delectable delicacy flavor palatable savor savory spicy sour succulent tangy texture zest wholesome fresh sustenance morsel'),
  ('food_cooking', 'blanch blend braise brine broth caramelize casserole confection dough garnish infusion marinate preserve recipe simmer seasoning bouillon cuisine culinary digest ingredient staple spread relish'),
  ('food_ingredients', None)],
 'life.restaurant': [
  ('restaurant_requests', 'delicious enjoy_your_meal extra_spicy full hungry i_am_vegetarian less_salt no_sugar not_spicy refill spicy_food fast_food'),
  ('restaurant_table', 'bowl cup fork knife napkin plate spoon tray salt_shaker ketchup mayonnaise pickle chutney_sauce'),
  ('restaurant_order', None)],
 # ---- body ----
 'life.body_health': [
  ('body_head', 'cheek chin ear eye eyebrow eyelash face forehead gum hair head lip mouth nose saliva skull tongue tooth tear throat voice neck eyesight'),
  ('body_limbs', 'abdomen ankle arm back calf chest elbow finger fist foot hand heel hip knee leg nail palm rib shoulder thumb toe waist wrist skin sweat'),
  ('body_organs', 'bladder bone brain cartilage cerebellum colon endocrine epidermis esophagus gland heart intestine joint kidney ligament liver lung lymph muscle nerve neuron pancreas skeleton spinal_cord spine stomach tendon thyroid vein heartbeat pulse breath hormone'),
  ('health_conditions', 'allergy arthritis asthma bronchitis bruise concussion cough dehydration dermatitis diabetes disease eczema fatigue fever flu fracture gastroenteritis headache heart_attack infection inflammation insomnia malnutrition migraine osteoporosis pneumonia psoriasis symptom cholesterol'),
  ('health_care', None)],
 'life.senses': 'senses',
 'life.medical': [
  ('medicines', 'allergy_medicine bandage capsule cough_syrup dosage drip eye_drops face_mask herbal_medicine injection medicine ointment painkiller sanitizer side_effect syrup tablet vaccination first_aid'),
  ('medical_symptoms', 'cold cough diarrhea dizzy fever headache pain rash runny_nose sick sneeze sore_throat stomachache swelling toothache vomit wound'),
  ('medical_care', None)],
 'life.personal_care': [
  ('care_hygiene', 'ablution bath bath_towel clean_hands brushing_teeth hand_wash hygiene miswak mouthwash nail_clipper shampoo shower_gel soap toothbrush toothpaste toothpick towel trimming_nails washing_hair face_wash tissue cotton'),
  ('care_beauty', None)],
 # ---- people ----
 'life.relationships': [
  ('relatives_family', 'aunt brother_in_law daughter_in_law elder_brother elder_sister family father_in_law granddaughter grandfather grandmother grandson in_laws mother_in_law nephew niece parents relative sister_in_law son_in_law uncle younger_brother younger_sister cousin twin husband wife widow bride groom fiance'),
  ('life_stages', 'adult baby boy child elder girl man newborn orphan teenager toddler woman person people'),
  ('social_life', None)],
 'life.family_traits': [
  ('relatives_family', 'aunt brother child cousin daughter family father friend grandfather grandmother mother neighbor sister son uncle'),
  ('traits_kind', 'affectionate altruistic benevolent caring compassionate considerate courteous empathetic forgiving generous gentle gracious grateful helpful hospitable humble kind loyal magnanimous modest polite respectful selfless supportive tactful thoughtful tolerant faithful filial'),
  ('traits_strong', None)],
 'life.personality': 'personality', 'life.appearance': 'appearance',
 'life.feelings': [
  ('feelings_joy', 'blissful content ebullient ecstatic elated euphoric exhilarated gleeful gratified happy jubilant overjoyed peaceful placid proud relieved serene tranquil triumphant grateful calm excited confident hopeful optimistic zealous sanguine compassionate curious'),
  ('feelings_sad', 'bereft crestfallen dejected despondent disappointed disheartened disillusioned distraught forlorn gloomy heartbroken hollow homesick lonely melancholic morose nostalgic pensive pessimistic remorseful resigned sad subdued wistful yearning guilty languid listless tired bored apathetic indifferent impassive jaded cynical'),
  ('feelings_stress', None)],
 # ---- daily ----
 'life.daily_routine': [
  ('routine_habits', 'accountability allocate balance buffer deadline declutter delegate digital_detox downtime energy_management habit_stacking habit_tracker habitual juggle multitask mundane organize plan prioritisation prioritize procrastinate punctual reflect reset review routine schedule screen_time task_batching time_audit time_blocking unplug'),
  ('routine_wellbeing', 'burnout doze drowsy exercise fatigue hydrate nap oversleep power_nap rejuvenate sleep sluggish slump snooze stretch unwind warm_up wind_down cool_down drink_water'),
  ('routine_items', 'bag clock clothes coffee comb jacket keys laundry phone shampoo shoes shower socks towel wallet water brush bus office traffic'),
  ('routine_day', None)],
 'life.shopping': [
  ('shopping_pay', 'bill_amount cash cash_on_delivery cashier change checkout coupon credit_card discount exchange pay price price_tag receipt refund tax total_price warranty bargain cheap expensive sale'),
  ('shopping_store', None)],
 'life.clothing': [
  ('clothes_accessories', 'bag belt bow_tie boots cap flip_flops glasses gloves gloves_clothing handkerchief hat headscarf sandals scarf shawl shoes slippers sneakers sock socks tie turban umbrella'),
  ('clothes_wear', None)],
 'life.hobbies': [
  ('hobbies_creative', 'baking blogging calligraphy cooking drawing embroidery gardening growing_plants knitting origami painting painting_pictures photography poetry pottery sewing sketching storytelling taking_photos woodwork writing'),
  ('hobbies_active', 'badminton camping cricket cycling fishing football hiking horse_riding kayaking rock_climbing swimming walking_in_the_park exploring travel volunteering'),
  ('hobbies_calm', None)],
 'world.sports_fitness': 'sports_fitness', 'life.kids_play': 'kids_play',
 # ---- world ----
 'world.nature_weather': 'nature_weather', 'world.geography': 'geography',
 'world.environment': 'environment', 'world.plants_trees': 'plants_trees',
 'world.animals_plants': 'animals_basic', 'world.wild_animals': 'wild_animals',
 'world.farm_pets': 'farm_pets', 'world.birds_insects': 'birds_insects',
 'world.sea_life': 'sea_life', 'world.farm': 'farm', 'world.water_sea': 'water_sea',
 'world.safety': 'safety',
 # ---- travel ----
 'world.vehicles': 'vehicles', 'world.transport_travel': 'transport_travel',
 'world.airport': 'airport', 'world.hotel_tourism': 'hotel_tourism',
 'world.buildings_places': 'buildings_places', 'world.city_directions': 'city_directions',
 'world.directions': 'directions',
 'world.countries': [
  ('countries_terms', 'border capital citizen country flag nationality'),
  ('countries_arab', 'algeria egypt iraq jordan kuwait lebanon libya morocco oman palestine qatar saudi_arabia sudan syria tunisia united_arab_emirates yemen'),
  ('countries_asia', 'afghanistan bangladesh bhutan china india indonesia iran japan malaysia maldives nepal pakistan philippines south_korea sri_lanka thailand turkey vietnam'),
  ('countries_west', None)],
 # ---- work / school ----
 'study.school': 'school_life', 'study.exams_study': 'exams_study', 'study.subjects': 'subjects',
 'study.business': 'business', 'study.documents': 'documents', 'study.office_tech': 'office_tech',
 'study.phone_comm': 'phone_comm', 'world.professions': 'professions',
 'world.workplace_tools': 'workplace_tools', 'world.jobs_sports': 'jobs_sports',
 'study.computing': 'computing', 'study.media_news': 'media_news',
 # ---- science ----
 'study.math': [
  ('math_shapes', 'angle area circle cone cube cylinder diameter line parallel perimeter perpendicular radius rectangle sphere square triangle volume'),
  ('math_numbers', None)],
 'world.shapes_sizes': 'shapes_sizes', 'study.science_lab': 'science_lab', 'world.space': 'space',
 'world.materials': 'materials', 'world.materials_shop': 'materials_shop',
 # ---- language ----
 'study.language_learning': 'language_learning',
 'study.core_verbs': [
  ('verbs_basic', 'answer ask build choose close come drink eat finish forget go help know learn listen open play read remember see sleep speak start study think try understand work write'),
  ('verbs_analyze', 'analyze assess audit benchmark calibrate compare compile evaluate forecast investigate monitor quantify research validate visualize deduce synthesize clarify explain critique'),
  ('verbs_create', 'architect craft design devise draft engineer prototype conceptualize brainstorm innovate formulate implement deploy automate'),
  ('verbs_manage', None)],
 'study.verbs_daily': [
  ('verbs_daily_home', 'brush_teeth clean clean_the_room cook_meal do_laundry fall_asleep go_to_bed have_breakfast make_the_bed take_a_nap take_a_shower take_out_trash wake_up wash wash_dishes sweep come_home do_homework go_to_school go_to_work watch_television wear sit stand rest sleep take_a_walk'),
  ('verbs_social', 'call call_a_friend email invite meet say send shout show smile tell thank whisper visit speak listen teach help give receive explain answer ask repeat pray'),
  ('verbs_daily_misc', None)],
 'study.verbs_mind': 'verbs_mind', 'study.verbs_motion': 'verbs_motion',
 'study.adjectives': [
  ('adj_work_style', 'methodical meticulous systematic thorough precise accurate efficient productive proficient competent strategic pragmatic analytical decisive organized prepared proactive focused disciplined punctual reliable consistent diligent goal_oriented motivated'),
  ('adj_everyday', 'beautiful boring busy cheap clear clever common confusing correct dangerous difficult early easy empty expensive famous fast free full hard healthy important impossible interesting late lazy loud messy necessary new normal old poor popular possible quiet rare ready rich safe sick simple slow special strange sure useful wrong tedious stressful rewarding'),
  ('adj_character', None)],
 'study.opposites': [
  ('opposites_size', 'big small tall short thick thin wide narrow high low far near front back up down inside outside begin end open closed full empty'),
  ('opposites_quality', None)],
 'study.adverbs': 'adverbs', 'study.prepositions': 'prepositions', 'study.quantities': 'quantities',
 'study.grammar_links': [
  ('pronouns', 'he she they we you w_i'),
  ('links_contrast', 'albeit although but conversely despite however instead nevertheless nonetheless otherwise rather though whereas yet still lest unless'),
  ('links_addition', 'accordingly additionally also alternatively and besides consequently furthermore hence henceforth moreover plus similarly likewise so then therefore thereby thus equally correspondingly comparatively notably specifically explicitly precisely evidently indeed namely'),
  ('links_time', 'after always before during eventually finally first firstly formerly meanwhile never next now often previously since sometimes subsequently thereafter ultimately until when whenever while quickly slowly incidentally'),
  ('links_other', None)],
}

# Branches that exist only in some languages' packs (not in concepts.json): branch -> section id.
# build.py copies them into alias.json 'defaults' so those words land in a section, not in "other".
EXTRA_DEFAULTS = {
 'study_and_work.career_and_travel': 'jobs', 'advanced_topics.society_and_tech': 'tech',
 'core_basics.actions_and_movement': 'verbs_basic', 'daily_life.food_and_shopping': 'shopping',
 'daily_life.home_and_city': 'city', 'life.shopping_and_money': 'shopping',
 'home.food_and_drink': 'pantry', 'life.transport_and_directions': 'transport',
 'travel.hotel_and_airport': 'trip', 'life.hobbies_and_sports': 'hobbies',
 'study.abstract_and_academic': 'adjectives', 'work.technology_and_tools': 'tech',
 'world.countries_and_places': 'countries', 'life.emotions_and_traits': 'feelings',
 'health.body_and_wellbeing': 'body', 'home.clothing': 'clothing',
 'home.rooms_and_furniture': 'rooms', 'basics.courtesy': 'greet',
 'life.weather_and_nature': 'weather_env', 'life.family_and_people': 'family',
 'life.polite_phrases': 'polite_ask', 'basics.questions': 'asking',
 'basics.numbers_and_time': 'numbers', 'verbs.present': 'verbs_daily',
 'verbs.future': 'verbs_daily', 'verbs.past': 'verbs_daily', 'home.core_verbs': 'verbs_daily',
 'common.people': 'jobs', 'common.objects': 'garden_tools', 'common.verbs': 'verbs_daily',
 'common.qualities': 'adjectives', 'common.ideas': 'ideas',
 'health.body_and_wellbeing.general': 'body', 'home.food_and_drink.general': 'pantry',
 'basics.numbers_and_time.general': 'numbers', 'basics.questions.general': 'asking',
 'life.weather_and_nature.pt-BR.life.2': 'weather_env', 'life.weather_and_nature.de.life.2': 'weather_env',
 'life.weather_and_nature.es.life.2': 'weather_env', 'life.weather_and_nature.it.life.2': 'weather_env',
 'life.family_and_people.pt-BR.life.2': 'family', 'life.family_and_people.es.life.2': 'family',
 'life.family_and_people.de.life.2': 'family', 'life.family_and_people.it.life.2': 'family',
 'life.family_and_people.fr.life.2': 'family',
}
