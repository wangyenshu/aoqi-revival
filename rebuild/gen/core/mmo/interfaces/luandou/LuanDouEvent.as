// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.luandou
{
   import flash.events.Event;
   
   public class LuanDouEvent extends Event
   {
      
      public static const SHOW_LUAN_DOU_PANEL:String = "SHOW_LUAN_DOU_PANEL";
      
      public static const SHOW_PRIZE_PANEL:String = "SHOW_PRIZE_PANEL";
      
      public static const SHOW_HOW_TO_GET_PANEL:String = "SHOW_HOW_TO_GET_PANEL";
      
      public static const SHOW_LOTTERY_PANEL:String = "SHOW_LOTTERY_PANEL";
      
      public static const SHOW_SCORE_PANEL:String = "SHOW_SCORE_PANEL";
      
      private var _params:Object;
      
      public function LuanDouEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

