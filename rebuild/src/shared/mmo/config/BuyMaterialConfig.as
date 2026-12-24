// REBUILT: the 商城's lists of the live configuration (mmo.config.BuyMaterialConfig of the later
// config.swf; the 2014 config.swf has no such class: the 2014 shop's own lists are lost). The live
// shop (rmbshoppingmall/rmbshoppingmall.swf) reads them by name; empty lists sell every 2014 item
// the material data prices in 奥币 (rmb > 0, canBuyInMall), with no "hot", "new" or "not sold" marks.
package mmo.config
{
   public class BuyMaterialConfig
   {
      public var notSell:Array = [];
      public var sellSuit:Array = [];
      public var hotArr:Array = [];
      public var freshArr:Array = [];
      public var notSellSuitArr:Array = [];
      public var heightPiorityItem:Array = [];
      public var zhongDianMaterial:Array = [];
      public var recommendArr:Array = [];
      public var suitLastWeek:Array = [];
      public var suitNew:Array = [];

      public function BuyMaterialConfig()
      {
         super();
      }
   }
}
