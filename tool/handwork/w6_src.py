"""Wave-6 source: new English phrases written for the rest of the 1200 target, per section id (spec rows 'LEVEL|phrase')."""
ROWS = {
'hello_bye': """A1|have a good trip
A2|it was great seeing you
A2|say hi to your family for me
A1|see you on monday
A2|I have to go now
A2|nice talking with you
A1|until tomorrow
A2|I will see you around
A2|have a safe trip home
A2|it was nice to see you""",
'intro': """A2|I come from a small town
A2|I work as a teacher
A2|this is my first time here
B1|I have been living here for a year
A2|what languages do you speak
A2|nice to meet you too
A1|this is my colleague
A2|I am here on holiday
A2|I am a student here
A2|where are you from""",
'smalltalk': """A2|how was your weekend
A2|did you sleep well
A2|what are your plans for today
B1|I have not seen you in ages
A2|it is a lovely day today
A2|do you come here often
B1|how is your family doing
A2|what a small world
A2|what do you like to do
A2|how was your day""",
'wishes': """A2|good luck with your exam
A2|I hope you feel better soon
A2|have a safe flight
B1|I wish you all the best
A2|enjoy your meal
A2|happy birthday to you
A2|congratulations on your graduation
A2|have a wonderful holiday
A2|best wishes for the new year
A2|enjoy your trip""",
'thanks': """A2|thank you for your patience
A2|thanks for the lift
B1|I appreciate your kind words
A2|thank you for the invitation
A2|thanks a lot for dinner
B1|thank you for taking the time
A2|that was very thoughtful of you
A1|many thanks
A2|thank you for coming
A2|thanks for your advice""",
'sorry': """A2|sorry for the delay
A2|sorry to bother you
A2|my apologies for the mix-up
A2|I did not hear you properly
B1|please excuse my late reply
A2|sorry, I made a mistake
A2|excuse me for a moment
A1|pardon me
A2|sorry for the noise
A2|I am sorry to keep you waiting""",
'request': """A2|could you help me with this
A2|could you speak more slowly
A2|could you write it down for me
A2|could you open the window
A2|would you mind waiting a moment
A2|please turn down the volume
A2|can you show me how it works
A2|could I ask you something
A2|could you pass the salt
A2|please give me a hand""",
'reply': """A2|of course, no problem
A2|I would be happy to
A2|that sounds good to me
A2|I am afraid I cannot
A1|sure thing
A2|let me check for you
A2|I will let you know
A2|not at the moment
A2|I will think about it
A2|that works for me""",
'formal': """B1|thank you for your prompt reply
B1|I am writing to inquire about this
B1|please find the attached document
B2|we would be grateful for your assistance
B1|I look forward to your response
B1|I am available at your convenience
B2|please accept our sincere apologies
B1|kindly confirm your attendance
B1|thank you for your cooperation
B2|we regret any inconvenience caused""",
'shop_find': """A2|where is the fitting room
A2|do you sell phone cases
A2|which aisle has the rice
A2|is this item in stock
A2|where can I find the dairy products
A2|is there a pharmacy nearby
A2|where do I find the cashier
A2|do you have a bigger one
A2|where are the shopping bags
A2|is there a supermarket nearby""",
'shop_price': """A2|that is a bit expensive
A2|is there a cheaper option
A2|does it include delivery
A2|what is the final price
A2|is this on sale
B1|can you give me a better price
A2|how much for two of them
A2|is there a discount today
A2|that is a fair price
A2|is that the best price""",
'shop_try': """A2|can I try this on
A2|it fits me perfectly
A2|do you have a smaller size
A2|it is too loose
A2|I like the color
A2|do you have it in black
A2|these shoes are very comfortable
B1|it does not suit me
A2|it is a little short
A2|do you have this in blue""",
'shop_pay': """A2|can I pay by card
A2|do you accept cash
A2|I would like a bag, please
A2|please keep the change
A2|where do I pay
A2|can I get a gift receipt
B1|could you wrap it as a gift
A2|I will take it
A2|can I pay at the counter
A2|do you have a bag for this""",
'eat_table': """A2|a table for two, please
A2|do you have a free table
A2|can we sit outside
A2|we have a reservation
A2|could we have a quieter table
A2|is this seat taken
A2|can we sit by the window
A2|we are a group of five
A2|how long is the wait
A2|can we move to another table""",
'eat_order': """A2|what do you recommend
A2|I will have the soup
A2|could I have some water
A2|I would like it without onions
A2|what is today's special
A2|can I have the same
A2|we are ready to order
A2|could we get some more bread
A2|is it served with rice
A2|that is all, thank you""",
'eat_diet': """A2|I am vegetarian
A2|does this contain nuts
A2|I cannot eat dairy
A2|is this dish spicy
A2|do you have gluten-free options
A2|I am allergic to shellfish
A2|please no sugar
A2|is this suitable for children
A2|does it contain eggs
A2|I prefer less salt""",
'eat_bill': """A2|could we have the bill, please
A2|let us split the bill
A2|is service included
A2|I will pay for this one
A2|everything was delicious
A2|could I get a receipt
A2|the meal was excellent
A2|we would like to pay now
A2|please bring the check
A2|thank you, it was lovely""",
'dir_ask': """A2|is it far from here
A2|which way is the station
A2|go straight ahead
A2|it is on your left
A2|can you show me on the map
A2|how long does it take on foot
A2|I think I am lost
A2|is there a shortcut
A2|is it near the square
A2|it is on your right""",
'transport': """A2|where does this bus stop
A2|is this the right platform
A2|what time is the last train
A2|how much is a day ticket
A2|does this train stop at the airport
A2|please wake me at the next stop
A2|can you call me a taxi
B1|how often do the buses run
A2|which line goes downtown
A2|do I need to change trains""",
'airport': """A2|where is the departure gate
A2|my flight is delayed
A2|I lost my suitcase
A2|where is baggage claim
A2|is this the line for security
A2|I need to change my seat
A2|what time does boarding start
A2|where can I find a trolley
A2|is my flight on time
A2|where is the arrivals hall""",
'hotel': """A2|I have a booking for tonight
A2|what time is breakfast served
A2|could I have a wake-up call
A2|the room is too noisy
A2|could I have another towel
A2|please call me a taxi
A2|can I leave my bag here
A2|is breakfast included
A2|what is the wi-fi password
A2|could I have a quieter room""",
'sights': """A2|what is that building called
A2|can I take photos here
A2|is the guided tour worth it
A2|where is the best viewpoint
A2|how old is this place
A2|is it open on sundays
A2|are there tickets left
A2|what is this place famous for
A2|is there an audio guide
A2|how long is the tour""",
'office': """A2|let me forward the email
B1|can you review my draft
B1|I will update the schedule
A2|the printer is not working
A2|I need more time for this
A2|where is the meeting room
B1|please share the document with the team
A2|I will send it by evening
A2|I am in a meeting right now
B1|let me check my calendar""",
'meeting': """B1|let us start with the agenda
B1|does anyone have questions
B1|I would like to add something
B1|let us move on to the next point
B1|can everyone hear me
B1|I will take notes today
B2|let us summarize the main points
B1|thanks everyone for joining
B1|let us hear everyone's ideas
B1|could you share your screen""",
'class': """A2|could you explain that again
A2|I forgot my notebook
A2|what is the homework
A2|when is the next lesson
A2|may I go to the restroom
A2|I did not finish my work
A2|can you check my answer
A2|what does this word mean
A2|may I ask a question
A2|can you give me an example""",
'language_help': """A2|how do you say this in english
A2|I do not understand
A2|could you say that again
A2|please speak slowly
A2|what does that mean
A2|how do you pronounce this word
A2|can you spell that for me
A2|is there someone who speaks my language
A2|I am still learning
A2|can you write it for me""",
'pain': """A2|I have a headache
A2|my stomach hurts
A2|I feel dizzy
A2|my back hurts a lot
A2|I have a sore throat
A2|it hurts when I move
A2|I have been sneezing all day
A2|I feel very tired
A2|my leg hurts
A2|I have a runny nose""",
'pharmacy': """A2|do you have something for a cold
A2|I need a bandage
A2|is this safe for children
A2|how many tablets should I take
A2|do I need to take it with food
A2|do you have cough syrup
A2|I need something for a headache
A2|how long should I take it
A2|do you have vitamins
A2|can you recommend something""",
'emergency': """A2|please call an ambulance
A2|I need help now
A2|there is a fire
A2|someone is hurt
A2|where is the nearest hospital
A2|please call the police
A2|I have lost my wallet
A2|my phone was stolen
A2|please stay calm
A2|someone fainted here""",
'call': """A2|could I speak to the person in charge
A2|I am calling about my booking
A2|please hold the line
A2|the line is busy
A2|could you call me back later
A2|I cannot hear you well
A2|sorry, you are breaking up
A2|can I leave a message
A2|who is calling please
A2|I will call you tomorrow""",
'message': """A2|I will text you later
A2|did you get my message
A2|sorry for the late reply
A2|send me a message when you arrive
A2|I will send you a photo
A2|please reply when you can
A2|check your email
A2|let me know when you are home
A2|I will message you tonight
A2|thanks for your message""",
'tech': """A2|my phone battery is low
A2|the screen is frozen
A2|how do I reset the password
A2|the sound is not working
A2|can you restart the computer
A2|I cannot open the file
A2|the app keeps crashing
A2|please update the software
A2|the connection is very slow
A2|how do I turn this on""",
'feel': """A2|I feel great today
A2|I am a little nervous
A2|I am so tired
A2|that makes me happy
A2|I feel much better now
A2|I am proud of you
A2|I am very surprised
A2|I feel a bit lonely
A2|I am really looking forward to it
A2|I feel calm and relaxed""",
'opinion': """B1|in my opinion it is a good idea
B1|I have mixed feelings about it
B1|that is a matter of taste
B1|I would rather stay home
A2|I prefer tea to coffee
B1|it depends on the situation
B1|that is exactly what I think
B2|I see where you are coming from
B1|I think we should wait
B1|that is a good question""",
'friends': """A2|we should meet up soon
A2|you are a great friend
A2|I miss you
A2|let us catch up soon
A2|I had a lot of fun
A2|what are your friends like
A2|I will introduce you to my friends
A2|let us stay in touch
A2|thanks for being my friend
A2|I trust you""",
'invite': """A2|would you like to join us
A2|are you free on saturday
A2|let us have dinner together
A2|I would love to come
A2|thank you, but I cannot make it
A2|what time should I come
A2|can I bring something
A2|come over for coffee
A2|you are welcome to join
A2|I will be happy to come""",
'time_plans': """A2|what time is it now
A2|I will be there at noon
A2|let us meet at six
A2|how long will it take
A2|I am free after lunch
A2|I am busy this afternoon
A2|what are you doing tonight
A2|see you at the usual time
A2|I am free tomorrow morning
A2|let us meet next week""",
'weather': """A2|it is sunny today
A2|it is very windy
A2|it might snow tomorrow
A2|bring an umbrella
A2|it is warm and humid
A2|the sky is clear tonight
A2|it is freezing outside
A2|what a beautiful day
A2|it is getting cloudy
A2|the rain has stopped""",
'home_talk': """A2|I need to cook dinner
A2|please turn off the light
A2|could you close the door
A2|dinner is ready
A2|let us do the dishes
A2|I am home
A2|please wipe the table
A2|who is cooking tonight
A2|please take off your shoes
A2|I will water the plants""",
'routine_talk': """A2|I usually wake up early
A2|I take a shower every morning
A2|I brush my teeth twice a day
A2|I go to work by bus
A2|I eat lunch at noon
A2|I go for a walk after dinner
A2|I read before going to sleep
A2|I tidy my desk every day
A2|I drink water all day
A2|I turn off the lights at night""",
}

