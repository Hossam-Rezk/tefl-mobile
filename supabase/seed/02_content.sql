-- Educational content summarized from public health sources.
-- reviewed_by stays NULL until a qualified doctor reviews each item (NFR-04).
insert into public.articles (category_id, stage_id, title_en, title_ar, body_en, body_ar, source_reference, source_url, is_published)
select c.id, v.stage, v.te, v.ta, v.be, v.ba, v.src, v.url, true
from (values
('Supplements', 1::int,
 'Folic acid and vitamin D in pregnancy', 'حمض الفوليك وفيتامين د أثناء الحمل',
 'The NHS advises taking 400 micrograms of folic acid every day from before you conceive until week 12 of pregnancy. If you did not take it before conceiving, start as soon as you find out you are pregnant.

Some women need a higher 5 mg dose, for example with a history of neural tube defects, diabetes, or certain medicines. Ask your doctor whether this applies to you.

The NHS also advises 10 micrograms of vitamin D a day during pregnancy, and not more than 100 micrograms a day. Avoid supplements containing vitamin A (retinol).

Your doctor sets the right supplements and doses for you.',
 'تنصح هيئة الخدمات الصحية البريطانية بتناول 400 ميكروجرام من حمض الفوليك يوميًا من قبل الحمل حتى الأسبوع الثاني عشر. وإذا لم تتناوليه قبل الحمل، فابدئي فور معرفتك بالحمل.

تحتاج بعض السيدات إلى جرعة أعلى تبلغ 5 مجم، مثل وجود تاريخ لعيوب الأنبوب العصبي أو مرض السكري أو تناول أدوية معينة. اسألي طبيبك إن كان هذا ينطبق عليك.

كما يُنصح بتناول 10 ميكروجرامات من فيتامين د يوميًا أثناء الحمل، وألا تتجاوز 100 ميكروجرام في اليوم. وتجنبي المكملات التي تحتوي على فيتامين أ (الريتينول).

طبيبك هو من يحدد المكملات والجرعات المناسبة لك.',
 'NHS: Pregnancy vitamins and supplements', 'https://www.nhs.uk/pregnancy/keeping-well/pregnancy-vitamins-and-supplements/'),

('Health', 2,
 'Coping with morning sickness', 'التعامل مع غثيان الصباح',
 'Rest as much as you can, since tiredness can make nausea worse. Avoid foods and smells that trigger it. Try dry toast or a plain biscuit in the morning, eat small frequent meals of plain starchy foods, and sip fluids little and often. Ginger foods or drinks may help.

Contact your doctor if you have very dark urine or no urine for more than 8 hours, cannot keep food or fluids down for 24 hours, feel very weak or faint when standing, have abdominal pain or a high temperature, vomit blood, or are losing weight.',
 'احصلي على قسط كافٍ من الراحة، فالتعب قد يزيد الغثيان. تجنبي الأطعمة والروائح التي تثيره. جربي الخبز المحمص الجاف أو البسكويت السادة صباحًا، وتناولي وجبات صغيرة متكررة من الأطعمة النشوية البسيطة، واشربي السوائل برشفات صغيرة ومتكررة. قد تساعد الأطعمة والمشروبات التي تحتوي على الزنجبيل.

تواصلي مع طبيبك إذا كان البول داكنًا جدًا أو لم تتبولي لأكثر من 8 ساعات، أو لم تتمكني من الاحتفاظ بالطعام أو السوائل لمدة 24 ساعة، أو شعرت بضعف شديد أو دوار عند الوقوف، أو كان لديك ألم في البطن أو حرارة مرتفعة، أو قيء دموي، أو فقدان في الوزن.',
 'NHS: Vomiting and morning sickness', 'https://www.nhs.uk/pregnancy/related-conditions/common-symptoms/vomiting-and-morning-sickness/'),

('Nutrition', 3,
 'Foods to avoid in pregnancy', 'أطعمة يجب تجنبها أثناء الحمل',
 'Avoid unpasteurised dairy, raw or undercooked meat, liver and liver products, raw or undercooked eggs unless certified safe, raw fish and shellfish, swordfish, shark and marlin, alcohol, and herbal teas containing liquorice root.

Limit tuna and oily fish. Keep caffeine to no more than 200 mg a day, counting coffee, tea, cola, energy drinks and some chocolate.',
 'تجنبي منتجات الألبان غير المبسترة، واللحوم النيئة أو غير المطهية جيدًا، والكبد ومنتجاته، والبيض النيء أو غير المطهي جيدًا ما لم يكن معتمدًا كآمن، والأسماك والمحار النيء، وسمك أبو سيف والقرش والمارلين، والكحول، وشاي الأعشاب الذي يحتوي على عرق السوس.

قللي من التونة والأسماك الدهنية. ولا تتجاوزي 200 مجم من الكافيين يوميًا، مع احتساب القهوة والشاي والكولا ومشروبات الطاقة وبعض أنواع الشوكولاتة.',
 'NHS: Foods to avoid in pregnancy', 'https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/'),

('Health', 4,
 'Exercise during pregnancy', 'ممارسة الرياضة أثناء الحمل',
 'Staying active is good for you. Start gently, for example 10 minutes a day, and build up gradually. Drink water regularly, keep cool, and stop if you feel uncomfortable or unwell.

Avoid sports with a risk of falls or blows to the abdomen, do not exercise on an empty stomach, avoid scuba diving, and do not begin a new vigorous activity such as running. In later pregnancy, avoid lying flat on your back for more than a few minutes. If you have a health condition, ask your doctor which activities suit you.',
 'النشاط البدني مفيد لك. ابدئي تدريجيًا، مثل 10 دقائق يوميًا، ثم زيدي المدة بالتدريج. اشربي الماء بانتظام، وحافظي على برودة جسمك، وتوقفي إذا شعرت بعدم الراحة أو التعب.

تجنبي الرياضات التي تحمل خطر السقوط أو الضربات على البطن، ولا تمارسي الرياضة على معدة فارغة، وتجنبي الغوص، ولا تبدئي نشاطًا عنيفًا جديدًا مثل الجري. وفي أواخر الحمل، تجنبي الاستلقاء على ظهرك لأكثر من بضع دقائق. وإذا كانت لديك حالة صحية، فاسألي طبيبك عن الأنشطة المناسبة.',
 'NHS: Exercise in pregnancy', 'https://www.nhs.uk/pregnancy/keeping-well/exercise/'),

('Development', 5,
 'Feeling your baby move', 'الشعور بحركة جنينك',
 'Most mothers first feel movement between 16 and 24 weeks. In a first pregnancy it may be after 20 weeks. Tell your doctor if you have not felt movement by 24 weeks.

Call your doctor or maternity unit straight away if your baby moves less than usual, you cannot feel movement, or the pattern changes. Do not wait until the next day, even in the middle of the night.',
 'تشعر معظم الأمهات بالحركة لأول مرة بين الأسبوعين 16 و24. وفي الحمل الأول قد يكون ذلك بعد الأسبوع 20. أخبري طبيبك إذا لم تشعري بأي حركة بحلول الأسبوع 24.

اتصلي بطبيبك أو بقسم الولادة فورًا إذا قلت حركة جنينك عن المعتاد، أو لم تشعري بالحركة، أو تغير نمطها. لا تنتظري إلى اليوم التالي، حتى لو كان ذلك في منتصف الليل.',
 'NHS: Your baby''s movements', 'https://www.nhs.uk/pregnancy/keeping-well/your-babys-movements/'),

('Health', 9,
 'Signs that labour has begun', 'علامات بدء الولادة',
 'Signs include contractions or tightenings, a show (a plug of mucus leaving the cervix), backache or a heavy aching feeling, an urge to go to the toilet, and your waters breaking.

Call your doctor or maternity unit if you think you are in labour or have regular contractions every 5 minutes or more often.

Call urgently, even at night, if your waters break, you have vaginal bleeding, your baby is moving less than usual, you are under 37 weeks and think you may be in labour, a contraction lasts longer than 2 minutes, or you have 6 or more contractions every 10 minutes.',
 'تشمل العلامات الانقباضات أو الشد، ونزول السدادة المخاطية، وألم الظهر أو الشعور بالثقل، والرغبة في دخول الحمام، ونزول ماء الرأس.

اتصلي بطبيبك أو بقسم الولادة إذا ظننت أنك في حالة ولادة أو كانت الانقباضات منتظمة كل 5 دقائق أو أقل.

اتصلي بشكل عاجل، حتى ليلًا، إذا نزل ماء الرأس، أو حدث نزيف مهبلي، أو قلت حركة الجنين، أو كنت قبل الأسبوع 37 وتظنين أنك في حالة ولادة، أو استمر الانقباض أكثر من دقيقتين، أو كان لديك 6 انقباضات أو أكثر كل 10 دقائق.',
 'NHS: Signs that labour has begun', 'https://www.nhs.uk/pregnancy/labour-and-birth/signs-of-labour/signs-that-labour-has-begun/'),

('Health', 10,
 'Safe sleep for your baby', 'النوم الآمن لطفلك',
 'Always place your baby on their back to sleep, with feet at the bottom of the cot. Use a separate cot in the same room as you for every sleep for at least the first 6 months, with a firm flat mattress.

Keep the sleep space free of pillows, duvets, bumpers, loose blankets and soft toys. Avoid overheating, and keep your baby away from heaters and direct sunlight. Never sleep with your baby on a sofa or armchair, and do not smoke around your baby.',
 'ضعي طفلك دائمًا على ظهره عند النوم، بحيث تكون قدماه عند أسفل السرير. استخدمي سريرًا منفصلًا في نفس غرفتك في كل مرات النوم خلال الأشهر الستة الأولى على الأقل، مع مرتبة صلبة ومستوية.

أبقي مكان النوم خاليًا من الوسائد والألحفة والمصدات والبطانيات السائبة والألعاب اللينة. تجنبي ارتفاع حرارة الطفل، وأبعديه عن المدفأة وأشعة الشمس المباشرة. لا تنامي أبدًا مع طفلك على الأريكة أو الكرسي، ولا تدخني بالقرب منه.',
 'NHS: Sudden infant death syndrome (SIDS)', 'https://www.nhs.uk/conditions/baby/caring-for-a-newborn/reduce-the-risk-of-sudden-infant-death-syndrome/'),

('Nutrition', 10,
 'Breastfeeding in the first six months', 'الرضاعة الطبيعية في الأشهر الستة الأولى',
 'The World Health Organization recommends starting breastfeeding within the first hour after birth and feeding only breast milk for the first 6 months.

Breastfeeding can continue for up to 2 years or longer alongside other foods. During illness, breastfeed more often. If you have difficulty, ask a doctor or breastfeeding counsellor for support.',
 'توصي منظمة الصحة العالمية ببدء الرضاعة الطبيعية خلال الساعة الأولى بعد الولادة والاقتصار على لبن الأم خلال الأشهر الستة الأولى.

يمكن الاستمرار في الرضاعة حتى عمر سنتين أو أكثر مع الأطعمة الأخرى. وأثناء المرض، زيدي عدد مرات الرضاعة. وإذا واجهت صعوبة، فاطلبي الدعم من طبيب أو مستشارة رضاعة.',
 'WHO: Infant and young child feeding', 'https://www.who.int/news-room/fact-sheets/detail/infant-and-young-child-feeding'),

('Nutrition', 11,
 'Starting solid foods at around 6 months', 'بدء الأطعمة الصلبة عند عمر 6 أشهر تقريبًا',
 'WHO advises introducing complementary foods at around 6 months, when breast milk alone no longer meets a baby''s energy and nutrient needs. Starting much earlier or later can affect growth.

Keep breastfeeding frequently alongside new foods. Talk to your pediatrician before you start, especially if your baby was premature or has allergies.',
 'توصي منظمة الصحة العالمية بتقديم الأطعمة التكميلية عند عمر 6 أشهر تقريبًا، حين لا يعود لبن الأم وحده كافيًا لتلبية احتياجات الطفل من الطاقة والعناصر الغذائية. وقد يؤثر البدء قبل ذلك بكثير أو بعده على النمو.

استمري في الرضاعة بشكل متكرر مع الأطعمة الجديدة. وتحدثي مع طبيب الأطفال قبل البدء، خاصة إذا كان طفلك مولودًا قبل موعده أو يعاني من الحساسية.',
 'WHO: Infant and young child feeding', 'https://www.who.int/news-room/fact-sheets/detail/infant-and-young-child-feeding'),

('Development', 12,
 'Tracking your baby''s milestones', 'متابعة مراحل نمو طفلك',
 'The CDC publishes developmental milestone checklists for 2, 4, 6 and 9 months, then 1 year, 15 and 18 months, 2 years, 30 months, and 3, 4 and 5 years.

Every child develops at their own pace. Use the checklists to talk with your pediatrician, and raise any concern early.',
 'تنشر مراكز مكافحة الأمراض الأمريكية قوائم لمراحل النمو عند عمر 2 و4 و6 و9 أشهر، ثم سنة، و15 و18 شهرًا، وسنتين، و30 شهرًا، و3 و4 و5 سنوات.

كل طفل ينمو بسرعته الخاصة. استخدمي هذه القوائم للتحدث مع طبيب الأطفال، وأخبريه مبكرًا بأي قلق.',
 'CDC: Developmental Milestones', 'https://www.cdc.gov/act-early/milestones/index.html'),

('Nutrition', 13,
 'What to feed young children', 'ماذا تطعمين طفلك الصغير',
 'Offer the same varied foods as the rest of the family, with fruit and vegetables at every meal, and keep offering new foods. Give at least 350 ml of milk a day or two servings of milk-based foods, using full-fat dairy up to age 2.

Water or unsweetened milk are the best drinks. Keep added sugar low, do not add salt, and avoid whole nuts under age 5 because of the choking risk.',
 'قدمي نفس الأطعمة المتنوعة التي تتناولها الأسرة، مع الفواكه والخضروات في كل وجبة، واستمري في تقديم أطعمة جديدة. قدمي 350 مل على الأقل من اللبن يوميًا أو حصتين من منتجات الألبان، مع استخدام الألبان كاملة الدسم حتى عمر سنتين.

الماء أو اللبن غير المحلى أفضل المشروبات. قللي السكر المضاف، ولا تضيفي الملح، وتجنبي المكسرات الكاملة قبل عمر 5 سنوات لخطر الاختناق.',
 'NHS: What to feed young children', 'https://www.nhs.uk/conditions/baby/weaning-and-feeding/what-to-feed-young-children/'),

('Development', 15,
 'Keeping preschoolers active', 'الحفاظ على نشاط طفل ما قبل المدرسة',
 'Children aged 3 to 5 need to stay active throughout the day to support growth and development. Encourage play such as jumping, running and riding a tricycle.',
 'يحتاج الأطفال من عمر 3 إلى 5 سنوات إلى البقاء نشطين طوال اليوم لدعم نموهم وتطورهم. شجعي اللعب مثل القفز والجري وركوب الدراجة ذات الثلاث عجلات.',
 'CDC: Child Activity: An Overview', 'https://www.cdc.gov/physical-activity-basics/guidelines/children.html'),

('Development', 16,
 'Physical activity for school-aged children', 'النشاط البدني للأطفال في سن المدرسة',
 'Children aged 6 to 17 need at least 60 minutes of moderate-to-vigorous activity every day, mostly aerobic such as walking or running. On at least 3 days a week include vigorous activity, muscle strengthening such as climbing, and bone strengthening such as jumping.',
 'يحتاج الأطفال من عمر 6 إلى 17 سنة إلى 60 دقيقة على الأقل من النشاط المتوسط إلى القوي يوميًا، ومعظمه هوائي مثل المشي أو الجري. وفي 3 أيام على الأقل أسبوعيًا، يجب تضمين نشاط قوي، وتقوية العضلات مثل التسلق، وتقوية العظام مثل القفز.',
 'CDC: Child Activity: An Overview', 'https://www.cdc.gov/physical-activity-basics/guidelines/children.html'),

('Health', null,
 'Why vaccination matters', 'لماذا التطعيمات مهمة',
 'Vaccines protect against harmful diseases before exposure and prevent serious illness, disability and death from diseases such as measles, meningitis, polio and tetanus. WHO estimates childhood vaccines prevent more than 4 million deaths each year. They also protect those who cannot be vaccinated, such as very young infants.

Ask your doctor about the schedule for your child.',
 'تحمي التطعيمات من الأمراض الخطيرة قبل التعرض لها، وتمنع المرض الشديد والإعاقة والوفاة بسبب أمراض مثل الحصبة والالتهاب السحائي وشلل الأطفال والتيتانوس. وتقدر منظمة الصحة العالمية أن تطعيمات الأطفال تمنع أكثر من 4 ملايين وفاة سنويًا. كما تحمي من لا يمكن تطعيمهم، مثل الرضع الصغار جدًا.

اسألي طبيبك عن جدول التطعيمات المناسب لطفلك.',
 'WHO: Vaccines and immunization: What is vaccination?', 'https://www.who.int/news-room/questions-and-answers/item/vaccines-and-immunization-what-is-vaccination')
) v(cat, stage, te, ta, be, ba, src, url)
join public.article_categories c on c.name_en = v.cat;

