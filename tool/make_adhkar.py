"""The adhkar: assets/learn/adhkar.json. Every word shown is copied from a hadith's own text by this tool: what is typed
here (without vowels) only says where to copy from, and the tool stops if one of its words is not in the hadith, in
order. The hadith itself is put with it, whole. Only hadiths of al-Bukhari, Muslim, or graded hasan or better. Written here: only the times' names and short labels (when it is said).

The hadiths: fawazahmed0/hadith-api on GitHub (public domain): ara-bukhari.min.json ... as bukhari.json, muslim.json,
abudawud.json, tirmidhi.json, nasai.json, ibnmajah.json; and hadeethenc.com (he/h/<id>.json, see make_hadith.py).
Passages of the Quran are only references (surah, first and last ayah in the Hafs count, turned into Warsh's with
assets/tafsir/warsh_hafs.json): the app shows its own Warsh text.

Run:  python3 -I tool/make_adhkar.py <folder>      (with hd/ and he/h/ in it)
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = Path(sys.argv[1])

BOOKS = {"bukhari": "صحيح البخاري", "muslim": "صحيح مسلم", "abudawud": "سنن أبي داود", "tirmidhi": "سنن الترمذي", "nasai": "سنن النسائي",
         "ibnmajah": "سنن ابن ماجه"}


def d(text, n=1, *refs, say=None, q=(), note=""):
    """A dhikr: the words to find, how many times (as the hadith says), its hadiths ((book, number)...), the words copied
    from the first; say: where the words themselves are copied from, when its hadith only speaks of them ("who glorifies
    Allah 33 times"); q:
    passages of the Quran instead of words; note: when it is said."""
    return dict(text=text, n=n, refs=refs, say=say, q=q, note=note)


CATEGORIES = [
    dict(id="morning", title="أذكار الصباح", en="Morning", icon="sun", items=[
        d("", 3, ("abudawud", 5082), ("tirmidhi", 3575), q=[(112, 1, 4), (113, 1, 5), (114, 1, 6)], note="الإخلاص والمعوذتان"),
        d("أصبحنا وأصبح الملك لله والحمد لله", 1, ("tirmidhi", 3390)),
        d("اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور", 1, ("abudawud", 5068)),
        d("اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء لك بذنبي فاغفر لي، فإنه لا يغفر الذنوب إلا أنت", 1, ("bukhari", 6306), note="سيد الاستغفار"),
        d("اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت. اللهم إني أعوذ بك من الكفر والفقر، اللهم إني أعوذ بك من عذاب القبر، لا إله إلا أنت", 3, ("abudawud", 5090)),
        d("اللهم إني أسألك العافية في الدنيا والآخرة، اللهم إني أسألك العفو والعافية في ديني ودنياي وأهلي ومالي، اللهم استر عوراتي، وآمن روعاتي، اللهم احفظني من بين يدي ومن خلفي، وعن يميني وعن شمالي، ومن فوقي، وأعوذ بعظمتك أن أغتال من تحتي", 1, ("abudawud", 5074), ("ibnmajah", 3871)),
        d("اللهم عالم الغيب والشهادة، فاطر السموات والأرض، رب كل شيء ومليكه، أشهد أن لا إله إلا أنت، أعوذ بك من شر نفسي، ومن شر الشيطان وشركه", 1, ("tirmidhi", 3392), ("abudawud", 5067)),
        d("بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم", 3, ("abudawud", 5088), ("tirmidhi", 3388), ("ibnmajah", 3869)),
        d("اللهم إني أسألك علما نافعا، ورزقا طيبا، وعملا متقبلا", 1, ("ibnmajah", 925), note="بعد السلام من صلاة الصبح"),
        d("سبحان الله وبحمده، عدد خلقه، ورضا نفسه، وزنة عرشه، ومداد كلماته", 3, ("muslim", 2726)),
        d("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير", 1, ("abudawud", 5077), ("ibnmajah", 3867)),
        d("سبحان الله وبحمده", 100, ("muslim", 2692)),
        d("أستغفر الله وأتوب إليه", 100, ("muslim", 2702), ("bukhari", 6307), say=("muslim", 484), note="في اليوم"),
    ]),
    dict(id="evening", title="أذكار المساء", en="Evening", icon="moon", items=[
        d("", 3, ("abudawud", 5082), ("tirmidhi", 3575), q=[(112, 1, 4), (113, 1, 5), (114, 1, 6)], note="الإخلاص والمعوذتان"),
        d("", 1, ("bukhari", 5009), ("muslim", 808), q=[(2, 285, 286)], note="خواتيم سورة البقرة"),
        d("أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير. رب أسألك خير ما في هذه الليلة وخير ما بعدها، وأعوذ بك من شر ما في هذه الليلة وشر ما بعدها، رب أعوذ بك من الكسل وسوء الكبر، رب أعوذ بك من عذاب في النار وعذاب في القبر", 1, ("muslim", 2723)),
        d("اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك النشور", 1, ("tirmidhi", 3391)),
        d("اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء لك بذنبي فاغفر لي، فإنه لا يغفر الذنوب إلا أنت", 1, ("bukhari", 6306), note="سيد الاستغفار"),
        d("اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت. اللهم إني أعوذ بك من الكفر والفقر، اللهم إني أعوذ بك من عذاب القبر، لا إله إلا أنت", 3, ("abudawud", 5090)),
        d("اللهم إني أسألك العافية في الدنيا والآخرة، اللهم إني أسألك العفو والعافية في ديني ودنياي وأهلي ومالي، اللهم استر عوراتي، وآمن روعاتي، اللهم احفظني من بين يدي ومن خلفي، وعن يميني وعن شمالي، ومن فوقي، وأعوذ بعظمتك أن أغتال من تحتي", 1, ("abudawud", 5074), ("ibnmajah", 3871)),
        d("اللهم عالم الغيب والشهادة، فاطر السموات والأرض، رب كل شيء ومليكه، أشهد أن لا إله إلا أنت، أعوذ بك من شر نفسي، ومن شر الشيطان وشركه", 1, ("tirmidhi", 3392), ("abudawud", 5067)),
        d("بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم", 3, ("abudawud", 5088), ("tirmidhi", 3388), ("ibnmajah", 3869)),
        d("أعوذ بكلمات الله التامات من شر ما خلق", 3, ("muslim", 2709), ("tirmidhi", 3604)),
        d("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير", 1, ("abudawud", 5077), ("ibnmajah", 3867)),
        d("سبحان الله وبحمده", 100, ("muslim", 2692)),
    ]),
    dict(id="prayer", title="بعد الصلاة", en="After prayer", icon="prayer", items=[
        d("أستغفر الله", 3, ("muslim", 591)),
        d("اللهم أنت السلام ومنك السلام، تباركت ذا الجلال والإكرام", 1, ("muslim", 591)),
        d("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير. اللهم لا مانع لما أعطيت، ولا معطي لما منعت، ولا ينفع ذا الجد منك الجد", 1, ("bukhari", 844), ("muslim", 593)),
        d("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير. لا حول ولا قوة إلا بالله، لا إله إلا الله، ولا نعبد إلا إياه، له النعمة وله الفضل وله الثناء الحسن، لا إله إلا الله مخلصين له الدين ولو كره الكافرون", 1, ("muslim", 594)),
        d("اللهم أعني على ذكرك وشكرك وحسن عبادتك", 1, ("abudawud", 1522)),
        d("سبحان الله", 33, ("muslim", 597), say=("muslim", 2695)),
        d("الحمد لله", 33, ("muslim", 597), say=("bukhari", 6312)),
        d("الله أكبر", 33, ("muslim", 597), say=("muslim", 595)),
        d("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير", 1, ("muslim", 597)),
        d("", 1, ("hadeethenc", 10950), q=[(2, 255, 255)], note="آية الكرسي"),
        d("", 1, ("abudawud", 1523), ("tirmidhi", 2903), ("nasai", 1336), q=[(112, 1, 4), (113, 1, 5), (114, 1, 6)], note="الإخلاص والمعوذتان"),
        d("اللهم إني أسألك علما نافعا، ورزقا طيبا، وعملا متقبلا", 1, ("ibnmajah", 925), note="بعد صلاة الصبح"),
    ]),
    dict(id="sleep", title="أذكار النوم", en="Before sleep", icon="bed", items=[
        d("", 3, ("bukhari", 5017), q=[(112, 1, 4), (113, 1, 5), (114, 1, 6)], note="الإخلاص والمعوذتان"),
        d("", 1, ("bukhari", 2311), q=[(2, 255, 255)], note="آية الكرسي"),
        d("", 1, ("bukhari", 5009), ("muslim", 808), q=[(2, 285, 286)], note="خواتيم سورة البقرة"),
        d("", 1, ("abudawud", 5055), ("tirmidhi", 3403), q=[(109, 1, 6)], note="سورة الكافرون"),
        d("باسمك رب وضعت جنبي، وبك أرفعه، إن أمسكت نفسي فارحمها، وإن أرسلتها فاحفظها بما تحفظ به عبادك الصالحين", 1, ("bukhari", 6320), ("muslim", 2714)),
        d("اللهم خلقت نفسي وأنت توفاها، لك مماتها ومحياها، إن أحييتها فاحفظها، وإن أمتها فاغفر لها، اللهم إني أسألك العافية", 1, ("muslim", 2712)),
        d("اللهم قني عذابك يوم تبعث عبادك", 3, ("abudawud", 5045), ("tirmidhi", 3398)),
        d("باسمك اللهم أموت وأحيا", 1, ("bukhari", 6324)),
        d("سبحان الله", 33, ("bukhari", 5361), say=("muslim", 2695)),
        d("الحمد لله", 33, ("bukhari", 5361), say=("bukhari", 6312)),
        d("الله أكبر", 34, ("bukhari", 5361), say=("muslim", 595)),
        d("الحمد لله الذي أطعمنا وسقانا وكفانا وآوانا وكم ممن لا كافي له ولا مؤوي", 1, ("tirmidhi", 3396)),
        d("اللهم رب السموات ورب الأرض ورب العرش العظيم، ربنا ورب كل شيء، فالق الحب والنوى، ومنزل التوراة والإنجيل والفرقان، أعوذ بك من شر كل شيء أنت آخذ بناصيته. اللهم أنت الأول فليس قبلك شيء، وأنت الآخر فليس بعدك شيء، وأنت الظاهر فليس فوقك شيء، وأنت الباطن فليس دونك شيء، اقض عنا الدين وأغننا من الفقر", 1, ("muslim", 2713)),
        d("اللهم أسلمت نفسي إليك، وفوضت أمري إليك، ووجهت وجهي إليك، وألجأت ظهري إليك، رغبة ورهبة إليك، لا ملجأ ولا منجا منك إلا إليك، آمنت بكتابك الذي أنزلت، وبنبيك الذي أرسلت", 1, ("bukhari", 6313), ("muslim", 2710)),
    ]),
    dict(id="wake", title="الاستيقاظ", en="On waking", icon="wake", items=[
        d("الحمد لله الذي أحيانا بعد ما أماتنا، وإليه النشور", 1, ("bukhari", 6312)),
        d("الحمد لله الذي عافاني في جسدي، ورد علي روحي، وأذن لي بذكره", 1, ("tirmidhi", 3401)),
        d("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير. الحمد لله، وسبحان الله، ولا إله إلا الله، والله أكبر، ولا حول ولا قوة إلا بالله. اللهم اغفر لي", 1, ("bukhari", 1154), note="في الليل"),
        d("", 1, ("bukhari", 4569), ("muslim", 763), q=[(3, 190, 200)], note="خواتيم سورة آل عمران"),
    ]),
    dict(id="adhan", title="الأذان", en="The adhan", icon="adhan", items=[
        d("لا حول ولا قوة إلا بالله", 1, ("muslim", 385), note="عند الحيعلتين"),
        d("أشهد أن لا إله إلا الله وحده لا شريك له، وأن محمدا عبده ورسوله، رضيت بالله ربا وبمحمد رسولا وبالإسلام دينا", 1, ("muslim", 386)),
        d("اللهم صل على محمد وعلى آل محمد، كما صليت على إبراهيم وعلى آل إبراهيم، إنك حميد مجيد. اللهم بارك على محمد وعلى آل محمد، كما باركت على إبراهيم وعلى آل إبراهيم، إنك حميد مجيد", 1, ("bukhari", 3370), note="بعد الفراغ من الأذان"),
        d("اللهم رب هذه الدعوة التامة، والصلاة القائمة، آت محمدا الوسيلة والفضيلة، وابعثه مقاما محمودا الذي وعدته", 1, ("bukhari", 614)),
    ]),
    dict(id="wudu", title="الوضوء", en="Wudu", icon="water", items=[
        d("بسم الله", 1, ("nasai", 78), note="في أول الوضوء"),
        d("أشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمدا عبده ورسوله", 1, ("muslim", 234), note="بعد الفراغ منه"),
        d("اللهم اجعلني من التوابين، واجعلني من المتطهرين", 1, ("tirmidhi", 55), note="بعد الفراغ منه"),
    ]),
    dict(id="mosque", title="المسجد", en="The mosque", icon="mosque", items=[
        d("أعوذ بالله العظيم، وبوجهه الكريم، وسلطانه القديم، من الشيطان الرجيم", 1, ("abudawud", 466), note="عند الدخول"),
        d("اللهم افتح لي أبواب رحمتك", 1, ("muslim", 713), ("abudawud", 465), note="عند الدخول"),
        d("اللهم إني أسألك من فضلك", 1, ("muslim", 713), ("abudawud", 465), note="عند الخروج"),
        d("اللهم اجعل في قلبي نورا، وفي لساني نورا، واجعل في سمعي نورا، واجعل في بصري نورا، واجعل من خلفي نورا، ومن أمامي نورا، واجعل من فوقي نورا، ومن تحتي نورا، اللهم أعطني نورا", 1, ("muslim", 763), note="في الطريق إلى الصلاة"),
    ]),
    dict(id="home", title="البيت", en="Home", icon="home", items=[
        d("بسم الله، توكلت على الله، لا حول ولا قوة إلا بالله", 1, ("abudawud", 5095), ("tirmidhi", 3426), note="عند الخروج"),
        d("اللهم إني أعوذ بك أن أضل أو أضل، أو أزل أو أزل، أو أظلم أو أظلم، أو أجهل أو يجهل علي", 1, ("abudawud", 5094), note="عند الخروج"),
    ]),
    dict(id="food", title="الطعام والصيام", en="Food and fasting", icon="food", items=[
        d("بسم الله", 1, ("ibnmajah", 3264), note="قبل الطعام"),
        d("بسم الله أوله وآخره", 1, ("abudawud", 3767), note="لمن نسي التسمية في أوله"),
        d("الحمد لله الذي أطعمني هذا ورزقنيه من غير حول مني ولا قوة", 1, ("tirmidhi", 3458), ("ibnmajah", 3285), note="بعد الطعام"),
        d("الحمد لله كثيرا طيبا مباركا فيه، غير مكفي ولا مودع ولا مستغنى عنه ربنا", 1, ("bukhari", 5458), note="بعد الطعام"),
        d("اللهم بارك لهم في ما رزقتهم، واغفر لهم وارحمهم", 1, ("muslim", 2042), note="دعاء الضيف لمن أطعمه"),
        d("ذهب الظمأ، وابتلت العروق، وثبت الأجر إن شاء الله", 1, ("abudawud", 2357), note="عند الإفطار"),
    ]),
    dict(id="travel", title="السفر", en="Travel", icon="travel", items=[
        d("", 1, ("muslim", 1342), q=[(43, 13, 14)], note="عند الركوب"),
        d("اللهم إنا نسألك في سفرنا هذا البر والتقوى، ومن العمل ما ترضى، اللهم هون علينا سفرنا هذا، واطو عنا بعده، اللهم أنت الصاحب في السفر، والخليفة في الأهل، اللهم إني أعوذ بك من وعثاء السفر، وكآبة المنظر، وسوء المنقلب في المال والأهل", 1, ("muslim", 1342)),
        d("آيبون تائبون عابدون لربنا حامدون", 1, ("muslim", 1342), note="عند الرجوع"),
        d("أستودع الله دينك وأمانتك وخواتيم عملك", 1, ("tirmidhi", 3443), ("abudawud", 2600), note="المقيم للمسافر"),
        d("أستودعك الله الذي لا تضيع ودائعه", 1, ("ibnmajah", 2825), note="المسافر للمقيم"),
        d("أعوذ بكلمات الله التامات من شر ما خلق", 1, ("muslim", 2708), note="إذا نزل منزلا"),
    ]),
    dict(id="quran", title="مع القرآن", en="With the Quran", icon="quran", items=[
        d("سجد وجهي للذي خلقه، وشق سمعه وبصره، بحوله وقوته", 1, ("tirmidhi", 580), ("abudawud", 1414), ("nasai", 1129), note="في سجود التلاوة"),
        d("اللهم اكتب لي بها عندك أجرا، وضع عني بها وزرا، واجعلها لي عندك ذخرا، وتقبلها مني كما تقبلتها من عبدك داود", 1, ("tirmidhi", 579), ("ibnmajah", 1053), note="في سجود التلاوة"),
        d("سبحانك اللهم وبحمدك، أشهد أن لا إله إلا أنت، أستغفرك وأتوب إليك", 1, ("tirmidhi", 3433), ("abudawud", 4859), note="في ختام المجلس"),
    ]),
    dict(id="distress", title="الهم والكرب", en="Worry and distress", icon="heart", items=[
        d("لا إله إلا الله العظيم الحليم، لا إله إلا الله رب العرش العظيم، لا إله إلا الله رب السموات ورب الأرض ورب العرش الكريم", 1, ("bukhari", 6346), ("muslim", 2730), note="عند الكرب"),
        d("اللهم رحمتك أرجو، فلا تكلني إلى نفسي طرفة عين، وأصلح لي شأني كله، لا إله إلا أنت", 1, ("abudawud", 5090)),
        d("لا إله إلا أنت سبحانك إني كنت من الظالمين", 1, ("tirmidhi", 3505), note="دعوة ذي النون"),
        d("الله الله ربي لا أشرك به شيئا", 1, ("abudawud", 1525), ("ibnmajah", 3882)),
        d("اللهم إني أعوذ بك من الهم والحزن، والعجز والكسل، والجبن والبخل، وضلع الدين وغلبة الرجال", 1, ("bukhari", 6369)),
        d("اللهم اكفني بحلالك عن حرامك، وأغنني بفضلك عمن سواك", 1, ("tirmidhi", 3563), note="لقضاء الدين"),
        d("إنا لله وإنا إليه راجعون، اللهم أجرني في مصيبتي وأخلف لي خيرا منها", 1, ("muslim", 918), note="عند المصيبة"),
    ]),
    dict(id="istikhara", title="الاستخارة", en="Istikhara", icon="choice", items=[
        d("اللهم إني أستخيرك بعلمك، وأستقدرك بقدرتك، وأسألك من فضلك العظيم، فإنك تقدر ولا أقدر، وتعلم ولا أعلم، وأنت علام الغيوب. اللهم إن كنت تعلم أن هذا الأمر خير لي في ديني ومعاشي وعاقبة أمري، فاقدره لي ويسره لي ثم بارك لي فيه، وإن كنت تعلم أن هذا الأمر شر لي في ديني ومعاشي وعاقبة أمري، فاصرفه عني واصرفني عنه، واقدر لي الخير حيث كان ثم أرضني", 1, ("bukhari", 1166)),
    ]),
    dict(id="tasbih", title="التسبيح والاستغفار", en="Praise and forgiveness", icon="beads", items=[
        d("سبحان الله وبحمده", 100, ("bukhari", 6405), ("muslim", 2691)),
        d("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير", 100, ("bukhari", 3293), ("muslim", 2691)),
        d("لا إله إلا الله وحده لا شريك له، له الملك وله الحمد، وهو على كل شيء قدير", 10, ("hadeethenc", 5517)),
        d("سبحان الله وبحمده، سبحان الله العظيم", 1, ("bukhari", 6682), ("muslim", 2694)),
        d("سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر", 1, ("muslim", 2695)),
        d("لا حول ولا قوة إلا بالله", 1, ("bukhari", 6384), ("muslim", 2704)),
        d("رب اغفر لي وتب علي، إنك أنت التواب الرحيم", 100, ("abudawud", 1516)),
        d("أستغفر الله الذي لا إله إلا هو الحي القيوم، وأتوب إليه", 1, ("abudawud", 1517), ("tirmidhi", 3577)),
        d("اللهم صل على محمد وعلى آل محمد، كما صليت على إبراهيم وعلى آل إبراهيم، إنك حميد مجيد. اللهم بارك على محمد وعلى آل محمد، كما باركت على إبراهيم وعلى آل إبراهيم، إنك حميد مجيد", 1, ("bukhari", 3370)),
    ]),
    dict(id="sick", title="المرض والرقية", en="Illness", icon="sick", items=[
        d("لا بأس، طهور إن شاء الله", 1, ("bukhari", 5656), note="لمن يزور مريضا"),
        d("أسأل الله العظيم رب العرش العظيم أن يشفيك", 7, ("abudawud", 3106), ("tirmidhi", 2083), note="لمن يزور مريضا"),
        d("اللهم رب الناس، أذهب الباس، اشفه وأنت الشافي، لا شفاء إلا شفاؤك، شفاء لا يغادر سقما", 1, ("bukhari", 5743), note="لمن يزور مريضا"),
        d("باسم الله", 3, ("muslim", 2202), note="لمن به ألم"),
        d("أعوذ بالله وقدرته من شر ما أجد وأحاذر", 7, ("muslim", 2202)),
        d("أعوذ بكلمات الله التامة من كل شيطان وهامة، ومن كل عين لامة", 1, ("bukhari", 3371), note="لتعويذ الأولاد"),
    ]),
    dict(id="weather", title="المطر والريح", en="Rain and wind", icon="rain", items=[
        d("صيبا نافعا", 1, ("bukhari", 1032), note="إذا رأى المطر"),
        d("مطرنا بفضل الله ورحمته", 1, ("bukhari", 846), ("muslim", 71), note="بعد نزول المطر"),
        d("اللهم إني أسألك خيرها وخير ما فيها وخير ما أرسلت به، وأعوذ بك من شرها وشر ما فيها وشر ما أرسلت به", 1, ("muslim", 899), note="إذا عصفت الريح"),
        d("اللهم أهلله علينا باليمن والإيمان، والسلامة والإسلام، ربي وربك الله", 1, ("tirmidhi", 3451), note="عند رؤية الهلال"),
    ]),
]

TASHKEEL = "\u064b-\u0652\u0670"


def letters(w):
    w = re.sub("[أإآٱ]", "ا", w).replace("ى", "ي").replace("ة", "ه").replace("ؤ", "و").replace("ئ", "ي").replace("شيء", "شي")
    return re.sub("[^ا-ي]", "", re.sub(f"[{TASHKEEL}ـ]", "", w)).replace("ءء", "ء")


def clean(t):
    """The hadith's text as it is: without the invisible direction marks, one space between words."""
    t = re.sub("[\u200e\u200f\u202a-\u202e]", "", t)
    return re.sub(r"\s+([.،؛:؟])", r"\1", re.sub(r"\s+", " ", t)).strip()


BOOK = {b: json.loads((SRC / f"hd/{b}.json").read_text(encoding="utf8"))["hadiths"] for b in BOOKS}


def hadiths(book, n):
    """The narrations numbered [n] (Muslim has several under a number), and how the source is written."""
    if book == "hadeethenc":
        h = json.loads((SRC / f"he/h/{n}.json").read_text(encoding="utf8"))
        return [clean(h["hadeeth"])], f'{h["attribution"]}، موسوعة الأحاديث النبوية ({n})'
    key = "arabicnumber" if book == "muslim" else "hadithnumber"
    found = [clean(h["text"]) for h in BOOK[book] if str(h.get(key, h["hadithnumber"])).split(".")[0] == str(n) and h["text"].strip()]
    assert found, (book, n)
    if book not in ("bukhari", "muslim"):  # the rest: only what al-Albani graded hasan or better
        grade = [g["grade"] for h in BOOK[book] if h["hadithnumber"] == n for g in h["grades"] if g["name"] == "Al-Albani"]
        assert grade and re.match("Sahih|Hasan", grade[0]), (book, n, grade)
    return found, f"{BOOKS[book]} ({n})"


def copy(text, hadith):
    """The words of [text] as they are in [hadith], in order: (how many pieces, the words), or None."""
    want = [letters(w) for w in text.split()]
    has = [(letters(w), w) for w in hadith.split() if letters(w)]
    best = None
    for start in range(len(has)):
        if has[start][0] != want[0]:
            continue
        at, pieces, out = start, 1, []
        for i, w in enumerate(want):
            # the next word, or past what the narrator says in between: where the next three words are
            j = at
            if j >= len(has) or has[j][0] != w:
                ahead = [x for x, _ in has]
                j = next((k for k in range(at, len(has)) if ahead[k:k + 3] == want[i:i + 3]), None)
                if j is None:
                    break
                pieces += 1
            out.append(has[j][1])
            at = j + 1
        else:
            if best is None or pieces < best[0]:
                best = pieces, " ".join(out)
    return best


# a passage that starts inside its first ayah: at the word with these letters, this many words in
START = {(43, 13, 14): ("سبحن", 11)}
QURAN = json.loads((ROOT / "assets/riwayat/warsh/quran.json").read_text(encoding="utf8"))["words"]
MAP = json.loads((ROOT / "assets/tafsir/warsh_hafs.json").read_text(encoding="utf8"))


def warsh(q):
    """(surah, first, last) in Hafs's count as the app's Warsh ayahs: surah, first, last and, for one that starts
    inside an ayah, how many of its words come before."""
    s, a, b = q
    m = {int(k): v for k, v in MAP.get(str(s), {}).items()}
    ayahs = [x for x in sorted({w[2] for w in QURAN if w[1] == s and w[2]}) if any(a <= h <= b for h in m.get(x, [x]))]
    assert ayahs == list(range(ayahs[0], ayahs[-1] + 1))
    if q not in START:
        return [s, ayahs[0], ayahs[-1]]
    word, skip = START[q]
    assert letters([w[0] for w in QURAN if w[1] == s and w[2] == ayahs[0]][skip]) == word
    return [s, ayahs[0], ayahs[-1], skip]


out, wrong = [], 0
for c in CATEGORIES:
    items = []
    for x in c["items"]:
        text, kept = "", []
        for i, ref in enumerate(x["refs"] + ((x["say"],) if x["say"] else ())):
            narrations, name = hadiths(*ref)
            if x["q"] or (x["say"] and ref != x["say"]):
                kept.append([name, narrations[0]])  # what it says of the passage, or how many times: read by eye
                continue
            got = [(copy(x["text"], h), h) for h in narrations]
            got = sorted([g for g in got if g[0]], key=lambda g: g[0][0])
            if not got:
                if not text and ref in (x["refs"][0], x["say"]):
                    print("!! not in it:", c["id"], ref, x["text"][:60])
                    wrong += 1
                continue  # a second hadith worded otherwise: not named
            (pieces, words), h = got[0]
            if not text:
                text = re.sub('["“”]', "", words).strip(" .،")
                text = re.sub(r"\s+", " ", text)
                if pieces > 1:
                    print("pieces", pieces, c["id"], ref, "|", text)
            if ref != x["say"]:
                kept.append([name, h])
        items.append({k: v for k, v in dict(text=text, q=[warsh(q) for q in x["q"]], n=x["n"], note=x["note"], h=kept).items() if v})
    out.append(dict(id=c["id"], title=c["title"], en=c["en"], icon=c["icon"], items=items))
if wrong:
    raise SystemExit(f"{wrong} not found")
p = ROOT / "assets/learn/adhkar.json"
p.write_text(json.dumps(out, ensure_ascii=False, separators=(",", ":")), encoding="utf8")
print(p, p.stat().st_size, [(c["id"], len(c["items"])) for c in out])