_EXTRA = {
'hello_bye': ["A2|it was lovely to meet you", "A2|enjoy the rest of your day"],
'intro': ["A2|I live near the city center", "A2|I am learning english"],
'smalltalk': ["A2|what do you do on weekends", "B1|have you been to this area before"],
'wishes': ["A2|have fun at the party", "B1|I hope everything goes well"],
'thanks': ["A2|thanks for helping me out", "B1|I am thankful for your support"],
'sorry': ["A2|I am sorry about yesterday", "B1|it was my fault"],
'request': ["A2|could you keep an eye on my bag", "A2|could you hold this for me"],
'reply': ["A2|I will do my best", "A2|I am not sure yet"],
'formal': ["B1|thank you for your understanding", "B2|please let us know if you need anything else"],
'shop_find': ["A2|where can I find the batteries", "A2|do you sell umbrellas"],
'shop_price': ["A2|how much is this one", "A2|do you have a student discount"],
'shop_try': ["A2|where can I try this on", "A2|it is just right"],
'shop_pay': ["A2|can I get a bag for this", "A2|I will pay in cash"],
'eat_table': ["A2|is there a table for four", "A2|we would like a table near the window"],
'eat_order': ["A2|could I see the menu again", "A2|I would like the fish, please"],
'eat_diet': ["A2|I do not eat meat", "A2|is there anything without garlic"],
'eat_bill': ["A2|can we have separate bills", "A2|the food was very tasty"],
'dir_ask': ["A2|is it a long walk", "A2|where is the nearest exit"],
'transport': ["A2|which bus goes to the museum", "A2|where do I get off"],
'airport': ["A2|where do I check in", "A2|my flight leaves at noon"],
'hotel': ["A2|could I have extra pillows", "A2|what time is check-out"],
'sights': ["A2|where can I buy tickets", "A2|is this a good place for photos"],
'office': ["B1|I will get back to you shortly", "A2|I am working on it now"],
'meeting': ["B1|let us schedule the next meeting", "B1|could you repeat the question"],
'class': ["A2|I need some help with this", "A2|could you repeat the question please"],
'language_help': ["A2|can you repeat that more slowly", "A2|how do you say thank you here"],
'pain': ["A2|I need to lie down", "A2|I have a stomachache"],
'pharmacy': ["A2|do you have something for pain", "A2|do you have eye drops"],
'emergency': ["A2|I need a doctor immediately", "A2|there has been an accident"],
'call': ["A2|please call me back", "A2|I will call you in the evening"],
'message': ["A2|send me the address", "A2|I will let you know by message"],
'tech': ["A2|the wi-fi is not working", "A2|how do I connect to the printer"],
'feel': ["A2|I am feeling a bit down", "A2|I am really excited"],
'opinion': ["B1|I completely agree with you", "B1|I do not think so"],
'friends': ["A2|we have known each other for years", "A2|let us do something fun together"],
'invite': ["A2|would you like to have lunch with me", "A2|I would like to invite you"],
'time_plans': ["A2|what time does it start", "A2|I will arrive a little early"],
'weather': ["A2|it feels like autumn", "A2|it is a bit chilly today"],
'home_talk': ["A2|let us tidy up together", "A2|could you turn on the heating"],
'routine_talk': ["A2|I usually go to bed early", "A2|I have breakfast every morning"],
}
for _k, _v in _EXTRA.items():
    ROWS[_k] += '\n' + '\n'.join(_v)
