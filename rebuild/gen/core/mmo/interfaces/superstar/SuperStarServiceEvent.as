// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.superstar
{
   import flash.events.Event;
   
   public class SuperStarServiceEvent extends Event
   {
      
      public static const TRY_ADD_2_RECEIVE_EFFECT_QUEUE:String = "TRY_ADD_2_RECEIVE_EFFECT_QUEUE";
      
      public static const UPATE_NO_READ_RECEIVE_COUNT:String = "UPATE_NO_READ_RECEIVE_COUNT";
      
      public static const OPEN_FLOWER_INFO_PANEL:String = "OPEN_FLOWER_INFO_PANEL";
      
      public static const OPEN_WHORK_SHOP_PANEL:String = "OPEN_WHORK_SHOP_PANEL";
      
      public static const OPEN_RANK_PANEL:String = "OPEN_RANK_PANEL";
      
      public static const PLAY_RECEIVE_EFFECT_END:String = "PLAY_RECEIVE_EFFECT_END";
      
      public static const TRY_SHOW_SEND_SUC_PANEL:String = "TRY_SHOW_SEND_SUC_PANEL";
      
      public var params:Object;
      
      public function SuperStarServiceEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