-- Daily tips: the feed shows this stage first, then others from the same group.
insert into public.articles (category_id, stage_id, title_en, title_ar, body_en, body_ar, source_reference, source_url, is_published)
select c.id, v.stage, v.te, v.ta, v.be, v.ba, v.src, v.url, true
from (values
(1::int, 'Take your folic acid', 'تناولي حمض الفوليك', 'Daily folic acid matters most in these first weeks. Ask your doctor about your dose.', 'حمض الفوليك اليومي مهم جدًا في هذه الأسابيع الأولى. اسألي طبيبك عن الجرعة المناسبة.', 'NHS', 'https://www.nhs.uk/pregnancy/keeping-well/pregnancy-vitamins-and-supplements/'),
(2, 'Small meals, often', 'وجبات صغيرة ومتكررة', 'Plain starchy snacks and small sips of fluid can ease nausea.', 'الوجبات النشوية البسيطة والرشفات الصغيرة من السوائل قد تخفف الغثيان.', 'NHS', 'https://www.nhs.uk/pregnancy/related-conditions/common-symptoms/vomiting-and-morning-sickness/'),
(3, 'Watch your caffeine', 'انتبهي للكافيين', 'Keep caffeine under 200 mg a day, including tea, coffee and cola.', 'لا تتجاوزي 200 مجم من الكافيين يوميًا، بما في ذلك الشاي والقهوة والكولا.', 'NHS', 'https://www.nhs.uk/pregnancy/keeping-well/foods-to-avoid/'),
(4, 'Move gently', 'تحركي بلطف', 'Try 10 minutes of gentle activity today and build up slowly.', 'جربي 10 دقائق من النشاط الخفيف اليوم وزيدي المدة تدريجيًا.', 'NHS', 'https://www.nhs.uk/pregnancy/keeping-well/exercise/'),
(5, 'Notice the movements', 'لاحظي الحركات', 'Most mothers feel movement between weeks 16 and 24. Tell your doctor if none by 24 weeks.', 'تشعر معظم الأمهات بالحركة بين الأسبوعين 16 و24. أخبري طبيبك إذا لم تشعري بها بحلول الأسبوع 24.', 'NHS', 'https://www.nhs.uk/pregnancy/keeping-well/your-babys-movements/'),
(6, 'Stay hydrated while active', 'حافظي على الترطيب أثناء النشاط', 'Drink water regularly and stop if you feel unwell.', 'اشربي الماء بانتظام وتوقفي إذا شعرت بالتعب.', 'NHS', 'https://www.nhs.uk/pregnancy/keeping-well/exercise/'),
(7, 'Know your baby''s pattern', 'تعرفي على نمط حركة جنينك', 'If movements reduce or change, call your doctor right away. Do not wait until tomorrow.', 'إذا قلت الحركة أو تغير نمطها، فاتصلي بطبيبك فورًا ولا تنتظري للغد.', 'NHS', 'https://www.nhs.uk/pregnancy/keeping-well/your-babys-movements/'),
(8, 'Avoid lying flat', 'تجنبي الاستلقاء على الظهر', 'In later pregnancy, avoid lying flat on your back for more than a few minutes.', 'في أواخر الحمل، تجنبي الاستلقاء على ظهرك لأكثر من بضع دقائق.', 'NHS', 'https://www.nhs.uk/pregnancy/keeping-well/exercise/'),
(9, 'Know when to call', 'اعرفي متى تتصلين', 'Regular contractions every 5 minutes, waters breaking or bleeding mean call your doctor.', 'الانقباضات المنتظمة كل 5 دقائق أو نزول الماء أو النزيف تستدعي الاتصال بالطبيب.', 'NHS', 'https://www.nhs.uk/pregnancy/labour-and-birth/signs-of-labour/signs-that-labour-has-begun/'),
(10, 'Back to sleep', 'النوم على الظهر', 'Place your baby on their back for every sleep, on a firm flat mattress.', 'ضعي طفلك على ظهره في كل مرات النوم على مرتبة صلبة ومستوية.', 'NHS', 'https://www.nhs.uk/conditions/baby/caring-for-a-newborn/reduce-the-risk-of-sudden-infant-death-syndrome/'),
(10, 'Breast milk only', 'لبن الأم فقط', 'WHO recommends only breast milk for the first 6 months.', 'توصي منظمة الصحة العالمية بالاقتصار على لبن الأم في الأشهر الستة الأولى.', 'WHO', 'https://www.who.int/news-room/fact-sheets/detail/infant-and-young-child-feeding'),
(11, 'Keep the cot clear', 'أبقي السرير خاليًا', 'No pillows, loose blankets or soft toys in your baby''s sleep space.', 'لا وسائد ولا بطانيات سائبة ولا ألعاب لينة في مكان نوم طفلك.', 'NHS', 'https://www.nhs.uk/conditions/baby/caring-for-a-newborn/reduce-the-risk-of-sudden-infant-death-syndrome/'),
(12, 'Food plus breast milk', 'الطعام مع لبن الأم', 'Keep breastfeeding often alongside new foods.', 'استمري في الرضاعة بشكل متكرر مع الأطعمة الجديدة.', 'WHO', 'https://www.who.int/news-room/fact-sheets/detail/infant-and-young-child-feeding'),
(13, 'Colour on the plate', 'ألوان في الطبق', 'Offer fruit and vegetables at every meal, and keep trying new ones.', 'قدمي الفواكه والخضروات في كل وجبة واستمري في تجربة أنواع جديدة.', 'NHS', 'https://www.nhs.uk/conditions/baby/weaning-and-feeding/what-to-feed-young-children/'),
(13, 'Best drinks', 'أفضل المشروبات', 'Water and unsweetened milk are the best drinks for your child.', 'الماء واللبن غير المحلى هما أفضل المشروبات لطفلك.', 'NHS', 'https://www.nhs.uk/conditions/baby/weaning-and-feeding/what-to-feed-young-children/'),
(14, 'No whole nuts yet', 'لا مكسرات كاملة بعد', 'Whole nuts are a choking risk for children under 5.', 'المكسرات الكاملة تشكل خطر اختناق للأطفال دون 5 سنوات.', 'NHS', 'https://www.nhs.uk/conditions/baby/weaning-and-feeding/what-to-feed-young-children/'),
(15, 'Play all day', 'اللعب طوال اليوم', 'Preschoolers should be active throughout the day. Jumping and running count.', 'يجب أن يكون طفل ما قبل المدرسة نشطًا طوال اليوم، والقفز والجري مفيدان.', 'CDC', 'https://www.cdc.gov/physical-activity-basics/guidelines/children.html'),
(15, 'Check the milestones', 'راجعي مراحل النمو', 'CDC has checklists for ages 3, 4 and 5. Share any concern with your doctor.', 'تتوفر قوائم نمو لعمر 3 و4 و5 سنوات. شاركي أي قلق مع طبيبك.', 'CDC', 'https://www.cdc.gov/act-early/milestones/index.html'),
(15, 'Less added sugar', 'سكر مضاف أقل', 'Keep sugary foods to mealtimes and avoid them before bed.', 'اجعلي الأطعمة السكرية مع الوجبات فقط وتجنبيها قبل النوم.', 'NHS', 'https://www.nhs.uk/conditions/baby/weaning-and-feeding/what-to-feed-young-children/'),
(16, '60 active minutes', '60 دقيقة من النشاط', 'School-aged children need at least 60 minutes of activity every day.', 'يحتاج الأطفال في سن المدرسة إلى 60 دقيقة على الأقل من النشاط يوميًا.', 'CDC', 'https://www.cdc.gov/physical-activity-basics/guidelines/children.html'),
(16, 'Climb and jump', 'التسلق والقفز', 'Include muscle and bone strengthening at least 3 days a week.', 'أضيفي تقوية العضلات والعظام 3 أيام على الأقل أسبوعيًا.', 'CDC', 'https://www.cdc.gov/physical-activity-basics/guidelines/children.html'),
(16, 'Keep vaccines up to date', 'حافظي على التطعيمات', 'Ask your doctor whether any vaccines are due.', 'اسألي طبيبك عن أي تطعيمات مستحقة.', 'WHO', 'https://www.who.int/news-room/questions-and-answers/item/vaccines-and-immunization-what-is-vaccination')
) v(stage, te, ta, be, ba, src, url)
join public.article_categories c on c.name_en = 'Daily care';
