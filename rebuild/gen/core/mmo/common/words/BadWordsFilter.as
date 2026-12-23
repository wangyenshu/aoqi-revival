// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.words
{
   import com.adobe.utils.ArrayUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import mmo.common.DateUtil;
   import mmo.common.Text;
   import mmo.common.badwordsfilter.WordFilter;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   
   public class BadWordsFilter
   {
      
      private static var _wordsFilter:WordFilter;
      
      private static var _hadDownloadAllDataFromUrl:Boolean;
      
      private static var _semaphore:int;
      
      private static var _hadInited:Boolean;
      
      public static const replaceString:String = "*";
      
      private static var badWordPattern:RegExp = null;
      
      private static const allStrPattern:RegExp = /[ —0-9a-z一-龥!-〞︰-￥]+/gi;
      
      private static var _userDefSensiveDicts:Array = ["艹","我艹","他妈的","艹","我艹","他妈的","ISIS","断袖","拉拉","GL","BL","断背","分尸","GV","后入式","69","鞭尸","上吊","汁男","妈卖批","六合彩","十九大","19大","第十九大","第19大","三去轮","的b","王八","下面痒","第16大","车仑功","3去轮","QQ","插逼小天后","插逼","女票女昌大队","女票女昌","嫖娼","嫖","娼","贩黄大队","贩黄","儿子们尽管轮爹","轮爹","大湿胸","湿胸","爱到深处衣自脱","蘑菇想tian你b","tian你b","插菊狂魔丶","插菊","吻她胯下雏菊","胯下","吻她胯下","胯下雏菊","吻她雏菊","老姐我想添你逼","添你逼","你逼","舔你逼","舔逼","tian你","tian你逼","林忆妹妹水真多","水真多","水多","诸君来开我菊花","开我菊花","我要操逼啊","操逼","妹妹玩弄我巨物","玩弄","玩弄我巨物","我巨物","巨物","玩我","佰佃他爹","佰佃","百田","插逼小霸王","谁骂我我草谁妈","草谁妈","草妈","最爱女儿爆蛋啦","爆蛋","女儿爆蛋","马勒戈壁","停车做嗳枫林晚","做嗳","停车做嗳","玮哥我草拟大爷","草拟大爷","草大爷","奥币扫头像九折","扫头像九折","扫头像8折","奥币扫头像8折","奥币扫头像八折","扫头像八折","蓝蓝最爱操逼","穷人执刀捅菊花","执刀","执刀捅菊花","捅菊花","谁打我草谁妈","潘星澎我鈤你艿","我鈤你艿","我鈤","你艿","我鈤你","鈤艿","白田死妈","死妈","白田","白田死","瑶瑶水多爱鈤她","爱鈤她","鈤她","下面很简单","来插姐姐的小洞","姐姐的小洞","插姐姐的小洞","帝王梦佰佃他爹","我ri你个龟儿子","龟儿子","ri你个龟儿子","ri你","ri你个","个龟儿子","草她别说爽","草她","她别说爽","卖小黄书的提莫","卖小黄书","小黄书","我射萝莉不戴套","我射萝莉","萝莉不戴套","射萝莉不戴套","不戴套"
      ,"戴套","一夜七次郎i","一夜","七次郎","妹妹夜袭男宿舍","妹妹夜袭","妹妹夜袭男","少女抠逼喷白浆","少女抠逼","抠逼喷白浆","喷白浆","少女抠逼喷","我有洞你插吗","我有洞","有洞你插吗","我有洞你插","小哥哥搞搞吗","小哥哥搞搞","搞搞吗","草她别说爽","姐姐我想深入你","我想深入你","深入你","搓逼大师","搓逼","逼大师","姐姐小洞深又紧","小洞深又紧","洞深又紧","胸之大罩只遮半","大罩只遮半","胸之大罩","妹妹抠逼直喷水","抠逼直喷水","逼直喷水","佰佃他爹帝王梦","今天内裤啥颜色","内裤啥颜色","天内裤","小姐姐乖腿张开","腿张开","啪啪三岁小可爱","啪啪三岁","看有个没穿裤子","没穿裤子","Let_Me射哭丷你","射哭","射哭你","射哭丷你","红衣军","八路军","红衣军第八路军","梦里玩她千百遍","梦里玩她","玩她千百遍","奶大真烦恼","奶大","帝王梦佰佃他爹","官方内部账号","内部账号","官方内部","官方账号","小哥哥掾交吗","掾交","小哥哥掾交","揉奶","姐姐我要深入你","揉奶大师","轻抚腿中唇","腿中唇","老姐我想填你逼","填你逼","我想填你逼","巨根","我想太阳","揉你","揉揉逼","抠逼","我是你的爹","我是你爹","你爹","扯掉内裤任你餂","餂","扯掉内裤","内裤","妹妹氺多耐襙","氺多耐襙","耐襙","冬瓜是你的亲爹","官方外部账号","官方账号","官方","张土豆爱吃翔","吃翔","风吹裤裆鸡霸爽","裤裆","鸡霸爽","裤裆鸡霸爽","风吹裤裆","鸡霸","杜姐我要捅你洞","我要捅你洞","捅你洞","林忆我要揉你詾","我要揉你詾","揉你詾","小姐姐和我做嘛","和我做","妹纸让我射一炮","射一炮","射一","射炮","让我射一炮","我射一炮","畅畅几把18cm","几把","几把18cm","18cm","不要忘了带TT","带TT","忘了带TT","不要带TT","要带TT","一夜情","搂着凌歌舔蕾姆","舔","妹纸就射一下嘛","射一下","夜御百女枪不倒","夜御百女","百女枪不倒","枪不倒","妹纸让我射一发","射一发"
      ,"苍丶老师丿好紧","苍丶老师","好紧","苍老师好紧","妹纸让我射一下","哥哥我想舔你茎","舔你茎","茎","我想舔你茎","舔你","哥哥我要含你雕","含你","含你雕","我要含你雕","爆菊大帝","爆菊","妹子我要破你膜","破你膜","破膜","尐禽兽i","禽兽","妹妹我要舔你菊","舔你菊","我要舔你菊","舔菊","你马的的b","马的的b","马b","马的b","姐姐可以射脸吗","射脸","可以射脸吗","可以射脸","2b们快看看","2b","妹子我想舔你比","舔你比","舔比","顶你个肺","顶个肺","顶你肺","毁你全家","毁全家","我爱你谭嘉欣","清高受全家暴毙","清高受","全家暴毙","暴毙","高清兽精尽人亡","高清兽","精尽","人亡","精尽人亡","我喜欢舔比","舔比","1泥马","儿子们来撸爹啊","撸爹","儿子们","小心下面丨沙比","沙比","潘星澎诚信操逼","操逼","棍棍我想舔你菊","我想舔你菊","舔你菊","未闻女娇喘","娇喘","姐姐我要破你膜","我要破你膜","破你膜","破膜","夜受十男菊不烂","夜受十男","菊不烂","你们都是垃圾","垃圾","你们都是智障","智障","苏天大吊缠小腰","大吊","知白最爱射入她","射入","你麻痹","知白夜夜爱操逼","SB中的sb","天殺星精尽人亡","一夜温存丶","吊炸天","高清兽断子绝孙","断子绝孙","绝孙","断zi绝孙","在座各位都垃鸡","垃鸡","逼逼傻","妹子让我射一射","射一射","念念最爱操逼丶","亲来搞基吧","来搞基","搞基","装逼过头","装逼","强V女干","强女干","弓虽女干","你真是太垃圾","儿子丿叫灬爸爸","EXO马勒戈壁","马勒戈壁","知白最爱操逼丶","徐缺戏狗子","戏狗子","裤裆下湿了","湿了","叫爸爸","龙骑士饥渴","饥渴","天然乳胶避孕T","避孕T","乳胶避孕T","乳胶","脱她","脱她内裤吃她水","吃她水","沈欣妹妹口活好","口活","工口","口工","制杖沉梦狗东西","狗东西","儿子们快来认爹","认爹","行者戳爆你菊花","戳爆","习习大大123","习大大","习习大大","习大"
      ,"六合彩","晚上约吗","约吗","昭昭我要攃你穴","攃你穴","攃穴","我想么佳儿屁骨","屁骨","么屁骨","你加我你是狗哼","狗哼","猴子我想捅你洞","捅你洞","梦蝶内裤透明色","帅哥来日我啊","日我","嫂女来干","来干","嫂女","炒尼马滴","炒尼马","尼马","交际花1","交际花","潘星澎诚信打炮","打炮","妹妹下面给你吃","妹妹下面","三岁胯下辱星辰","胯下","星辰女尤含吾雕","含吾雕","含雕","吗逼","4632你吗逼的","器大活好荣二狗","器大活好","活好","全是SB","奶球","会飞的奶球","畅畅活好爱被鈤","爱被鈤","你的菊花我的手","干掉柯雨杰","毒贩","毒贩夫妇14","贩毒","毒品","冰毒","安全套要带好","安全套","带好安全套","搂着蕾姆舔凌歌","草了","我想草了潘梦蝶","草了潘梦蝶","姐吸tian取精","吸tian取精","吸tian","取精","拍拍拍","草YOu8的球","卖套的猥琐大叔","卖套","稳操怀中人","稳操","人品狗是我儿子","衍生器小泬很紧","小泬","小泬很紧","畅畅bb喷水","bb喷水","b喷水","欠操","妹子就是欠操丶","操学姐不带tao","操学姐","不带tao","萝莉易推却难上","我去打灰机","打灰机","四大撸床","撸床","乐开了房","开了房","妹妹我想射一发","大傻吊","掀裙迷人情","掀裙","玩弄0女人","玩弄","玩女人","妹纸可以射一下","坐看下面在插逼","看下面","插逼","下面在插逼","下面在插","MMP的你","杀他全家","杀全家","你有病吧","你有病","sb之群","站起身子直插入","插入","故事配酒你配狗","你配狗","请含朕龙根丶","含朕龙根","含龙根","龙根","抬起批股等插入","抬起批股","批股","插入批股","竞技怼我死个妈","死个妈","八路军正规军","正规军","我是你爸爸丶","你爸爸带飞咯","操B大哥","操B","萨比","孤儿弟弟来锤我","打你父亲良心呢","旧岛废狗来锤哥","废狗","旧岛废狗来打姐","旧岛孤儿满大街","智障儿童的相聚","骂我的是狗3306","骂我的是狗"
      ,"MMP无敌","旧岛一群丑逼嗨","丑逼嗨","知道你是孤儿吗","啪啪","腿张开","贤狗是我儿","星行天帝是孤儿","干掉柯雨杰的爹","孤儿来锤爸爸啊","看啥看我是你爸","搓逼","姐姐小洞宽又长","小洞","小洞宽又长","去TM的爱情","去TM的","小姐姐处对象么","戴套","我射","SB","插姐姐","蓝蓝最爱操逼丶","1314贤狗他野爹","吻她","添你逼","劳资","劳资社保部","亻尔","氵舌","氺多","抖S","抖M","吻下边","器大","本仙女Bi超甜","您妈下面有蛆","下面","我的币会喷水","喷水","杨清柠小嫩逼","嫩逼","我要草范冰冰","你配你马个臭b","臭b","郑国民智障","智障","我全家si了","大J插小b","插小b","忘忘插的我好疼","好疼","吊大持久","持久","娶个表妹做婆娘","逼粉茓紧耐操","耐操","杨清柠的小嫩逼","我下面给策划吃","今天你交配了吗","交配","女策让我不逮套","aoqi策划死了妈","縁聚圣皇的野爹","逼粉耐操","狗币aoqi死策划","橘子崽种死个m","小姐姐看丁丁吗","看丁丁","婶婶b儿镶钻石","孤儿策划si了妈","孤儿","潘凯东狗崽种","刘志伟的野爹","孤儿凹奇死了妈","孤儿继续接力我","警察局局长","弟弟子辰死马仔","在座的都我儿子","吊打一切不服狗","给爷滚","孤儿王王栎鑫","欧尼酱快上我","上我","玥玥小茓真紧","小茓","策划先死一个妈","迈号有意找我","孤儿一枫是渣渣","专打贤狗儿","孤儿竞技场再见","孤儿一枫是废物","吊打各种孤儿","孤儿游戏玩个锤","手扣女策划香逼","香逼","女策劃胖次真香","手扣女策劃逼","手扣","女策划胸真的小","孤儿风神的野爹","废物风神叫你ma","风神弟弟真废物","废物风神快叫爹","我是你爸","风神联盟的孤儿","风神孤儿的野爹","贤狗别满大街跑","爷的j儿纹金龙","妹妹洞洞好痒","洞洞","求求你别射里面","射里面","小萝莉胖次真香","妹妹洞洞痒","洞洞痒","老gonggan我","色黄再次","我是你爸爸","缘聚都是我儿子","男男记得用套","用套","哥哥不要射里面","呵呵你吗的"
      ,"借个洞洞暖棒棒","就要射在里面嘿","天灾我是你爸","踹死任何百佃狗","哥哥要揉揉看吗","风雨都是孤儿","网恋吗我萝莉音","你爸爸我来了","来啊撸管","撸管","韦涛你死了","同性也要待套","你好垃圾啊鬼才","你母亲过世真早","少女抠洞出白浆","抠洞","你爸爸","你是神经病吗","模仿b来挨骂","垃圾一群","寂寞娇喘","粗大持久硬长","沙比败天田鼠","内部人员","狂餂猛夹就不喷","啃爆你的基","污男一枚","污男","污女","我会躺好任你射","躺好","妹妹氺多洞洞深","舞动巨根的少女","花泽鈤狗么五折","冬瓜我是你的爸","不跟孤儿自己玩","揉你","揉揉逼","抠逼","我是你的爹","我是你爹","扯掉内裤任你餂","内裤","妹妹氺多耐襙","冬瓜是你的亲爹","官方外部账号","张土豆爱吃翔","风吹裤裆鸡霸爽","杜姐我要捅你洞","林忆我要揉你詾","小姐姐和我做嘛","妹纸让我射一炮","射一","畅畅几把18cm","不要忘了带TT","带TT","一夜一夜情情人丶","一夜情","搂着凌歌舔蕾姆","舔","妹纸就射一下嘛","夜御百女枪不倒","妹纸让我射一发","苍丶老师丿好紧","妹纸让我射一下","哥哥我想舔你茎","舔你","哥哥我要含你雕","含你","爆菊大帝","爆菊","妹子我要破你膜","破你膜","尐禽兽i","妹妹我要舔你菊","你马的的b","姐姐可以射脸吗","2b们快看看","妹子我想舔你比","顶你个肺","毁你全家","我爱你谭嘉欣","清高受全家暴毙","高清兽精尽人亡","精尽人亡","我喜欢舔比","舔比","1泥马","儿子们来撸爹啊","小心下面丨沙比","潘星澎诚信操逼","操逼","棍棍我想舔你菊","未闻女娇喘","娇喘","姐姐我要破你膜","夜受十男菊不烂","你们都是垃圾","你们都是智障","苏天大吊缠小腰","知白最爱射入她","射入","你麻痹","知白夜夜爱操逼","SB中的sb","天殺星精尽人亡","一夜温存丶","吊炸天","高清兽断子绝孙","在座各位都垃鸡","逼逼傻","妹子让我射一射","射一射","念念最爱操逼丶","亲来搞基吧","装逼过头","强V女干","你真是太垃圾","儿子丿叫灬爸爸","EXO马勒戈壁"
      ,"知白最爱操逼丶","徐缺戏狗子","裤裆下湿了","湿了","叫爸爸","龙骑士饥渴","饥渴","天然乳胶避孕T","脱她","脱她内裤吃她水","沈欣妹妹口活好","口活","制杖沉梦狗东西","儿子们快来认爹","行者戳爆你菊花","习习大大123","习习大大","六合彩","晚上约吗","昭昭我要攃你穴","攃你穴","我想么佳儿屁骨","屁骨","你加我你是狗哼","猴子我想捅你洞","捅你洞","梦蝶内裤透明色","帅哥来日我啊","日我","嫂女来干","炒尼马滴","交际花1","交际花","潘星澎诚信打炮","打炮","妹妹下面给你吃","妹妹下面","三岁胯下辱星辰","胯下","星辰女尤含吾雕","吗逼","4632你吗逼的","器大活好荣二狗","器大活好","全是SB","奶球","会飞的奶球","畅畅活好爱被鈤","你的菊花我的手","干掉柯雨杰","毒贩夫妇14","安全套要带好","搂着蕾姆舔凌歌","草了","我想草了潘梦蝶","姐吸tian取精","取精","拍拍拍","草YOu8的球","卖套的猥琐大叔","稳操怀中人","人品狗是我儿子","衍生器小泬很紧","畅畅bb喷水","欠操","妹子就是欠操丶","操学姐不带tao","不带tao","萝莉易推却难上","我去打灰机","四大撸床","撸床","乐开了房","妹妹我想射一发","大傻吊","掀裙迷人情","玩弄0女人","妹纸可以射一下","坐看下面在插逼","看下面","插逼","MMP的你","杀他全家","你有病吧","sb之群","站起身子直插入","插入","故事配酒你配狗","请含朕龙根丶","抬起批股等插入","竞技怼我死个妈","八路军正规军","我是你爸爸丶","你爸爸带飞咯","操B大哥","操B","萨比","孤儿弟弟来锤我","打你父亲良心呢","旧岛废狗来锤哥","旧岛废狗来打姐","旧岛孤儿满大街","智障儿童的相聚","骂我的是狗3306","MMP无敌","旧岛一群丑逼嗨","知道你是孤儿吗","啪啪","腿张开","贤狗是我儿","星行天帝是孤儿","干掉柯雨杰的爹","孤儿来锤爸爸啊","看啥看我是你爸","搓逼","姐姐小洞宽又长","小洞","去TM的爱情","小姐姐处对象么","戴套","我射","SB","插姐姐","蓝蓝最爱操逼丶"
      ,"1314贤狗他野爹","吻她","添你逼","劳资社保部","插逼小天后","女票女昌大队","贩黄大队","儿子们尽管轮爹","大湿胸","爱到深处衣自脱","蘑菇想tian你b","插菊狂魔丶","吻她胯下雏菊","老姐我想添你逼","林忆妹妹水真多","诸君来开我菊花","我要操逼啊","妹妹玩弄我巨物","佰佃他爹","插逼小霸王","谁骂我我草谁妈","最爱女儿爆蛋啦","马勒戈壁","停车做嗳枫林晚","玮哥我草拟大爷","奥币扫头像九折","蓝蓝最爱操逼","穷人执刀捅菊花","谁打我草谁妈","潘星澎我鈤你艿","白田死妈","瑶瑶水多爱鈤她","下面很简单","来插姐姐的小洞","帝王梦佰佃他爹","我ri你个龟儿子","草她别说爽","卖小黄书的提莫","我射萝莉不戴套","一夜七次郎i","妹妹夜袭男宿舍","少女抠逼喷白浆","我有洞你插吗","小哥哥搞搞吗","姐姐我想深入你","搓逼大师","姐姐小洞深又紧","胸之大罩只遮半","妹妹抠逼直喷水","佰佃他爹帝王梦","今天内裤啥颜色","小姐姐乖腿张开","啪啪三岁小可爱","看有个没穿裤子","Let_Me射哭丷你","红衣军第八路军","梦里玩她千百遍","奶大真烦恼","官方内部账号","小哥哥掾交吗","姐姐我要深入你","揉奶大师","轻抚腿中唇","老姐我想填你逼","性念","诚信缘交","乃子","死个M","我的身体给你碰","是孤儿","下面痒","黑逼","身下受","丧田你吗死了","缘交","sao女","sao母狗","sao姐姐","sao妹妹","sao","马蚤","淫荡","yin荡","卖yin","卖搔","性奴","luo","luo图","母狗","污聊","聊污","污妹","色的","色妹","色姐","色哥","色妈","色爸","色弟","污","wu","巫","乌","wen爱","男生下面","女生下面","男生射","我下面","你下面","看下面","看男","看女","能看的","爱爱","内内","比比粉粉","扣逼","啪啪","做嗳","给你看","给我看","给看","下面大","下面很大","下面好大","下面好干","下面干","下面好痒","下面痒","下面好湿","下面湿","下面水","下面","吓面"
      ,"好痒","好湿","水好多","又大又粗","看我洞","女奴","shipin","自个慰","视个频","视pin","卖网站","卖wu网","卖色","簧色网","不穿衣","没穿衣","看我","lu管","撸","看屌","我射","射牛奶","射jing","射j","精ye","看xiong","看胸","肉便器","揷","强j","软件","私照","私密","卖照","照片","wu照","污照","不正经照","羞羞照","皇片","jiao喘","奶狗","让你爽","你射","射出来","包你爽","包爽","包夜","性活","几把","鸡巴","鸡8","huang网","huang片","簧片","黄网","黄软","黄tu","黄图","色片","看片","互看","互kan","互相看","艹","文薆","看j","丝袜","黑丝","诱惑","炮友","出号","卖号","高价收","出此号","麦号","换号","骚","搔","小穴","小茓","水多","经液","流白浆","湿","网站","网址","卖女","射","逼","出售","ruo聊","bb","bi","喷水","两腿之间","两腿中间","两腿间","奥币","澳币","送红宝石","给红宝石","送会员","给会员","送晶钻","给晶钻","送奥晶","给奥晶","微信","支付","给钱","免费看","女仆","男仆","调教","tiaojiao","共号","充钱","妹妹","我玩","加Q","加企鹅","扣扣","抠抠","加扣","加抠","扣号","抠号","送蓝宝石","给蓝宝石","充蓝宝石","送星币","给星币","充星币","送VIP","给VIP","充VIP","充年费","送年费","给年费","充会员","充红宝石","送超红","送超级红宝","给超红","给超级红宝","送钻石","给钻石","充钻石","送神羽骑士","给神羽骑士","充神羽骑士","送羽贝","给羽贝","充羽贝"];
      
      private static var _userDefSpliterDicts:Array = [];
      
      private static const tabNewLinePattern:RegExp = /[\t\n\r]/g;
      
      private static const dblSpacePattern:RegExp = /[ ]{2,}/g;
      
      public function BadWordsFilter()
      {
         super();
      }
      
      private static function get need2initOrDownload() : Boolean
      {
         if(_wordsFilter == null || !_hadInited)
         {
            return true;
         }
         return false;
      }
      
      private static function initFilterInstance() : void
      {
         if(need2initOrDownload)
         {
            _wordsFilter = new WordFilter(_userDefSensiveDicts,_userDefSpliterDicts);
            _hadInited = true;
         }
      }
      
      private static function loadSplitData(param1:String) : void
      {
         var _loc2_:URLRequest = new URLRequest(param1);
         var _loc3_:URLLoader = new URLLoader();
         _loc3_.dataFormat = URLLoaderDataFormat.TEXT;
         _loc3_.load(_loc2_);
         _loc3_.addEventListener(Event.COMPLETE,onSplitDataComplete);
         _loc3_.addEventListener(IOErrorEvent.IO_ERROR,onError);
         _loc3_.addEventListener(SecurityErrorEvent.SECURITY_ERROR,onSecurityError);
      }
      
      private static function loadSensitiveData(param1:String) : void
      {
         var _loc2_:URLRequest = new URLRequest(param1);
         var _loc3_:URLLoader = new URLLoader();
         _loc3_.dataFormat = URLLoaderDataFormat.TEXT;
         _loc3_.load(_loc2_);
         _loc3_.addEventListener(Event.COMPLETE,onSensitiveDataComplete);
         _loc3_.addEventListener(IOErrorEvent.IO_ERROR,onError);
         _loc3_.addEventListener(SecurityErrorEvent.SECURITY_ERROR,onSecurityError);
      }
      
      private static function onSecurityError(param1:SecurityErrorEvent) : void
      {
         _semaphore = 0;
         removeUrlloader(URLLoader(param1.target));
      }
      
      private static function onError(param1:Event) : void
      {
         _semaphore = 0;
         removeUrlloader(URLLoader(param1.target));
      }
      
      private static function onSensitiveDataComplete(param1:Event) : void
      {
         var _loc2_:URLLoader = URLLoader(param1.target);
         removeUrlloader(_loc2_);
         ++_semaphore;
         var _loc3_:String = _loc2_.data;
         var _loc4_:Array = _loc3_.split(/\s+/g);
         _userDefSensiveDicts = _userDefSensiveDicts.concat(_loc4_);
         _userDefSensiveDicts = ArrayUtil.createUniqueCopy(_userDefSensiveDicts);
         if(_semaphore >= 2)
         {
            _hadDownloadAllDataFromUrl = true;
            _wordsFilter = new WordFilter(_userDefSensiveDicts,_userDefSpliterDicts);
         }
      }
      
      private static function onSplitDataComplete(param1:Event) : void
      {
         var _loc2_:URLLoader = URLLoader(param1.target);
         removeUrlloader(_loc2_);
         ++_semaphore;
         var _loc3_:String = _loc2_.data;
         var _loc4_:Array = _loc3_.split(/\s+/g);
         _userDefSpliterDicts = _userDefSpliterDicts.concat(_loc4_);
         _userDefSpliterDicts = ArrayUtil.createUniqueCopy(_userDefSpliterDicts);
         if(_semaphore >= 2)
         {
            _hadDownloadAllDataFromUrl = true;
            _wordsFilter = new WordFilter(_userDefSensiveDicts,_userDefSpliterDicts);
         }
      }
      
      private static function removeUrlloader(param1:URLLoader) : void
      {
         param1.removeEventListener(Event.COMPLETE,onSplitDataComplete);
         param1.removeEventListener(Event.COMPLETE,onSensitiveDataComplete);
         param1.removeEventListener(IOErrorEvent.IO_ERROR,onError);
         param1.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,onSecurityError);
      }
      
      public static function checkWord(param1:String, param2:Boolean = false) : Boolean
      {
         var _loc3_:Boolean = false;
         var _loc4_:Array = null;
         var _loc5_:* = undefined;
         var _loc6_:Boolean = false;
         if(param2)
         {
            param1 = removeSpace(param1);
            _loc3_ = true;
            _loc4_ = ["0","1","2","3","4","5","6","7","8","9"];
            _loc5_ = 0;
            while(_loc5_ < param1.length)
            {
               if(_loc4_.indexOf(param1.charAt(_loc5_)) == -1)
               {
                  _loc3_ = false;
                  break;
               }
               _loc5_++;
            }
            if(_loc3_)
            {
               return true;
            }
            initFilterInstance();
            param1 = removeSpace(param1);
            _loc6_ = _wordsFilter.isIllegalText(param1);
            return !_loc6_;
         }
         initFilterInstance();
         param1 = removeSpace(param1);
         _loc6_ = _wordsFilter.isIllegalText(param1);
         return !_loc6_;
      }
      
      public static function applyFilter(param1:String, param2:Boolean = true) : String
      {
         initFilterInstance();
         param1 = removeSpace(param1);
         param1 = _wordsFilter.filterIllegalText(param1);
         if(param2)
         {
            param1 = Text.SBCtoDBC(param1);
         }
         return param1;
      }
      
      public static function get isBanned() : Boolean
      {
         var _loc1_:Number = Number(DateUtil.getServerTimeInMS());
         var _loc2_:Boolean = _loc1_ > new Date("2021/06/04").time && _loc1_ < new Date("2021/06/05 2:0:0").time;
         var _loc3_:Boolean = _loc1_ > new Date("2021/07/01").time && _loc1_ < new Date("2021/07/02 2:0:0").time;
         var _loc4_:Boolean = _loc1_ > new Date("2022/10/15").time && _loc1_ < new Date("2022/10/25 2:0:0").time;
         return _loc2_ || _loc3_ || _loc4_;
      }
      
      public static function setBannedState(param1:DisplayObject, param2:String = "聊天系统暂时升级维护，敬请期待~") : void
      {
         var _loc3_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         _loc3_.applyGrayWithTips(param1,param2);
         if(param1 is Sprite)
         {
            (param1 as Sprite).buttonMode = false;
         }
      }
      
      public static function showBannedDialog() : void
      {
      }
      
      public static function maskBannedWords(param1:String) : String
      {
         var _loc2_:Array = null;
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         if(BadWordsFilter.isBanned)
         {
            _loc2_ = ["89","64","八九","六四","⑧⑨","⑥④","捌玖","陆肆","学运","學運","xueyun","大学生运动","大學生運動","daxueshengyundong"];
            for each(_loc3_ in _loc2_)
            {
               _loc4_ = "";
               _loc5_ = 0;
               while(_loc5_ < _loc3_.length)
               {
                  _loc4_ += "*";
                  _loc5_++;
               }
               param1 = param1.replace(new RegExp(_loc3_,"g"),_loc4_);
            }
         }
         return param1;
      }
      
      private static function removeSpace(param1:String) : String
      {
         param1 = param1.replace(tabNewLinePattern,"");
         return param1.replace(dblSpacePattern,"");
      }
      
      private static function isNumber(param1:String) : Boolean
      {
         if(!isNaN(Number(param1)))
         {
            return true;
         }
         return false;
      }
      
      private static function replaceBadWord(param1:String) : String
      {
         var _loc3_:String = null;
         var _loc2_:String = param1;
         for each(_loc3_ in WordsData.getBadWordsList())
         {
            _loc2_ = replaceMatchPatternStr(_loc2_,_loc3_);
         }
         return _loc2_;
      }
      
      private static function replaceMatchPatternStr(param1:String, param2:String) : String
      {
         var _loc9_:String = null;
         var _loc10_:String = null;
         var _loc11_:int = 0;
         var _loc12_:String = null;
         var _loc3_:RegExp = new RegExp(param2,"gi");
         var _loc4_:Array = param1.match(_loc3_);
         if(_loc4_.length <= 0)
         {
            return param1;
         }
         var _loc5_:RegExp = /\./gi;
         var _loc6_:String = param2.replace(_loc5_,"");
         if(_loc6_ == "")
         {
            return param1;
         }
         var _loc7_:Array = _loc6_.split("*");
         var _loc8_:Array = [];
         for each(_loc10_ in _loc4_)
         {
            _loc9_ = _loc10_;
            for each(_loc12_ in _loc7_)
            {
               _loc9_ = _loc9_.toLocaleLowerCase().replace(_loc12_.toLocaleLowerCase(),replaceString);
            }
            _loc9_ = replaceMatchPatternStr(_loc9_,param2);
            _loc8_.push(_loc9_);
         }
         _loc11_ = 0;
         while(_loc11_ < _loc8_.length)
         {
            param1 = param1.replace(_loc4_[_loc11_],_loc8_[_loc11_]);
            _loc11_++;
         }
         return param1;
      }
      
      private static function ensureWordLoaded() : void
      {
         if(badWordPattern == null)
         {
            BadWordsFilter.loadBadWords();
         }
      }
      
      private static function loadBadWords() : void
      {
         var _loc2_:String = null;
         var _loc1_:* = "";
         for each(_loc2_ in WordsData.getBadWordsList())
         {
            if(_loc1_ == "")
            {
               _loc1_ = _loc2_;
            }
            else
            {
               _loc1_ += "|" + _loc2_;
            }
         }
         badWordPattern = new RegExp(_loc1_,"gi");
      }
   }
}

