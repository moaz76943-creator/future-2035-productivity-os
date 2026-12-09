"""Phrase and sentence sections (source of truth, English only).  Same idea as spec_tree.py for words:
a few groups, a few clear sections under each.  Every phrase has exactly one section and one CEFR level (A1-C2).
Rows are 'LEVEL|english phrase' (lower case, no end punctuation, like the existing concept keys).
phrase_build.py checks the rules, adds the existing phrase concepts, runs the owner screen and writes phrase_sections.json.
Section titles for other languages come later (docs/HANDOFF_PHRASES.md); a language without a title shows the English one.
No religious, romantic, music, alcohol, gambling or money-lending phrases (owner rules in CLAUDE.md and rules.screen)."""

# (group id, title, emoji, [(section id, title, emoji, rows), ...])
GROUPS = [
 ('greet', 'Greetings & meeting people', '👋', [
  ('hello_bye', 'Hello & goodbye', '🙋', """A1|hello
A1|hi
A1|good morning
A1|good afternoon
A1|good evening
A1|good night
A1|goodbye
A1|see you later
A1|see you tomorrow
A2|see you soon
A2|have a nice day
B1|it was nice talking to you
B1|until next time
B2|it was a pleasure seeing you again
A1|good to see you
A2|take care
A2|have a good evening
B1|please say hello to your family
A2|see you next week
A2|have a lovely day
A1|welcome back"""),
  ('intro', 'Introducing yourself', '🪪', """A1|my name is
A1|what is your name
A1|nice to meet you
A1|this is my friend
A1|I am from
A1|where are you from
A2|I live in
A2|I am a student
A2|I work as
A2|let me introduce myself
B1|I would like you to meet my colleague
B1|we have met before
B2|allow me to introduce my family
A1|I am happy to be here
A2|I am new here
A2|I have two brothers
B1|I have been living here for a year
A2|I am from a small town
A2|I speak two languages
B1|I am here for work"""),
  ('smalltalk', 'Small talk', '💬', """A1|how are you
A1|I am fine
A1|and you
A1|not bad
A2|how is your day going
A2|long time no see
A2|what have you been up to
B1|how is your family
B1|what do you do for fun
B1|it is a small world
B2|I hope you are doing well
B2|how have things been with you lately
A2|how was your day
B1|what do you think of this city
A2|do you like it here
A1|it is nice here
A2|are you from here
A2|do you come here often
B1|what brings you here
A2|did you sleep well
B1|how was your trip
A2|what a beautiful day"""),
  ('wishes', 'Wishes & occasions', '🎉', """A1|happy birthday
A1|good luck
A1|congratulations
A2|happy new year
A2|have a good trip
A2|get well soon
A2|enjoy your meal
B1|all the best for the future
B1|I wish you success
B2|warmest congratulations on your success
B2|wishing you a speedy recovery
A2|good luck with your exam
B1|I hope everything goes well
A2|have a nice weekend
A2|enjoy your holiday
B1|I wish you all the best"""),
 ]),
 ('polite', 'Politeness & apologies', '🙏', [
  ('thanks', 'Thanking people', '💐', """A1|thank you
A1|thanks
A1|thank you very much
A1|you are welcome
A2|thanks a lot
A2|many thanks
A2|that is very kind of you
B1|thank you for your help
B1|thank you for your patience
B1|I really appreciate it
B2|I am deeply grateful for your support
B2|thank you in advance
C1|I cannot thank you enough
A2|thank you for your time
A2|thanks for waiting
B1|I appreciate your help
A2|thanks for your advice
A2|thank you for everything
B1|thank you for your understanding"""),
  ('sorry', 'Saying sorry', '😔', """A1|sorry
A1|I am sorry
A1|excuse me
A1|pardon me
A2|no problem
A2|no worries
A2|it is my fault
B1|sorry for the delay
B1|sorry for the inconvenience
B1|I did not mean to
B2|please accept my apologies
B2|I apologize for the misunderstanding
C1|I owe you an apology
A1|sorry to bother you
A2|I made a mistake
A2|sorry I am late
A2|please forgive me
B1|that was not my intention"""),
  ('request', 'Asking politely', '🤲', """A1|please
A1|can I have
A1|can you help me
A2|could you please
A2|could you repeat that
A2|may I ask
A2|may I come in
B1|would you mind
B1|if you do not mind
B1|could you do me a favor
B2|I would be grateful if you could
B2|I would like to ask for your advice
C1|I would appreciate it if you could
A1|could you help me
A2|could you write it down
B1|would you mind opening the window
A2|could you open the door
A2|could you speak louder
B1|could you give me a moment"""),
  ('reply', 'Agreeing & replying', '✅', """A1|yes
A1|no
A1|of course
A1|okay
A2|sure
A2|I agree
A2|that sounds good
A2|maybe
B1|I am not sure
B1|you are right
B1|I see your point
B2|I completely agree with you
B2|I am afraid I disagree
C1|that is a fair point but
A2|that is fine
A2|I do not know yet
B1|let me think about it
A2|of course not
A2|not yet
B1|I do not mind
A2|that is true"""),
  ('formal', 'Formal courtesy', '🤝', """B1|best regards
B1|kind regards
B1|I look forward to your reply
B1|please let me know
B2|I am at your service
B2|thank you for your time
B2|please find attached
B2|should you need anything
C1|at your earliest convenience
C1|I would be most obliged
C1|please accept my sincere thanks
C1|it would be my pleasure
A2|good morning, everyone
A2|thank you for coming
B1|it is a pleasure to meet you
B2|please accept my apologies
B2|I hope this finds you well
B2|please excuse the late reply
B2|I appreciate your understanding"""),
 ]),
 ('shop', 'Shopping', '🛍️', [
  ('shop_find', 'Finding things', '🔎', """A1|where is the shop
A1|I am looking for
A1|do you have
A2|I am just looking
A2|where can I find
A2|is this on sale
A2|do you have a bigger size
B1|do you have this in another color
B1|can you show me
B1|when does the shop open
B2|do you have anything similar
B2|could you check if you have it in stock
A2|I need a charger
A1|where is the checkout
A2|do you sell water
A1|where can I find shoes
A2|do you have this in blue
A2|where is the fitting room
B1|I am looking for a gift
A2|where are the fruits
A2|is there a market nearby
A2|do you have a basket"""),
  ('shop_price', 'Prices & bargaining', '🏷️', """A1|how much is it
A1|it is too expensive
A2|do you have anything cheaper
A2|can I have a discount
A2|what is the total price
B1|is there a discount for two
B1|that is a good price
B1|is delivery included
B2|that is more than I expected
B2|could you give me a better price
A2|is this price final
A2|can I pay by card
A1|how much is this
A2|that is too much
A2|what is the price
B1|how much for all of it"""),
  ('shop_try', 'Trying & choosing', '👕', """A1|I like it
A1|I do not like it
A2|can I try it on
A2|where is the fitting room
A2|it does not fit
A2|I will take it
B1|it is too small
B1|it is too big
B1|I will think about it
B2|I would like to exchange this
B2|could I return it
A2|do you have a smaller size
A1|it fits well
A2|can I try this on
B1|do you have it in another color
A2|it looks nice
A2|I need a different size
B1|the color is too bright"""),
  ('shop_pay', 'Paying & receipts', '🧾', """A1|I will pay in cash
A2|can I have a bag
A2|can I have a receipt
A2|keep the change
B1|where do I pay
B1|can you wrap it as a gift
B2|there seems to be a mistake in the bill
B2|could you deliver it to my address
B1|could I see the receipt again
A1|I will take it
A2|I will take these two
A2|do you have a bag
B1|could you wrap it as a gift
A2|I will pay now
A2|please put it in a bag
A2|do you accept cash"""),
 ]),
 ('eat', 'Restaurant & food', '🍴', [
  ('eat_table', 'Getting a table', '🪑', """A1|a table for two please
A1|a table for four please
A2|do you have a free table
A2|I have a reservation
A2|can we sit by the window
A2|can I see the menu
B1|we would like a quiet table
B1|how long is the wait
B2|could we move to another table
B2|I would like to book a table tonight
A1|a table for two, please
A2|could we sit by the window
B1|we have a reservation
A1|a table please
A2|is this table free
B1|we would like a table outside"""),
  ('eat_order', 'Ordering', '📝', """A1|I would like water please
A1|I would like this
A1|what do you recommend
A2|I will have the same
A2|can I have it without
A2|is it spicy
A2|what is the dish of the day
B1|can I have a few more minutes
B1|what is in this dish
B2|could we have some more bread please
B2|I would like to order for the table
A1|I would like a glass of water
A2|could we order now
A2|I would like a small portion
B1|do you have a children menu
A1|I would like the soup
A2|is this dish spicy
B1|could I have it without onions
A1|I would like tea
A1|I would like coffee
A2|I would like some bread
A2|I would like fruit juice"""),
  ('eat_diet', 'Diet & preferences', '🥗', """A1|I am vegetarian
A2|I do not eat meat
A2|less salt please
A2|no sugar please
A2|not too spicy please
B1|does it contain eggs
B1|I cannot eat dairy
B2|could you prepare it without oil
A2|I do not eat fish
A2|is it gluten free
A2|I am allergic to nuts
B1|does it contain milk
B1|I cannot eat anything with eggs
A2|I do not eat sweets
A2|no onions please
B1|I prefer light food"""),
  ('eat_bill', 'Bill & feedback', '🧾', """A1|the bill please
A2|the food was delicious
A2|it was very tasty
A2|this is not what I ordered
B1|can we pay separately
B1|is service included
B1|could we have the bill please
B2|the meal was cold
B2|please pass my compliments to the chef
A2|could we have the bill
A2|keep the change
B1|could we pay separately
B1|is the service included
A2|the soup was good
A2|everything was lovely
B1|could we have a receipt"""),
 ]),
 ('travel', 'Travel & directions', '🧭', [
  ('dir_ask', 'Asking the way', '🗺️', """A1|where is
A1|where is the station
A1|turn left
A1|turn right
A1|go straight
A2|how far is it
A2|I am lost
A2|can you show me on the map
A2|is it near
B1|how do I get to the airport
B1|is it within walking distance
B2|could you tell me the way to
B2|which way is the city center
A1|is there a toilet nearby
A2|where is the nearest bus stop
A1|it is on the left
A1|it is on the right
A1|it is straight ahead
A1|go back
A2|cross the street
A2|take the first street"""),
  ('transport', 'Bus, train & taxi', '🚌', """A1|one ticket please
A2|where is the bus stop
A2|which bus goes to
A2|what time does the train leave
A2|is this seat free
A2|please take me to this address
B1|how much is the fare
B1|does this train stop at
B1|I would like a return ticket
B2|could you let me know when we arrive
B2|we missed our connection
A2|does this bus go to the center
A2|where do I change trains
A2|please stop here
A2|is this the right platform
A1|one ticket, please
A2|when does the next train leave
A2|which platform does it leave from
B1|how many stops is it
A2|where is the ticket office
A2|is this the right bus
A2|where does this train go"""),
  ('airport', 'At the airport', '✈️', """A1|where is the gate
A2|here is my passport
A2|I have nothing to declare
A2|where is the baggage claim
A2|my flight is delayed
B1|I would like a window seat
B1|my luggage is lost
B1|what time is boarding
B2|I need to change my flight
B2|I have a connecting flight
A2|where is the check-in desk
B1|I missed my connection
A2|where is passport control
A2|my bag is heavy
B1|when does boarding start"""),
  ('hotel', 'Hotel & stay', '🏨', """A1|I have a reservation
A2|a room for one night please
A2|what time is breakfast
A2|can I have the key
A2|the room is too noisy
B1|what time is check out
B1|is breakfast included
B1|there is no hot water
B2|could we have an extra towel
B2|I would like to extend my stay
A2|I booked a room online
A2|could you call a taxi for me
A2|can I leave my luggage here
A1|where is the lift
B1|the air conditioning is not working
B1|could I have a late check out
A1|I would like to check in
B1|could I have an extra towel
A2|I need a quiet room
A2|where is the breakfast room
B1|could you wake me up at seven"""),
  ('sights', 'Sightseeing', '📸', """A1|where is the museum
A2|how much is the ticket
A2|can you take a photo of us
A2|what time does it close
B1|is there a guided tour
B1|what are the best places to visit
B2|is it worth visiting
B2|could you recommend a local restaurant
A1|where can I buy tickets
A1|is it open today
A2|how long does the tour take
B1|what is the best way to get there
A2|is there an entrance fee
A2|can we take a photo here
B1|what is the history of this place
B1|where is the best view
A2|where is the park
A2|is there a map
B1|can I take pictures here"""),
 ]),
 ('work', 'Work & study', '💼', [
  ('office', 'At work', '🏢', """A1|I am at work
A2|I have a meeting
A2|I am busy right now
A2|can we talk later
B1|I will send you an email
B1|the deadline is tomorrow
B1|could you send me the file
B2|I will get back to you soon
B2|let us schedule a meeting
B2|I need more time to finish this
B1|could we move the meeting
A2|I will be on leave tomorrow
B1|please check the document
A2|I will send you the report
B1|I will get back to you today
B1|please send it by tomorrow
A2|I am working from home
A2|I need a short break
B1|please call me back later"""),
  ('meeting', 'Meetings & email', '📧', """B1|let us start the meeting
B1|can everyone hear me
B1|I have a question
B2|I would like to propose
B2|thank you for joining us
B2|let me summarize the main points
B2|please find the report attached
C1|I would like to draw your attention to
C1|let us move on to the next point
C1|I would welcome your feedback
B1|could you share your screen
A2|I will take notes
B2|let us set the next steps
A2|can everyone see my screen
B1|I would like to add something
B1|that is all from my side
A2|let us begin
B1|I agree with this plan
B1|let us take a short break"""),
  ('class', 'In class', '🎓', """A1|I do not understand
A1|can you repeat please
A2|how do you say this in English
A2|what does this word mean
A2|can you speak more slowly
A2|how do you write it
B1|could you explain it again
B1|I have a question about the homework
B2|may I leave the room
B2|could you give me an example
A1|what page are we on
A2|could you speak a bit louder
A2|I finished the exercise
A2|can you explain it again
A2|how do you say this word
B1|what is the homework
A1|please open your books
A2|can I ask a question
A2|please listen carefully"""),
  ('language_help', 'Language help', '🗣️', """A1|do you speak English
A1|I speak a little
A2|I am learning
A2|I do not speak much
A2|please speak slowly
B1|could you write it down
B1|is there someone who speaks my language
B2|sorry my pronunciation is not good yet
B2|please correct me if I make a mistake
B1|what does this word mean
A2|I understand a little
A2|I do not know this word
B1|how do you say thanks in your language"""),
 ]),
 ('health', 'Health & safety', '🩺', [
  ('pain', 'Feeling unwell', '🤒', """A1|I am sick
A1|I have a headache
A1|I have a fever
A2|my stomach hurts
A2|I have a cough
A2|I feel dizzy
A2|I need a doctor
B1|it hurts here
B1|I have had this for two days
B2|I have been feeling tired lately
B2|could you give me something for the pain
A2|my back hurts
A2|my throat is sore
A2|my leg hurts
A1|I do not feel well
B1|I have had a fever since yesterday
A2|my head hurts
A2|my arm hurts
A2|my tooth hurts"""),
  ('pharmacy', 'Pharmacy & doctor', '💊', """A2|where is the pharmacy
A2|I need some medicine
A2|how often should I take it
A2|I have an appointment
B1|do I need a prescription
B1|are there any side effects
B1|should I rest
B2|how long will it take to recover
B2|could you explain the treatment
A2|do you have something for a cold
A2|how many times a day
A2|I need something for a headache
B1|should I take it with food
A2|I need a bandage
B1|how should I use it
A2|do you have cough syrup"""),
  ('emergency', 'Emergencies', '🚨', """A1|help
A1|call the police
A1|call an ambulance
A2|there is a fire
A2|it is an emergency
A2|I have lost my passport
A2|my bag was stolen
B1|where is the nearest hospital
B1|please stay calm
B2|someone needs medical help
B2|I need to report an accident
A1|I need help
B1|I have been in an accident
A1|call a doctor
A2|please call an ambulance
A2|someone is hurt
A2|call for help
A2|it is urgent
A2|please come quickly"""),
 ]),
 ('phone', 'Phone & messages', '📱', [
  ('call', 'Phone calls', '📞', """A1|hello who is this
A1|wrong number
A2|can I speak to
A2|please hold on
A2|I will call you back
A2|can you speak louder
B1|please leave a message
B1|the line is busy
B1|I cannot hear you well
B2|could you tell him I called
B2|I am calling about
A2|I will call you tomorrow
A1|can you hear me
A1|hello, who is this
A2|can I speak to the manager
A2|please hold on a moment
B1|could you call me back
A2|can you call me later
A2|who is calling
B1|I cannot talk right now"""),
  ('message', 'Texting & chat', '💬', """A1|I will text you
A2|send me a message
A2|I will send it now
A2|I am on my way
A2|please reply
B1|I will let you know
B1|sorry I missed your call
B1|let us keep in touch
B2|I just saw your message
B2|can you send me your location
A2|I am running late, please wait
A2|I will call you later
A2|thanks for your message
B1|see you there
B1|I will be there in ten minutes
A2|please call me
A2|I will write to you later
B1|sorry for the late reply"""),
  ('tech', 'Phone & internet problems', '📶', """A1|my phone has no battery
A2|there is no signal
A2|the battery is low
A2|what is the wifi password
A2|the internet is not working
B1|I need to charge my phone
B1|I forgot my password
B2|the app keeps crashing
B2|could you help me connect to the wifi
A2|my screen is frozen
A2|how do I restart it
A2|the wi-fi is not working
A2|what is the wi-fi password
B1|can you help me with this app
A2|my phone is not working
A2|the sound is too low
B1|please update the app"""),
 ]),
 ('feelings', 'Feelings, opinions & friends', '💞', [
  ('feel', 'How I feel', '🙂', """A1|I am happy
A1|I am tired
A1|I am hungry
A1|I am thirsty
A2|I am worried
A2|I am bored
A2|I am angry
B1|I am excited about
B1|I am looking forward to it
B2|I am a bit nervous
B2|I feel much better now
B1|I am proud of you
A2|I feel better today
A2|I am a little nervous
A2|I need some sleep
A2|I feel calm
B1|I feel relaxed"""),
  ('opinion', 'Opinions & preferences', '🤔', """A1|I like
A1|I do not like
A2|I think so
A2|I prefer this one
A2|I do not think so
A2|what do you think
B1|in my opinion
B1|it depends
B1|I have no idea
B2|to be honest
B2|I would rather stay at home
C1|on the one hand but on the other hand
B1|that is a great idea
A1|I like it
A2|I do not like it
A2|I think so too
B1|I see it differently
A2|that sounds interesting
A2|it is up to you
B1|I have no preference"""),
  ('friends', 'Family & friends', '👨‍👩‍👧', """A1|this is my brother
A1|this is my sister
A1|I have two children
A2|how is your family
A2|my parents live in
A2|he is my best friend
B1|we grew up together
B1|I miss my family
B2|we get along very well
B2|we keep in touch regularly
B1|I enjoy your company
A2|how was your weekend
A2|it is good to see you again
B1|let us catch up soon
B1|you are a good friend
A2|I have a close friend
A2|we are neighbors
B1|we meet every week"""),
  ('invite', 'Invitations & plans', '📅', """A1|are you free today
A2|would you like to come
A2|let us meet at
A2|what time shall we meet
A2|I cannot come
A2|I would love to
B1|are you free this weekend
B1|thank you for inviting me
B1|let us do it another time
B2|would you like to join us for dinner
B2|I am afraid I already have plans
A2|shall we go for a walk
A2|let us have coffee together
A2|do you want to come
B1|thank you for the invitation
B1|I would love to, but I am busy
A1|come in
A2|please join us
B1|let us go together"""),
 ]),
 ('daily', 'Daily life', '🏡', [
  ('time_plans', 'Time & plans', '⏰', """A1|what time is it
A1|it is early
A1|it is late
A2|what time does it start
A2|I am running late
A2|I will be there in ten minutes
A2|what are you doing today
B1|I have to leave now
B1|I am free after work
B2|could we make it a little earlier
B2|I am afraid I will be late
A2|see you at noon
A2|I am busy this afternoon
A2|what are you doing tomorrow
A2|are you free this weekend
B1|let us meet at six
A2|what day is it
A2|I am free tomorrow
B1|we have plenty of time"""),
  ('weather', 'Weather talk', '🌦️', """A1|it is hot
A1|it is cold
A1|it is raining
A2|it is sunny today
A2|what is the weather like
A2|it is windy
A2|take an umbrella
B1|it looks like it will rain
B1|the weather is lovely today
B2|it is supposed to clear up later
A1|it is snowing
A1|it is cloudy
A2|it is foggy
A1|it is hot today
A2|it is going to rain
B1|the weather is changing
A2|it is warm today
A2|the sky is clear
B1|it is very humid"""),
  ('home_talk', 'At home', '🛋️', """A1|I am home
A1|dinner is ready
A2|can you open the window
A2|please turn off the light
A2|where are my keys
A2|I need to wash the dishes
B1|can you help me with the cooking
B1|the house needs cleaning
B2|could you keep the noise down
B2|we need to fix this
A2|I will cook tonight
A1|please close the door
A2|please take off your shoes
B1|could you turn on the light
B1|I will wash the dishes
A2|please wash your hands
A2|where is the towel
A2|please clean the table"""),
  ('routine_talk', 'Daily routine', '🌅', """A1|I wake up at seven
A1|I go to work
A2|I have breakfast at eight
A2|I go to bed early
A2|I take a shower in the morning
A2|I walk to work
B1|I usually get home around six
B1|I try to exercise every day
B2|I am trying to get into a routine
B2|I like to plan my day the night before
A2|I go for a walk every day
A2|I read before bed
A2|I wash my face every morning
A2|I leave home at eight
B1|I walk my neighbor's dog on weekends
B1|I usually cook at home
A2|I get up early
A2|I brush my teeth
A2|I have lunch at noon"""),
 ]),
]
