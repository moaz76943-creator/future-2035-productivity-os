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
A1|welcome back
A2|how are you doing
A2|how is it going
A1|keep in touch
A2|how have you been
A2|have a great weekend
A2|talk to you later
A1|safe travels
A1|get home safely
A2|it was great seeing you
A2|say hi to your family for me
A1|see you on monday
A2|I have to go now
A2|nice talking with you
A1|until tomorrow
A2|I will see you around
A2|have a safe trip home
A2|it was nice to see you
A2|it was lovely to meet you
A2|enjoy the rest of your day"""),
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
B1|I am here for work
A2|where do you live
B1|what do you do for a living
A2|I speak a little English
B1|sorry, I did not catch your name
A2|pleased to meet you
B2|I would like you to meet my friend
B1|how do you spell your name
A2|are you new here
B1|how long have you been here
B1|it was a pleasure meeting you
A2|I work as a teacher
A2|this is my first time here
A2|what languages do you speak
A2|nice to meet you too
A1|this is my colleague
A2|I am here on holiday
A2|I am a student here
A2|I live near the city center
A2|I am learning english"""),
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
A2|what a beautiful day
A2|any plans for the weekend
A2|nothing much, just working
B2|what do you do in your free time
A2|tell me more
A1|that makes sense
A1|by the way
A2|what a small world
A2|how is work going
A2|how is the family
A2|do you live nearby
A2|how was the traffic today
A2|have you been here before
A1|what a coincidence
A2|I know what you mean
A1|speaking of which
A2|time flies so fast
A2|what are your plans for today
B1|I have not seen you in ages
A2|it is a lovely day today
B1|how is your family doing
A2|what do you like to do
A2|what do you do on weekends
B1|have you been to this area before"""),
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
B1|I wish you all the best
A2|best wishes to you both
A1|enjoy your vacation
A2|wishing you all the best
A1|you deserve it
B1|I am so happy for you
A2|congratulations on your graduation
A2|congratulations on your new job
A1|welcome home
B1|may your new home bring you happiness
A2|well done on your achievement
A2|wishing you continued success
A2|you can do it
A2|do not give up
A2|keep up the good work
A2|everything will be alright
A1|believe in yourself
B1|take it one step at a time
A1|practice makes perfect
A1|hang in there
A2|I believe in you
A2|you have got this
A2|stay focused on your goal
A2|hard work always pays off
A2|every small step counts
A1|never stop learning
A2|you are making great progress
A1|keep pushing forward
A2|stay positive and patient
A2|mistakes help you grow
A2|you handled that really well
B1|keep going, you are almost there
A2|I hope you feel better soon
A2|have a safe flight
A2|happy birthday to you
A2|have a wonderful holiday
A2|best wishes for the new year
A2|enjoy your trip
A2|have fun at the party"""),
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
B1|thank you for your understanding
A2|no problem at all
A2|could you repeat that, please
A2|do not worry about it
A1|my pleasure
A2|do not mention it
A1|please help yourself
A2|thanks for the suggestion
B1|thank you for resolving this so quickly
A2|thanks for the lift
B1|I appreciate your kind words
A2|thanks a lot for dinner
B1|thank you for taking the time
A2|that was very thoughtful of you
A2|thanks for helping me out
B1|I am thankful for your support"""),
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
B1|that was not my intention
A2|I am so sorry
A2|it was my mistake
A2|sorry to keep you waiting
B1|I did not mean to do that
B1|we sincerely apologize for the inconvenience
A2|my apologies for the mix-up
A2|I did not hear you properly
A2|sorry, I made a mistake
A2|excuse me for a moment
A2|sorry for the noise
A2|I am sorry about yesterday
B1|it was my fault"""),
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
B1|could you give me a moment
B1|can I ask you a quick question
B1|why do not we grab some lunch
B1|how about going for a walk
A1|maybe another time
B1|could you pass me that book
A2|may I borrow your pen
B1|would you be able to help me
A2|let us plan ahead
B1|what do you suggest we do
A2|I recommend starting early
A2|let us keep it simple
A2|shall we get started
A1|count me in
B1|there seems to be a problem here
B1|I am not satisfied with this service
B1|this is not what I paid for
B1|could I speak to the manager
A2|how can we fix this
B1|let us figure this out together
B1|I will look into it right away
A2|this item arrived damaged
B1|I would like to file a complaint
A2|this is not working properly
B1|could you replace this for me
A2|please check my order status
A2|I appreciate your patience
B1|how soon can this be resolved
A2|could you help me with this
A2|could you speak more slowly
A2|could you write it down for me
A2|could you open the window
A2|would you mind waiting a moment
A2|please turn down the volume
A2|can you show me how it works
A2|could I ask you something
A2|could you pass the salt
A2|please give me a hand
A2|could you keep an eye on my bag
A2|could you hold this for me"""),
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
A2|that is true
A1|first of all
A2|in addition to that
A2|on the other hand
A1|for example
A1|as a result
A1|actually
A1|basically
A1|in other words
A1|after all
A1|anyway
A1|furthermore
A1|however
A1|for instance
A1|therefore
A1|meanwhile
A1|in fact
A1|above all
A2|at the same time
A1|to be clear
A1|in conclusion
A2|in the long run
A2|think outside the box
A2|of course, no problem
A2|I would be happy to
A2|that sounds good to me
A2|I am afraid I cannot
A1|sure thing
A2|let me check for you
A2|not at the moment
A2|I will do my best
A2|I am not sure yet"""),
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
B2|I appreciate your understanding
B1|thank you for your prompt reply
B1|I am writing to inquire about this
B1|please find the attached document
B2|we would be grateful for your assistance
B1|I am available at your convenience
B2|please accept our sincere apologies
B1|kindly confirm your attendance
B2|we regret any inconvenience caused
B2|please let us know if you need anything else"""),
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
A2|do you have a basket
B1|I am just looking, thank you
B1|can you help me find this
A2|this is out of stock
A2|where is the dairy aisle
B1|we are out of milk and bread
A2|check the expiration date
A2|is this fruit fresh
A1|it smells amazing
B1|it needs a little more salt
B1|let us make a grocery list
A2|where is the bakery section
B1|I need a kilo of tomatoes
A2|wash the fruit before eating
A2|do you sell phone cases
A2|which aisle has the rice
A2|is this item in stock
A2|where can I find the dairy products
A2|is there a pharmacy nearby
A2|where do I find the cashier
A2|do you have a bigger one
A2|where are the shopping bags
A2|where can I find the batteries
A2|do you sell umbrellas"""),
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
B1|how much for all of it
A2|how much does this cost
B1|I would like to return this item
A2|is there any discount
A2|can I pay in cash
A2|what is your return policy
B1|can I exchange this for another size
B1|does this come with a warranty
A2|can I renew the contract
B1|let us read the contract carefully
B1|I would like a full refund
B1|can we work out a deal
A2|is that your final offer
A2|could you meet me halfway
B1|what if we try it this way
A2|think about the long-term benefits
B2|let me think about it and get back to you
A2|that sounds fair to me
A2|we have a deal
B1|let us put it in writing
A2|it is a win-win situation
B1|let us discuss the terms clearly
B1|can we find a middle ground
B2|what are the main benefits of this option
B1|is there any flexibility on the price
B1|let us review the details before signing
A2|I am open to suggestions
B2|let us make sure both sides are happy
A2|that works for me
B1|can we agree on a timeline
B1|let us finalize the agreement today
A2|that is a bit expensive
A2|is there a cheaper option
A2|does it include delivery
A2|what is the final price
A2|how much for two of them
A2|is there a discount today
A2|that is a fair price
A2|is that the best price
A2|how much is this one
A2|do you have a student discount"""),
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
B1|the color is too bright
A1|it fits perfectly
A2|where are the fitting rooms
A2|let us try something new
B1|that jacket looks great on you
B1|where did you get those shoes
A2|what should I wear tonight
A2|is there a dress code
A2|I prefer casual clothes
A2|this shirt needs ironing
B2|it is a bit too tight around the waist
A2|that color really suits you
A2|you look really sharp today
B1|I need to change my clothes
A2|this fabric feels very soft
A2|is it machine washable
B1|do you have this in cotton
A2|these shoes are very comfortable
B1|I need a warm winter coat
A2|put on your jacket
A2|roll up your sleeves
A2|zip up your coat
A2|everything is neat and clean
A2|it matches your shirt nicely
B1|I am trying to stay in shape
B1|I am trying to eat healthier
B2|I try to walk ten thousand steps a day
B1|consistency is the key to fitness
A2|it is too loose
A2|I like the color
A2|do you have it in black
B1|it does not suit me
A2|it is a little short
A2|where can I try this on
A2|it is just right"""),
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
A2|do you accept cash
A2|I would like a bag, please
A2|please keep the change
A2|can I get a gift receipt
A2|can I pay at the counter
A2|do you have a bag for this
A2|can I get a bag for this"""),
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
B1|we would like a table outside
B1|I have a reservation under the name
A2|please close the window
A2|are these vegetables organic
A2|please set the table
B2|we have been waiting for over an hour
A2|can we sit outside
A2|could we have a quieter table
A2|is this seat taken
A2|we are a group of five
A2|can we move to another table
A2|is there a table for four
A2|we would like a table near the window"""),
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
A2|I would like fruit juice
B1|could I see the menu, please
B1|I will have the grilled chicken
A2|could we get some water
B1|I would like a coffee to go
A1|everything was delicious
A2|are you ready to order
B1|we need a few more minutes
B1|can I get a takeaway box
A2|I will have the soup
A2|could I have some water
A2|I would like it without onions
A2|what is today's special
A2|can I have the same
A2|we are ready to order
A2|could we get some more bread
A2|is it served with rice
A2|that is all, thank you
A2|could I see the menu again
A2|I would like the fish, please"""),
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
B1|I prefer light food
A2|do you have vegetarian options
B1|are you allergic to any medication
A2|does this contain nuts
A2|do you have gluten-free options
A2|I am allergic to shellfish
A2|please no sugar
A2|is this suitable for children
A2|I prefer less salt
A2|is there anything without garlic"""),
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
B1|could we have a receipt
A2|can we split the bill
B1|could I have a receipt, please
A2|let us split the bill
A2|I will pay for this one
A2|could I get a receipt
A2|the meal was excellent
A2|we would like to pay now
A2|please bring the check
A2|thank you, it was lovely
A2|can we have separate bills
A2|the food was very tasty"""),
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
A2|take the first street
B1|excuse me, how do I get to
A2|is it far from here
A1|go straight ahead
B1|turn left at the traffic light
A2|it is on your right
B1|can you drop me off here
B1|turn right at the next corner
B1|it is right across from the park
B1|can I walk there from here
A2|take the second exit
B1|keep going until you see the bridge
A2|which way is the station
A2|it is on your left
A2|how long does it take on foot
A2|is there a shortcut
A2|is it near the square
A2|is it a long walk
A2|where is the nearest exit"""),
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
A2|where does this train go
A2|which train goes to downtown
B1|one ticket to the city center, please
B1|how many stops until the station
B1|does this bus go to the airport
B1|where can I buy a metro card
B1|what time does the next train arrive
B1|where can I get a shopping cart
B1|I am training for a marathon
B2|I would like to rent a car for three days
B1|is it an automatic or manual car
A2|fill it up, please
A2|where can I park here
A2|we are stuck in traffic
A2|I have a flat tire
A2|my car broke down
A1|watch out
A1|drive safely
B1|slow down, there is a speed bump
A2|turn on the headlights
A2|check your mirrors before turning
B1|where is the nearest gas station
A2|is parking free here
A2|follow the GPS directions
A2|let us take the highway
A2|there is road construction ahead
A1|buckle up, everyone
B1|keep your eyes on the road
B1|is there a parking space included
A2|where does this bus stop
A2|what time is the last train
A2|how much is a day ticket
A2|does this train stop at the airport
A2|please wake me at the next stop
B1|how often do the buses run
A2|which line goes downtown
A2|do I need to change trains
A2|which bus goes to the museum
A2|where do I get off"""),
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
B1|when does boarding start
A2|where is the check-in counter
B1|here is my passport and boarding pass
B1|I would like a window seat, please
B1|which gate does my flight leave from
A2|is the flight on time
A2|my flight has been delayed
A2|fasten your seatbelt, please
A2|my luggage is missing
A1|nothing to declare
A2|I prefer an aisle seat
B1|how many bags are you checking
A2|where is the security check
A2|my flight was canceled
A2|I missed my connecting flight
B1|put your phone on airplane mode
B2|could I have a blanket and a pillow
A2|what time do we land
B1|what is the purpose of your visit
A2|where is the departure gate
A2|I lost my suitcase
A2|is this the line for security
A2|I need to change my seat
A2|what time does boarding start
A2|where can I find a trolley
A2|is my flight on time
A2|where is the arrivals hall
A2|where do I check in
A2|my flight leaves at noon"""),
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
B1|could you wake me up at seven
B1|I would like to check in, please
B1|my key card is not working
A2|could we get fresh towels
B2|can you store my luggage for a few hours
B1|do you have any vacant rooms
B1|how much is a room per night
A2|what time is breakfast served
A2|where is the elevator
B1|can I get an extra key card
B2|there is no hot water in the shower
B1|could you clean the room, please
B2|can I extend my stay by one night
B1|can I request a late check-out
B1|how much is the monthly rent
A2|is the apartment furnished
A2|can I schedule a viewing
A2|how long is the lease
A2|when can I move in
A2|the sink is leaking
B1|who do I contact for maintenance
B1|does the building have an elevator
B1|is it in a quiet neighborhood
B1|what floor is the apartment on
A2|the heater needs repairing
A2|the neighborhood is very family-friendly
A2|everything is within walking distance
A2|I have a booking for tonight
A2|could I have a wake-up call
A2|could I have another towel
A2|can I leave my bag here
A2|could I have a quieter room
A2|could I have extra pillows"""),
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
B1|can I take pictures here
B1|what are the must-see places here
B1|what time does the museum open
A2|is photography allowed here
B1|could you take a photo of us
B2|do you have a map of the city
B1|how much is the entrance fee
A2|this view is breathtaking
A2|where can I buy souvenirs
B1|where is the tourist information center
B1|is there a discount for students
A2|are audio guides available
B1|where is the nearest rest area
B1|is this area safe to walk around
B1|we are visiting for three days
B1|I really enjoyed visiting this city
A2|what is that building called
A2|can I take photos here
A2|is the guided tour worth it
A2|where is the best viewpoint
A2|how old is this place
A2|is it open on sundays
A2|are there tickets left
A2|what is this place famous for
A2|is there an audio guide
A2|how long is the tour
A2|is this a good place for photos"""),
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
B1|please call me back later
A2|I have a tight deadline
A2|let me check my schedule
B1|I am working from home today
B1|could you give me an update
B2|I will get back to you on that
A2|let us touch base later
A2|can you handle this task
B1|I need to take a day off
A2|great job on the project
B1|what is our top priority today
A2|let us divide the tasks
B1|I am working on the report
B1|please send me the final version
A2|we are ahead of schedule
A2|let us double-check the details
B2|I will take care of it right away
B1|who is in charge of this project
B1|thank you for your hard work
B1|tell me a little about yourself
B1|why do you want to work here
A2|what are your greatest strengths
B1|I have five years of experience
B2|I am a fast learner and a team player
A2|how do you handle pressure
A2|when can you start
B1|do you have any questions for us
A2|thank you for the opportunity
A2|walk me through your resume
A2|what are your career goals
A2|what is your biggest achievement
B1|why did you leave your last job
B2|what skills can you bring to this role
A2|I am very detail-oriented
A2|I enjoy solving complex problems
B1|how soon will I hear back
B2|what does a typical day look like here
B1|I am available to start next month
A2|let me forward the email
B1|can you review my draft
B1|I will update the schedule
A2|I need more time for this
A2|where is the meeting room
B1|please share the document with the team
A2|I will send it by evening
A2|I am in a meeting right now
B1|let me check my calendar
B1|I will get back to you shortly
A2|I am working on it now"""),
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
B1|let us take a short break
A2|let us get started
A2|let us review today's agenda
A2|you are on mute
A2|does anyone have any questions
A1|to sum up
B1|let us schedule a follow-up meeting
B1|I will send the meeting notes shortly
A2|can everyone hear me clearly
A2|let us stay on topic
A2|could you clarify that point
B1|let us look at the numbers
B1|as you can see on this chart
B1|let us wrap up the meeting
A2|what are our next steps
A2|let us assign action items
B1|thank you for your valuable input
B1|let us start with the agenda
B1|I will take notes today
B1|thanks everyone for joining
B1|let us hear everyone's ideas
B1|let us schedule the next meeting
B1|could you repeat the question"""),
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
A2|please listen carefully
A2|what is your major
B1|I am preparing for my exams
B1|I did not understand this part
A2|when is the assignment due
B1|let us study together at the library
A2|can I borrow your notes
A2|I passed the exam
A2|how do you pronounce this
A2|I am graduating this year
A2|which courses are you taking
B1|I need to finish my research paper
B2|please raise your hand if you have a question
B1|let us review the last chapter
B2|I got a high grade on the test
A1|is attendance mandatory
A2|where is the lecture hall
B1|can I ask a question after class
A2|I forgot my notebook
A2|when is the next lesson
A2|may I go to the restroom
A2|I did not finish my work
A2|can you check my answer
A2|can you give me an example
A2|I need some help with this
A2|could you repeat the question please"""),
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
B1|how do you say thanks in your language
A2|could you say that again
A2|what does that mean
A2|can you spell that for me
A2|I am still learning
A2|can you write it for me
A2|can you repeat that more slowly
A2|how do you say thank you here"""),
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
A2|my tooth hurts
B1|I need to see a doctor
B1|I have a fever and a cough
B1|take it twice a day after meals
A2|I have a sore throat
A2|I have a toothache
A2|please take a deep breath
B1|you need to get plenty of rest
A2|drink plenty of water
A2|my back hurts a lot
A2|it hurts when I move
A2|I have been sneezing all day
A2|I feel very tired
A2|I have a runny nose
A2|I need to lie down
A2|I have a stomachache"""),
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
A2|do you have cough syrup
B1|do I need a prescription for this
B1|how often should I take this medicine
B1|I would like to book an appointment
A2|where is the nearest pharmacy
B1|how long have you had these symptoms
A2|is this safe for children
A2|how many tablets should I take
A2|do I need to take it with food
A2|do you have vitamins
A2|can you recommend something
A2|do you have something for pain
A2|do you have eye drops"""),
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
A2|please come quickly
A2|I lost my passport
A2|my wallet was stolen
A2|there has been an accident
A2|where is the emergency exit
A2|please call the fire department
A1|someone is injured
A1|is everyone okay
A2|I need urgent assistance
B1|where is the nearest police station
A2|my phone was stolen
A2|please evacuate the building
B1|do you have a first-aid kit
A1|watch your step
A2|please keep a safe distance
A2|I need help now
A2|please call the police
A2|I have lost my wallet
A2|someone fainted here
A2|I need a doctor immediately"""),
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
B1|I cannot talk right now
A2|hold on a moment, please
A2|can I leave a message
A2|sorry, you are breaking up
A2|I can barely hear you
B1|I think you have the wrong number
B2|I will call you back in ten minutes
B1|speaking, how can I help you
B1|please transfer me to customer service
B2|let me call you from a better spot
A2|sorry, we got disconnected
A2|thank you for calling
A2|I missed your call earlier
B1|can I confirm your phone number
B2|I will text you the details after this call
A2|could I speak to the person in charge
A2|I am calling about my booking
A2|please hold the line
A2|could you call me back later
A2|who is calling please
A2|please call me back
A2|I will call you in the evening"""),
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
B1|sorry for the late reply
B1|I hope this email finds you well
A2|please find the file attached
B2|let me know if you need anything else
B1|looking forward to hearing from you
A2|thanks for your quick reply
A2|sorry for the late response
A2|just a quick reminder
B1|feel free to reach out anytime
A2|thank you for reaching out
B1|please confirm receipt of this email
A1|as discussed earlier
A1|for your information
B2|please let me know what works for you
B2|I have copied my colleague on this email
A2|please review the document below
B1|let us keep this thread updated
B2|I will get back to you by tomorrow
A2|I will text you later
A2|did you get my message
A2|send me a message when you arrive
A2|I will send you a photo
A2|please reply when you can
A2|check your email
A2|let me know when you are home
A2|I will message you tonight
A2|send me the address
A2|I will let you know by message"""),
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
B1|please update the app
A2|my phone battery is dead
B2|do you have a charger I can borrow
B1|the internet is really slow today
A2|I lost my wi-fi connection
A2|have you tried restarting it
A1|my laptop froze
B1|can you send me the link
B1|make sure to back up your files
A2|the app needs an update
A2|my storage is almost full
B1|how do I connect to the wi-fi
A2|click on the download button
B1|please share the file with me
A2|the screen is too bright
B1|put your phone on silent mode
A2|I received a notification
A2|log in to your account
A2|remember to log out
A2|use a strong password
A2|my phone battery is low
A2|the screen is frozen
A2|how do I reset the password
A2|the sound is not working
A2|can you restart the computer
A2|I cannot open the file
A2|please update the software
A2|the connection is very slow
A2|how do I turn this on
A2|how do I connect to the printer"""),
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
B1|I feel relaxed
B1|I am really excited about this
A2|I am exhausted today
B1|I am a bit stressed out
B1|it does not matter to me
B1|I am really grateful for this
B1|I am a little worried about it
A2|that is a huge relief
B1|I am glad to hear that
A2|I was really surprised
A2|it makes me very happy
B1|I feel much more confident now
A2|I feel great today
A2|I am so tired
A2|that makes me happy
A2|I am very surprised
A2|I feel a bit lonely
A2|I am really looking forward to it
A2|I feel calm and relaxed
A2|I am feeling a bit down
A2|I am really excited"""),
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
B1|I have no preference
A2|I think I am lost
B1|what do you think about this
A2|from my point of view
A2|if you ask me
A2|you are absolutely right
A1|exactly
A1|good point
B1|I am not so sure about that
A1|I respectfully disagree
A2|that is not true
A2|let us agree to disagree
A2|it depends on the situation
B1|that is a very fair point
A2|I could not agree more
B1|I am with you on that
B1|that makes a lot of sense
B1|I am afraid I do not agree
B1|I see it a bit differently
A1|on the contrary
A2|that is worth considering
B1|let us look at both sides
B1|in my opinion it is a good idea
B1|I have mixed feelings about it
B1|that is a matter of taste
A2|I prefer tea to coffee
B1|that is exactly what I think
B2|I see where you are coming from
B1|I think we should wait
B1|that is a good question"""),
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
B1|we meet every week
A2|do you have any siblings
A2|I am an only child
B1|we have been friends for years
A2|I really miss you
B1|you can always count on me
B1|are we still on for tonight
B1|thanks for always being there for me
B1|say hello to everyone for me
B1|I have two brothers and one sister
A2|my parents live nearby
B1|we are having a family gathering
B1|let us visit them this weekend
B1|I am glad we stayed in touch
B1|let us invite them over for dinner
A2|family always comes first
A2|we should meet up soon
A2|you are a great friend
A2|I miss you
A2|I had a lot of fun
A2|what are your friends like
A2|I will introduce you to my friends
A2|let us stay in touch
A2|thanks for being my friend
A2|I trust you
A2|we have known each other for years
A2|let us do something fun together"""),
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
B1|let us go together
A2|would you like to join us
A2|are you free on saturday
A2|let us have dinner together
A2|I would love to come
A2|thank you, but I cannot make it
A2|what time should I come
A2|can I bring something
A2|come over for coffee
A2|you are welcome to join
A2|I will be happy to come
A2|would you like to have lunch with me
A2|I would like to invite you"""),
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
B1|we have plenty of time
A2|what is today's date
B1|I will be there on time
B1|I am running a bit late
A1|take your time
A1|just a second
A2|I will be right back
A2|how long will it take
A2|are you free tomorrow
A2|as soon as possible
A2|what day is it today
A2|it is half past three
A2|it takes about twenty minutes
B1|let us reschedule for next week
B1|we are running out of time
A2|what time does it open
A2|the day after tomorrow
A2|a few days ago
A2|in a couple of hours
A2|what time is it now
A2|I will be there at noon
A2|I am free after lunch
A2|what are you doing tonight
A2|see you at the usual time
A2|I am free tomorrow morning
A2|let us meet next week
A2|I will arrive a little early"""),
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
B1|it is very humid
B1|what is the weather like today
A2|it is a beautiful day
A2|it is boiling hot today
A2|it is freezing cold outside
B2|it looks like it is going to rain
A2|it is pouring outside
A2|it is very windy today
B1|what is the temperature right now
A2|do not forget your umbrella
B1|hopefully, it will clear up soon
B1|what is the forecast for tomorrow
A2|it is sunny and warm
A2|it is a bit chilly
A2|it is cloudy today
A2|it is really humid today
A2|there is thick fog outside
A2|it is snowing heavily
A2|there is a storm coming
B1|dress warmly, it is cold outside
A2|let us stay indoors today
A2|it is very windy
A2|it might snow tomorrow
A2|bring an umbrella
A2|it is warm and humid
A2|the sky is clear tonight
A2|it is freezing outside
A2|it is getting cloudy
A2|the rain has stopped
A2|it feels like autumn
A2|it is a bit chilly today"""),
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
A2|please clean the table
B1|did you lock the front door
B1|I need to do the laundry
B1|could you take out the trash
B1|let us tidy up the living room
B1|I am going to sweep the floor
A2|could you water the plants
A2|I forgot my keys inside
A2|let us organize the closet
B1|I need to iron my clothes
A2|what is for dinner tonight
B1|can you give me the recipe
B1|put the groceries in the fridge
A2|chop the onions finely
B1|let it simmer for ten minutes
A2|turn off the stove
A2|I need to cook dinner
A2|could you close the door
A2|let us do the dishes
A2|please wipe the table
A2|who is cooking tonight
A2|I will water the plants
A2|let us tidy up together
A2|could you turn on the heating"""),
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
A2|I have lunch at noon
B1|I wake up at seven every morning
B1|I am getting ready for work
B2|I am going to take a quick nap
B1|I am heading to bed now
B1|I need to make my bed
B1|set the alarm for six o'clock
A2|have a restful sleep
A2|do you work out regularly
B1|I am going to the gym
A2|I go jogging every morning
B1|do not forget to warm up first
A2|what is your favorite sport
B1|who won the match last night
A2|what was the final score
A2|my muscles are really sore
A2|remember to stretch after exercising
A2|stay hydrated during your workout
B1|let us play a game of football
B1|the match ended in a draw
B1|swimming is great for your back
B1|take a short rest between sets
B1|what kind of movies do you like
B1|can you recommend a good book
B1|what are you watching these days
A1|no spoilers, please
A2|I am really into photography
A2|I love listening to podcasts
B1|let us go to the cinema tonight
A2|that movie was worth watching
B1|I enjoy traveling and exploring new places
A2|I enjoy reading history books
A2|do you like outdoor activities
B1|let us go hiking this weekend
B1|I am learning a new language
A2|gardening helps me relax
B2|let us go for a picnic in the park
A2|I like solving puzzles
A2|what is your favorite hobby
B1|I spend my weekends with family
A2|that documentary was very informative
B1|I am looking for a two-bedroom apartment
A2|I usually wake up early
A2|I take a shower every morning
A2|I brush my teeth twice a day
A2|I go to work by bus
A2|I eat lunch at noon
A2|I go for a walk after dinner
A2|I read before going to sleep
A2|I tidy my desk every day
A2|I drink water all day
A2|I turn off the lights at night
A2|I usually go to bed early
A2|I have breakfast every morning"""),
 ]),
]
