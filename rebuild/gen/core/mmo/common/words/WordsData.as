// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.words
{
   import flash.system.ApplicationDomain;
   
   public class WordsData
   {
      
      private static var inputFilterPatternList:* = ["^ *$","\\d\\D*\\d\\D*\\d\\D*\\d\\D*\\d\\D*\\d\\D*\\d\\D*\\d\\D*\\d\\D*\\d\\D*\\d","\\d{5}","h *t *t *p *: */ */ *\\w+ *\\. *\\w+ */?","w *w *w *\\. *[\\w\\.]+ */?"];
      
      private static var rumorPatternList:* = ["(((发送|发|传|傳|传达)(給|到|给|洽))|告诉|给|转向)(.*)([0-9一二三四五六七八九十]+)((个|位)(你的)*(好友|在线好友)|好友|人|个人|((个|位)奥奇)|(个|位)小奥奇|奥奇小屋)(.*)(否则|得到|获得|噩梦|礼服|恶梦|金币|领取|领|给你|礼物|砖石|钻石|礼品|没有告诉|(如果(没|不|没有|沒有)(发|传|傳)))","小精灵(.*)胆结石(.*)会死","如果不(.){10}封你的号","(爸爸|妈妈)(.*)(撞死)(.*)(绝症)","(惨死的巫婆)(.*)(指甲涂一层)","(奥奇传说)(.*)(最可恶的奥奇)","(传播给很多很多人)(.*)(如果不发)","(太毒了|太狠了)(.*)(不发不行)","小精灵都疯了","(女孩)(.*)(猛鬼)(.*)(凶手)","(骂了得奖)(.*)(加油骂)","(撞死)(.*)(绝症)","(禁言)(.*)(屡教不改)(.*)(无恶不作)","给([0-9一二三四五六七八九十]+)(个小奥奇|小奥奇)(.*)如果不发(.*)领取","发给([0-9一二三四五六七八九十]+)(个好友)(.*)公主房","(开通VIP)(.*)(偷钱)(.*)(一时的利益)","(冷冰冰的金币)(.*)(珍贵的友情)","(周一:给W阿姨寄信)(.*)(周六:调查反对和不反对)","(GM们)(.*)(太不公平)(.*)(贵贱之分)","(置尊严于门外)(.*)(金钱游戏)(.*)(网络奴隶)","(抗击奥奇)","(厕所)(.*)(脖子)(.*)(乱砍)","(2B)(.*)(惨案)(.*)(头颅)","(消息|讯息|信)(((发送|发|传|传达)(給|给|洽))|告诉|给|转向)(.*)([0-9一二三四五六七八九十]+)((个|位)(在线|在线的)*(传说民|好友|好朋友)|人|个人|((个|位)奥奇)|((个|位)小奥奇)|奥奇小屋)","(看完不傳者)(.*)(屍體)","(冤鬼|孤魂野鬼|活埋)","(VIP|vip|Vip)(.*)(荣华富贵)(.*)(虚荣心)","(发给)([0-9一二三四五六七八九十]+)(个*)((以上的网友|不一样的人|有留言(本|板)的(人|奥奇))|(.*)(奥币))"
      ,"(冤鬼|孤魂野鬼|活埋)","(红宝石)(.*)(夺走)([0-9一二三四五六七八九十]+)(个*)(小*)(奥奇的眼睛)","(要让([0-9一二三四五六七八九十]+)个人知道)","(密码骗来给我)","(消息(.)*([0-9一二三四五六七八九十]+)(位|个)(奥奇|小奥奇)的留言本)","((盗别人的号|盗号|通缉犯)(.*)((信息|消息)(告诉|发给)(你)*)([0-9一二三四五六七八九十]+))","(不在线的也算)","(香香水珠(.)*(盗号|盗别人的号))","(纳多王子(.)*(黑莲)(.)*(报复))"];
      
      public function WordsData()
      {
         super();
      }
      
      public static function getBadWordsList() : Array
      {
         return [];
      }
      
      public static function getRumorPatternList() : Array
      {
         return rumorPatternList;
      }
      
      public static function getInputFilterPatternList() : Array
      {
         return inputFilterPatternList;
      }
      
      private static function getDataObj() : Object
      {
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("mmo.badwords.BadWordData") as Class;
         return new _loc1_();
      }
   }
}

