"""Daily passages and their questions. Edit here, then run tools/build_passages.py.

Each passage: (title, book number, chapter, first verse, last verse, [questions])
Each question: (question, right answer, [three wrong answers], verse, BSB proof, KJV proof)
The app offers the Berean Standard Bible (default) and the King James Version, so every
question and answer is written in plain modern English and must be true in both.
Each proof must be an exact phrase from that verse in that translation. The build stops if not.
"""

PASSAGES = [
 ('The Lord is my shepherd', 19, 23, 1, 6, [
  ('What does the shepherd lead him beside?', 'Calm waters', ['A great city', 'A high wall', 'An open gate'], 2, 'beside quiet waters', 'beside the still waters'),
  ('Why does the writer fear no evil?', 'God is with him', ['The valley is short', 'He has an army', 'He knows the way'], 4, 'for You are with me', 'for thou art with me'),
  ('What follows him all the days of his life?', 'Goodness and mercy', ['Gold and silver', 'Fear and doubt', 'Songs and dancing'], 6, 'goodness and mercy will follow me', 'goodness and mercy shall follow me')]),
 ('New every morning', 25, 3, 21, 26, [
  ('Why are we not consumed?', "The Lord's mercies never fail", ['We are strong', 'We worked hard', 'Our enemies left'], 22, 'we are not consumed, for His mercies never fail', "It is of the LORD'S mercies that we are not consumed"),
  ('How often are his mercies new?', 'Every morning', ['Every year', 'Every seventh day', 'Once in a lifetime'], 23, 'They are new every morning', 'They are new every morning'),
  ('What is good for a person to do?', 'Wait quietly for the Lord', ['Hurry and worry', 'Argue and complain', 'Hide and forget'], 26, 'It is good to wait quietly for the salvation of the LORD', 'hope and quietly wait for the salvation of the LORD')]),
 ('Up before day', 41, 1, 35, 39, [
  ('When did Jesus get up?', 'Early, while it was still dark', ['At noon', 'After sunset', 'When the disciples woke him'], 35, 'while it was still dark, Jesus got up', 'a great while before day'),
  ('What did he do in the solitary place?', 'He prayed', ['He slept', 'He built an altar', 'He fished'], 35, 'to a solitary place to pray', 'and there prayed'),
  ('What did he say he came to do?', 'Preach in the nearby towns', ['Rest for a season', 'Return to Nazareth', 'Meet the governor'], 38, 'Let us go on to the neighboring towns so I can preach there as well', 'Let us go into the next towns, that I may preach there also')]),
 ('Do not worry', 40, 6, 25, 34, [
  ('Who feeds the birds of the air?', 'Your heavenly Father', ['The farmers', 'The angels', 'The king'], 26, 'your heavenly Father feeds them', 'your heavenly Father feedeth them'),
  ('Whose glory did not match the lilies?', "Solomon's", ["David's", "Pharaoh's", "Moses'"], 29, 'not even Solomon in all his glory was adorned like one of these', 'Solomon in all his glory was not arrayed like one of these'),
  ('What should we seek first?', 'The kingdom of God', ['Food and clothing', 'A long life', 'A good name'], 33, 'seek first the kingdom of God', 'seek ye first the kingdom of God')]),
 ('Renewed strength', 23, 40, 28, 31, [
  ('What does the everlasting God never do?', 'Grow tired or weary', ['Speak', 'Listen', 'Create'], 28, 'He will not grow tired or weary', 'fainteth not, neither is weary'),
  ('Who will renew their strength?', 'Those who wait on the Lord', ['The fastest runners', 'The youngest', 'The richest'], 31, 'those who wait upon the LORD will renew their strength', 'they that wait upon the LORD shall renew their strength'),
  ('They will mount up with wings like what?', 'Eagles', ['Doves', 'Angels', 'Sparrows'], 31, 'mount up with wings like eagles', 'mount up with wings as eagles')]),
 ('Think on these things', 50, 4, 4, 9, [
  ('What are we told to do always?', 'Rejoice in the Lord', ['Stay silent', 'Fast', 'Travel'], 4, 'Rejoice in the Lord always', 'Rejoice in the Lord alway'),
  ('What should we bring to God in prayer?', 'Our requests, with thanksgiving', ['Only our successes', 'A list of enemies', 'Nothing at all'], 6, 'with thanksgiving, present your requests to God', 'with thanksgiving let your requests be made known unto God'),
  ('What will guard our hearts and minds?', 'The peace of God', ['A strong will', 'A full house', 'Good advice'], 7, 'the peace of God, which surpasses all understanding', 'the peace of God, which passeth all understanding')]),
 ('Strong and courageous', 6, 1, 6, 9, [
  ('How often should he meditate on the Book of the Law?', 'Day and night', ['Once a week', 'Only in battle', 'Once a year'], 8, 'meditate on it day and night', 'thou shalt meditate therein day and night'),
  ('What was he told not to turn from?', 'The law', ['The river', 'The mountain', 'His tent'], 7, 'Do not turn from it to the right or to the left', 'turn not from it to the right hand or to the left'),
  ('Why should he not be afraid?', 'God is with him wherever he goes', ['The enemy had fled', 'He had many chariots', 'The land was empty'], 9, 'the LORD your God is with you wherever you go', 'the LORD thy God is with thee whithersoever thou goest')]),
 ('Where does my help come from?', 19, 121, 1, 8, [
  ('Where does help come from?', 'The Lord, the Maker of heaven and earth', ['The hills', 'The king', 'Strong friends'], 2, 'My help comes from the LORD, the Maker of heaven and earth', 'My help cometh from the LORD, which made heaven and earth'),
  ('What will the Protector of Israel never do?', 'Slumber or sleep', ['Speak', 'Rejoice', 'Forgive'], 4, 'will neither slumber nor sleep', 'shall neither slumber nor sleep'),
  ('For how long will the Lord watch over you?', 'Forevermore', ['Until evening', 'For seven years', 'Until harvest'], 8, 'both now and forevermore', 'even for evermore')]),
 ('God so loved the world', 43, 3, 16, 21, [
  ('What did God give because he loved the world?', 'His one and only Son', ['A new law', "A great prophet's staff", 'A golden crown'], 16, 'He gave His one and only Son', 'he gave his only begotten Son'),
  ('Why did God send his Son into the world?', 'To save the world', ['To condemn the world', 'To rule an army', 'To build a temple'], 17, 'to save the world through Him', 'that the world through him might be saved'),
  ('What did people love instead of the light?', 'Darkness', ['Money', 'Music', 'Travel'], 19, 'men loved the darkness rather than the Light', 'men loved darkness rather than light')]),
 ('Nothing can separate us', 45, 8, 35, 39, [
  ('What are we through him who loved us?', 'More than conquerors', ['Strangers', 'Servants of fear', 'Barely survivors'], 37, 'more than conquerors through Him who loved us', 'we are more than conquerors through him that loved us'),
  ("What can separate us from God's love?", 'Nothing at all', ['Death', 'Angels', 'The future'], 39, 'nor anything else in all creation, will be able to separate us from the love of God', 'shall be able to separate us from the love of God'),
  ('Where is this love of God found?', 'In Christ Jesus our Lord', ['In hard work', 'In a holy city', 'In old songs'], 39, 'in Christ Jesus our Lord', 'which is in Christ Jesus our Lord')]),
 ('Love is kind', 46, 13, 4, 8, [
  ('Which word describes love?', 'Kind', ['Proud', 'Jealous', 'Easily angered'], 4, 'love is kind', 'Charity suffereth long, and is kind'),
  ('What does love rejoice in?', 'The truth', ['Winning', 'Evil', 'Praise'], 6, 'rejoices in the truth', 'rejoiceth in the truth'),
  ('What does love never do?', 'Fail', ['Hope', 'Endure', 'Believe'], 8, 'Love never fails', 'Charity never faileth')]),
 ('Trust in the Lord', 20, 3, 1, 8, [
  ('What should we not lean on?', 'Our own understanding', ['The Lord', 'Good friends', 'Wise counsel'], 5, 'lean not on your own understanding', 'lean not unto thine own understanding'),
  ('What happens when we acknowledge God in all our ways?', 'He guides our paths', ['We never work again', 'We become famous', 'The road gets longer'], 6, 'He will make your paths straight', 'he shall direct thy paths'),
  ('Where should love and faithfulness be written?', 'On the tablet of the heart', ['On the city gate', 'On a stone wall', 'On a scroll'], 3, 'write them on the tablet of your heart', 'write them upon the table of thine heart')]),
 ('Come and rest', 40, 11, 25, 30, [
  ('Who is invited to come?', 'All who are weary and burdened', ['Only the wise', 'Only the strong', 'Only the priests'], 28, 'Come to Me, all you who are weary and burdened', 'Come unto me, all ye that labour and are heavy laden'),
  ('What does Jesus promise them?', 'Rest', ['Riches', 'Revenge', 'A throne'], 28, 'I will give you rest', 'I will give you rest'),
  ('How does he describe his burden?', 'Light', ['Heavy', 'Secret', 'Unfair'], 30, 'My burden is light', 'my burden is light')]),
 ('A clean heart', 19, 51, 7, 13, [
  ('What does David want to be whiter than?', 'Snow', ['Wool', 'Milk', 'Stone'], 7, 'whiter than snow', 'I shall be whiter than snow'),
  ('What does he ask God to create in him?', 'A clean heart', ['A louder voice', 'A longer life', 'A new name'], 10, 'Create in me a clean heart', 'Create in me a clean heart, O God'),
  ('What does he ask God to restore?', 'The joy of his salvation', ['His palace', 'His army', 'His youth'], 12, 'Restore to me the joy of Your salvation', 'Restore unto me the joy of thy salvation')]),
 ('Salt and light', 40, 5, 13, 16, [
  ('What are believers called in verse 13?', 'The salt of the earth', ['The kings of the earth', 'The stones of the temple', 'The sand of the sea'], 13, 'You are the salt of the earth', 'Ye are the salt of the earth'),
  ('What cannot be hidden?', 'A city on a hill', ['A coin in a field', 'A boat at sea', 'A seed in the ground'], 14, 'A city on a hill cannot be hidden', 'A city that is set on an hill cannot be hid'),
  ('Who should be glorified by our good deeds?', 'Our Father in heaven', ['Ourselves', 'Our family', 'Our teachers'], 16, 'glorify your Father in heaven', 'glorify your Father which is in heaven')]),
 ('Our refuge and strength', 19, 46, 1, 11, [
  ('When is God our help?', 'In times of trouble', ['In times of trade', 'At harvest', 'On a journey'], 1, 'an ever-present help in times of trouble', 'a very present help in trouble'),
  ('What are we told to be, so we know he is God?', 'Still', ['Busy', 'Loud', 'Afraid'], 10, 'Be still and know that I am God', 'Be still, and know that I am God'),
  ('What does God make cease throughout the earth?', 'Wars', ['Rivers', 'Songs', 'Winds'], 9, 'He makes wars to cease throughout the earth', 'He maketh wars to cease unto the end of the earth')]),
 ('In the beginning', 1, 1, 1, 5, [
  ('What was moving over the waters?', 'The Spirit of God', ['A great wind of sand', 'A flock of birds', 'A ship'], 2, 'the Spirit of God was hovering over the surface of the waters', 'the Spirit of God moved upon the face of the waters'),
  ('What did God speak into being first here?', 'Light', ['Man', 'Trees', 'Fish'], 3, 'Let there be light', 'Let there be light: and there was light'),
  ('What did God call the darkness?', 'Night', ['Evil', 'Earth', 'Sea'], 5, 'the darkness He called “night.”', 'the darkness he called Night')]),
 ('The true vine', 43, 15, 1, 8, [
  ('Who tends the vine?', 'The Father', ['Peter', 'The branches', 'A hired servant'], 1, 'My Father is the keeper of the vineyard', 'my Father is the husbandman'),
  ('What must a branch do to bear fruit?', 'Stay joined to the vine', ['Grow alone', 'Find more rain', 'Grow thorns'], 4, 'unless it remains in the vine', 'except it abide in the vine'),
  ('What can we do apart from him?', 'Nothing', ['Most things', 'Small things', 'Only hard things'], 5, 'apart from Me you can do nothing', 'without me ye can do nothing')]),
 ('The fruit of the Spirit', 48, 5, 22, 26, [
  ('Which of these is a fruit of the Spirit?', 'Peace', ['Envy', 'Strife', 'Pride'], 22, 'love, joy, peace', 'love, joy, peace, longsuffering'),
  ('What is there against such things?', 'No law', ['Many laws', 'A heavy tax', 'A great army'], 23, 'Against such things there is no law', 'against such there is no law'),
  ('If we live by the Spirit, how should we walk?', 'Following the Spirit', ['Alone', 'In haste', 'In pride'], 25, 'let us walk in step with the Spirit', 'let us also walk in the Spirit')]),
 ('The armor of God', 49, 6, 10, 17, [
  ('Why put on the full armor of God?', "To stand against the devil's tricks", ['To win a race', 'To impress others', 'To go on a journey'], 11, 'make your stand against the devil', 'stand against the wiles of the devil'),
  ('What is the shield?', 'Faith', ['Peace', 'Truth', 'Salvation'], 16, 'the shield of faith', 'taking the shield of faith'),
  ('What is the sword of the Spirit?', 'The word of God', ['A strong arm', 'A loud voice', 'A sharp mind'], 17, 'the sword of the Spirit, which is the word of God', 'the sword of the Spirit, which is the word of God')]),
 ('If you lack wisdom', 59, 1, 2, 8, [
  ('What does the testing of faith produce?', 'Endurance', ['Anger', 'Wealth', 'Fame'], 3, 'the testing of your faith develops perseverance', 'the trying of your faith worketh patience'),
  ('What should we do if we lack wisdom?', 'Ask God', ['Give up', 'Pretend', 'Ask no one'], 5, 'he should ask God', 'let him ask of God'),
  ('What is a doubting person like?', 'A wave of the sea', ['A tall tree', 'A burning lamp', 'A locked door'], 6, 'like a wave of the sea', 'he that wavereth is like a wave of the sea')]),
 ('The lost sheep', 42, 15, 3, 7, [
  ('How many sheep did the man have?', 'A hundred', ['Ten', 'Seven', 'A thousand'], 4, 'if he has a hundred sheep', 'having an hundred sheep'),
  ('What does he do when he finds it?', 'Joyfully carries it on his shoulders', ['Scolds it', 'Sells it', 'Leaves it there'], 5, 'he joyfully puts it on his shoulders', 'he layeth it on his shoulders, rejoicing'),
  ('What brings joy in heaven?', 'One sinner who repents', ['A full barn', 'A long prayer', 'A new temple'], 7, 'one sinner who repents', 'joy shall be in heaven over one sinner that repenteth')]),
 ('Even the wind obeys', 41, 4, 35, 41, [
  ('Where was Jesus during the storm?', 'Asleep in the back of the boat', ['On the shore', 'On a mountain', 'Rowing'], 38, 'Jesus was in the stern, sleeping', 'asleep on a pillow'),
  ('What did he say to the sea?', 'Be still', ['Rise up', 'Come closer', 'Turn back'], 39, 'Be still!', 'Peace, be still'),
  ('What did he ask the disciples?', 'Why they were so afraid', ['Who they were', 'Where the boat was', 'How far the shore was'], 40, 'Why are you so afraid?', 'Why are ye so fearful?')]),
 ('Like a tree by the water', 19, 1, 1, 6, [
  ('What does the blessed person delight in?', 'The law of the Lord', ['The seat of mockers', 'The advice of the wicked', 'A full table'], 2, 'his delight is in the Law of the LORD', 'his delight is in the law of the LORD'),
  ('What is this person like?', 'A tree planted by water', ['Chaff in the wind', 'A house on sand', 'A cloud with no rain'], 3, 'a tree planted by streams of water', 'like a tree planted by the rivers of water'),
  ('What are the wicked like?', 'Chaff the wind drives away', ['Strong cedars', 'Deep wells', 'Ripe fruit'], 4, 'like chaff driven off by the wind', 'like the chaff which the wind driveth away')]),
 ('The good Samaritan', 42, 10, 30, 37, [
  ('Who passed by first without helping?', 'A priest', ['A Samaritan', 'A soldier', 'A shepherd'], 31, 'a priest was going down the same road', 'there came down a certain priest that way'),
  ('What did the Samaritan feel when he saw the man?', 'Compassion', ['Fear', 'Anger', 'Disgust'], 33, 'he had compassion', 'he had compassion on him'),
  ('What did Jesus tell the listener to do?', 'Go and do likewise', ['Go and rest', 'Say nothing', 'Build an inn'], 37, 'Go and do likewise', 'Go, and do thou likewise')]),
 ('Plans for good', 24, 29, 10, 13, [
  ('After how many years would God come to them?', 'Seventy', ['Seven', 'Forty', 'Twelve'], 10, 'seventy years are complete', 'after seventy years be accomplished at Babylon'),
  ('What kind of plans does God have for them?', 'Good plans, not harm', ['Plans to harm them', 'No plans at all', 'Plans for war'], 11, 'plans to prosper you and not to harm you', 'thoughts of peace, and not of evil'),
  ('How will they find God?', 'By searching with all their heart', ['By chance', 'By travelling far', 'By paying'], 13, 'when you search for Me with all your heart', 'when ye shall search for me with all your heart')]),
 ('What does the Lord require?', 33, 6, 6, 8, [
  ('What has God already shown?', 'What is good', ['The last day', 'Hidden treasure', 'The strongest king'], 8, 'He has shown you, O man, what is good', 'He hath shewed thee, O man, what is good'),
  ('What are we to love?', 'Mercy', ['Power', 'Praise', 'Sleep'], 8, 'to love mercy', 'to love mercy'),
  ('How should we walk with God?', 'Humbly', ['Proudly', 'Secretly', 'Quickly'], 8, 'to walk humbly with your God', 'walk humbly with thy God')]),
 ('A new creation', 47, 5, 17, 21, [
  ('What is anyone who is in Christ?', 'Someone made new', ['A perfect judge', 'A lonely traveller', 'A hired servant'], 17, 'he is a new creation', 'he is a new creature'),
  ('What has passed away?', 'The old things', ['The heavens', 'All sorrow', 'The seasons'], 17, 'The old has passed away', 'old things are passed away'),
  ('What are we called in verse 20?', 'Ambassadors for Christ', ['Soldiers of Rome', 'Kings of the earth', 'Builders of walls'], 20, 'we are ambassadors for Christ', 'we are ambassadors for Christ')]),
 ('Search me, O God', 19, 139, 1, 10, [
  ('What does God know about David?', 'When he sits and when he rises', ['Only his name', 'Only his mistakes', 'Nothing'], 2, 'You know when I sit and when I rise', 'Thou knowest my downsitting and mine uprising'),
  ('How does David describe this knowledge?', 'Too wonderful for him', ['Easy to learn', 'Frightening and cruel', 'Not important'], 6, 'Such knowledge is too wonderful for me', 'Such knowledge is too wonderful for me'),
  ('What guides him even by the farthest sea?', "God's hand", ['A bright star', 'The wind', 'A map'], 10, 'Your hand will guide me', 'Even there shall thy hand lead me')]),
 ('I make all things new', 66, 21, 1, 5, [
  ('What will God wipe away?', 'Every tear', ['All names', 'All colours', 'All books'], 4, 'He will wipe away every tear', 'God shall wipe away all tears from their eyes'),
  ('What will there be no more of?', 'Death', ['Light', 'Singing', 'People'], 4, 'there will be no more death', 'there shall be no more death'),
  ('What does the one on the throne say?', 'I make all things new', ['I am finished', 'Build me a house', 'Go back'], 5, 'I make all things new', 'Behold, I make all things new')]),
]
