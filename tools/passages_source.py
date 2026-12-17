"""Daily passages and their questions. Edit here, then run tools/build_passages.py.

Each passage: (title, book number, chapter, first verse, last verse, [questions])
Each question: (question, right answer, [three wrong answers], verse, proof)
`proof` must be an exact phrase from that King James verse. The build stops if it is not.
"""

PASSAGES = [
 ("The Lord is my shepherd", 19, 23, 1, 6, [
  ("What does the shepherd lead him beside?", "Still waters", ["A great city", "A high wall", "An open gate"], 2, "beside the still waters"),
  ("Why does the writer fear no evil?", "God is with him", ["The valley is short", "He has an army", "He knows the way"], 4, "for thou art with me"),
  ("What follows him all the days of his life?", "Goodness and mercy", ["Gold and silver", "Fear and doubt", "Songs and dancing"], 6, "goodness and mercy shall follow me")]),
 ("New every morning", 25, 3, 21, 26, [
  ("Why are we not consumed?", "Because of the Lord's mercies", ["Because we are strong", "Because we worked hard", "Because enemies left"], 22, "It is of the LORD'S mercies that we are not consumed"),
  ("How often are his compassions new?", "Every morning", ["Every year", "Every seventh day", "Once in a lifetime"], 23, "They are new every morning"),
  ("What is good for a person to do?", "Hope and quietly wait", ["Hurry and worry", "Argue and complain", "Hide and forget"], 26, "hope and quietly wait for the salvation of the LORD")]),
 ("Up before day", 41, 1, 35, 39, [
  ("When did Jesus get up?", "A great while before day", ["At noon", "After sunset", "When the disciples woke him"], 35, "a great while before day"),
  ("What did he do in the solitary place?", "He prayed", ["He slept", "He built an altar", "He fished"], 35, "and there prayed"),
  ("What did he say he came to do?", "Preach in the next towns", ["Rest for a season", "Return to Nazareth", "Meet the governor"], 38, "Let us go into the next towns, that I may preach there also")]),
 ("Do not worry", 40, 6, 25, 34, [
  ("Who feeds the birds of the air?", "Your heavenly Father", ["The farmers", "The angels", "The king"], 26, "your heavenly Father feedeth them"),
  ("Whose glory did not match the lilies?", "Solomon's", ["David's", "Pharaoh's", "Moses'"], 29, "Solomon in all his glory was not arrayed like one of these"),
  ("What should we seek first?", "The kingdom of God", ["Food and clothing", "A long life", "A good name"], 33, "seek ye first the kingdom of God")]),
 ("Renewed strength", 23, 40, 28, 31, [
  ("What does the everlasting God never do?", "Faint or grow weary", ["Speak", "Listen", "Create"], 28, "fainteth not, neither is weary"),
  ("Who gets renewed strength?", "Those who wait upon the Lord", ["The fastest runners", "The youngest", "The richest"], 31, "they that wait upon the LORD shall renew their strength"),
  ("They shall mount up with wings like what?", "Eagles", ["Doves", "Angels", "Sparrows"], 31, "mount up with wings as eagles")]),
 ("Think on these things", 50, 4, 4, 9, [
  ("What are we told to do always?", "Rejoice in the Lord", ["Stay silent", "Fast", "Travel"], 4, "Rejoice in the Lord alway"),
  ("What should we bring to God in prayer?", "Our requests, with thanksgiving", ["Only our successes", "A list of enemies", "Nothing at all"], 6, "with thanksgiving let your requests be made known unto God"),
  ("What will keep our hearts and minds?", "The peace of God", ["A strong will", "A full house", "Good advice"], 7, "the peace of God, which passeth all understanding")]),
 ("Strong and courageous", 6, 1, 6, 9, [
  ("How often should he meditate on the book of the law?", "Day and night", ["Once a week", "Only in battle", "Once a year"], 8, "thou shalt meditate therein day and night"),
  ("What was he told not to turn from?", "The law", ["The river", "The mountain", "His tent"], 7, "turn not from it to the right hand or to the left"),
  ("Why should he not be afraid?", "God is with him wherever he goes", ["The enemy had fled", "He had many chariots", "The land was empty"], 9, "the LORD thy God is with thee whithersoever thou goest")]),
 ("Where does my help come from?", 19, 121, 1, 8, [
  ("Where does help come from?", "The Lord, who made heaven and earth", ["The hills", "The king", "Strong friends"], 2, "My help cometh from the LORD, which made heaven and earth"),
  ("What will the one who keeps Israel never do?", "Slumber or sleep", ["Speak", "Rejoice", "Forgive"], 4, "shall neither slumber nor sleep"),
  ("For how long will the Lord keep you?", "For evermore", ["Until evening", "For seven years", "Until harvest"], 8, "even for evermore")]),
 ("God so loved the world", 43, 3, 16, 21, [
  ("What did God give because he loved the world?", "His only begotten Son", ["A new law", "A great prophet's staff", "A golden crown"], 16, "he gave his only begotten Son"),
  ("Why did God send his Son into the world?", "To save the world", ["To condemn the world", "To rule an army", "To build a temple"], 17, "that the world through him might be saved"),
  ("What did people love instead of light?", "Darkness", ["Money", "Music", "Travel"], 19, "men loved darkness rather than light")]),
 ("Nothing can separate us", 45, 8, 35, 39, [
  ("What are we through him who loved us?", "More than conquerors", ["Strangers", "Servants of fear", "Barely survivors"], 37, "we are more than conquerors through him that loved us"),
  ("What can separate us from God's love?", "Nothing at all", ["Death", "Angels", "Things to come"], 39, "shall be able to separate us from the love of God"),
  ("Where is this love of God found?", "In Christ Jesus our Lord", ["In hard work", "In a holy city", "In old songs"], 39, "which is in Christ Jesus our Lord")]),
 ("Love is kind", 46, 13, 4, 8, [
  ("Which word describes charity, or love?", "Kind", ["Proud", "Jealous", "Easily provoked"], 4, "Charity suffereth long, and is kind"),
  ("What does love rejoice in?", "The truth", ["Winning", "Iniquity", "Praise"], 6, "rejoiceth in the truth"),
  ("What does love never do?", "Fail", ["Hope", "Endure", "Believe"], 8, "Charity never faileth")]),
 ("Trust in the Lord", 20, 3, 1, 8, [
  ("What should we not lean on?", "Our own understanding", ["The Lord", "Good friends", "Wise counsel"], 5, "lean not unto thine own understanding"),
  ("What happens when we acknowledge God?", "He directs our paths", ["We never work again", "We become famous", "The road gets longer"], 6, "he shall direct thy paths"),
  ("Where should mercy and truth be written?", "On the table of the heart", ["On the city gate", "On a stone wall", "On a scroll"], 3, "write them upon the table of thine heart")]),
 ("Come and rest", 40, 11, 25, 30, [
  ("Who is invited to come?", "All who labour and are heavy laden", ["Only the wise", "Only the strong", "Only the priests"], 28, "Come unto me, all ye that labour and are heavy laden"),
  ("What does Jesus promise them?", "Rest", ["Riches", "Revenge", "A throne"], 28, "I will give you rest"),
  ("How does he describe his burden?", "Light", ["Heavy", "Secret", "Unfair"], 30, "my burden is light")]),
 ("A clean heart", 19, 51, 7, 13, [
  ("What does David want to be whiter than?", "Snow", ["Wool", "Milk", "Stone"], 7, "I shall be whiter than snow"),
  ("What does he ask God to create in him?", "A clean heart", ["A louder voice", "A longer life", "A new name"], 10, "Create in me a clean heart, O God"),
  ("What does he ask God to restore?", "The joy of his salvation", ["His palace", "His army", "His youth"], 12, "Restore unto me the joy of thy salvation")]),
 ("Salt and light", 40, 5, 13, 16, [
  ("What are believers called in verse 13?", "The salt of the earth", ["The kings of the earth", "The stones of the temple", "The sand of the sea"], 13, "Ye are the salt of the earth"),
  ("What cannot be hid?", "A city set on a hill", ["A coin in a field", "A boat at sea", "A seed in the ground"], 14, "A city that is set on an hill cannot be hid"),
  ("Who should be glorified by our good works?", "Our Father in heaven", ["Ourselves", "Our family", "Our teachers"], 16, "glorify your Father which is in heaven")]),
 ("Our refuge and strength", 19, 46, 1, 11, [
  ("God is a very present help in what?", "Trouble", ["Trade", "Harvest", "Travel"], 1, "a very present help in trouble"),
  ("What are we told to be, so we know he is God?", "Still", ["Busy", "Loud", "Afraid"], 10, "Be still, and know that I am God"),
  ("What does God make cease to the ends of the earth?", "Wars", ["Rivers", "Songs", "Winds"], 9, "He maketh wars to cease unto the end of the earth")]),
 ("In the beginning", 1, 1, 1, 5, [
  ("What moved upon the face of the waters?", "The Spirit of God", ["A great wind of sand", "A flock of birds", "A ship"], 2, "the Spirit of God moved upon the face of the waters"),
  ("What did God speak into being first here?", "Light", ["Man", "Trees", "Fish"], 3, "Let there be light: and there was light"),
  ("What did God call the darkness?", "Night", ["Evil", "Earth", "Sea"], 5, "the darkness he called Night")]),
 ("The true vine", 43, 15, 1, 8, [
  ("Who is the husbandman, the vine's keeper?", "The Father", ["Peter", "The branches", "A hired servant"], 1, "my Father is the husbandman"),
  ("What must a branch do to bear fruit?", "Abide in the vine", ["Grow alone", "Find more rain", "Grow thorns"], 4, "except it abide in the vine"),
  ("What can we do without him?", "Nothing", ["Most things", "Small things", "Only hard things"], 5, "without me ye can do nothing")]),
 ("The fruit of the Spirit", 48, 5, 22, 26, [
  ("Which of these is fruit of the Spirit?", "Longsuffering", ["Envy", "Strife", "Vain glory"], 22, "love, joy, peace, longsuffering"),
  ("What is there against these things?", "No law", ["Many laws", "A heavy tax", "A great army"], 23, "against such there is no law"),
  ("If we live in the Spirit, how should we walk?", "In the Spirit", ["Alone", "In haste", "In pride"], 25, "let us also walk in the Spirit")]),
 ("The armor of God", 49, 6, 10, 17, [
  ("Why put on the whole armor of God?", "To stand against the devil's wiles", ["To win a race", "To impress others", "To go on a journey"], 11, "stand against the wiles of the devil"),
  ("What is the shield?", "Faith", ["Peace", "Truth", "Salvation"], 16, "taking the shield of faith"),
  ("What is the sword of the Spirit?", "The word of God", ["A strong arm", "A loud voice", "A sharp mind"], 17, "the sword of the Spirit, which is the word of God")]),
 ("If any of you lack wisdom", 59, 1, 2, 8, [
  ("What does the testing of faith produce?", "Patience", ["Anger", "Wealth", "Fame"], 3, "the trying of your faith worketh patience"),
  ("What should we do if we lack wisdom?", "Ask God", ["Give up", "Pretend", "Ask no one"], 5, "let him ask of God"),
  ("What is a wavering person like?", "A wave of the sea", ["A tall tree", "A burning lamp", "A locked door"], 6, "he that wavereth is like a wave of the sea")]),
 ("The lost sheep", 42, 15, 3, 7, [
  ("How many sheep did the man have?", "A hundred", ["Ten", "Seven", "A thousand"], 4, "having an hundred sheep"),
  ("What does he do when he finds it?", "Lays it on his shoulders, rejoicing", ["Scolds it", "Sells it", "Leaves it there"], 5, "he layeth it on his shoulders, rejoicing"),
  ("What brings joy in heaven?", "One sinner who repents", ["A full barn", "A long prayer", "A new temple"], 7, "joy shall be in heaven over one sinner that repenteth")]),
 ("Peace, be still", 41, 4, 35, 41, [
  ("Where was Jesus during the storm?", "Asleep on a pillow", ["On the shore", "On a mountain", "Rowing"], 38, "asleep on a pillow"),
  ("What did he say to the sea?", "Peace, be still", ["Rise up", "Come closer", "Turn back"], 39, "Peace, be still"),
  ("What did he ask the disciples?", "Why are ye so fearful?", ["Who are you?", "Where is the boat?", "How far is the shore?"], 40, "Why are ye so fearful?")]),
 ("Like a tree by the water", 19, 1, 1, 6, [
  ("What does the blessed person delight in?", "The law of the Lord", ["The seat of the scornful", "The counsel of the ungodly", "A full table"], 2, "his delight is in the law of the LORD"),
  ("What is this person like?", "A tree planted by rivers of water", ["Chaff in the wind", "A house on sand", "A cloud with no rain"], 3, "like a tree planted by the rivers of water"),
  ("What are the ungodly like?", "Chaff the wind drives away", ["Strong cedars", "Deep wells", "Ripe fruit"], 4, "like the chaff which the wind driveth away")]),
 ("The good Samaritan", 42, 10, 30, 37, [
  ("Who passed by first without helping?", "A priest", ["A Samaritan", "A soldier", "A shepherd"], 31, "there came down a certain priest that way"),
  ("What did the Samaritan feel when he saw the man?", "Compassion", ["Fear", "Anger", "Disgust"], 33, "he had compassion on him"),
  ("What did Jesus tell the listener to do?", "Go and do likewise", ["Go and rest", "Say nothing", "Build an inn"], 37, "Go, and do thou likewise")]),
 ("Plans for good", 24, 29, 10, 13, [
  ("After how many years would God visit them?", "Seventy", ["Seven", "Forty", "Twelve"], 10, "after seventy years be accomplished at Babylon"),
  ("What kind of thoughts does God have toward them?", "Thoughts of peace", ["Thoughts of evil", "No thoughts", "Thoughts of war"], 11, "thoughts of peace, and not of evil"),
  ("How will they find God?", "By searching with all their heart", ["By chance", "By travelling far", "By paying"], 13, "when ye shall search for me with all your heart")]),
 ("What does the Lord require?", 33, 6, 6, 8, [
  ("What has God already shown?", "What is good", ["The last day", "Hidden treasure", "The strongest king"], 8, "He hath shewed thee, O man, what is good"),
  ("What are we to love?", "Mercy", ["Power", "Praise", "Sleep"], 8, "to love mercy"),
  ("How should we walk with God?", "Humbly", ["Proudly", "Secretly", "Quickly"], 8, "walk humbly with thy God")]),
 ("A new creature", 47, 5, 17, 21, [
  ("What is anyone who is in Christ?", "A new creature", ["A perfect judge", "A lonely traveller", "A hired servant"], 17, "he is a new creature"),
  ("What has passed away?", "Old things", ["The heavens", "All sorrow", "The seasons"], 17, "old things are passed away"),
  ("What are we called in verse 20?", "Ambassadors for Christ", ["Soldiers of Rome", "Kings of the earth", "Builders of walls"], 20, "we are ambassadors for Christ")]),
 ("Search me, O God", 19, 139, 1, 10, [
  ("What does God know about David?", "When he sits and when he rises", ["Only his name", "Only his mistakes", "Nothing"], 2, "Thou knowest my downsitting and mine uprising"),
  ("How does David describe this knowledge?", "Too wonderful for him", ["Easy to learn", "Frightening and cruel", "Not important"], 6, "Such knowledge is too wonderful for me"),
  ("What leads him even in the farthest sea?", "God's hand", ["A bright star", "The wind", "A map"], 10, "Even there shall thy hand lead me")]),
 ("I make all things new", 66, 21, 1, 5, [
  ("What will God wipe away?", "All tears", ["All names", "All colours", "All books"], 4, "God shall wipe away all tears from their eyes"),
  ("What will there be no more of?", "Death", ["Light", "Singing", "People"], 4, "there shall be no more death"),
  ("What does the one on the throne say?", "I make all things new", ["I am finished", "Build me a house", "Go back"], 5, "Behold, I make all things new")]),
]
