// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.vipgift
{
   import flash.events.Event;
   
   public class VipGiftEvent extends Event
   {
      
      public static const onGainVipGift:String = "onGainVipGift";
      
      public static const onGotVip3MonthGift:String = "onGotVip3MonthGift";
      
      public var params:Object = {};
      
      public function VipGiftEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.params = param2;
      }
   }
}

