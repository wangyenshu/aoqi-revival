// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.commonhud
{
   import flash.events.Event;
   
   public class CommonHUDEvent extends Event
   {
      
      public static const ADDED_HUD_ICON:String = "ADDED_HUD_ICON";
      
      public static const HUD_MENU_SHOW:String = "HUD_MENU_SHOW";
      
      public static const HUD_MENU_HIDE:String = "HUD_MENU_HIDE";
      
      public static const HUD_ICON_CLICK:String = "HUD_ICON_CLICK";
      
      public static const HUD_APPEAR_END:String = "HUD_APPEAR_END";
      
      public static const HUD_APPEAR_FLOW_BEGIN:String = "HUD_APPEAR_FLOW_BEGIN";
      
      public static const HUD_APPEAR_FLOW_END:String = "HUD_APPEAR_FLOW_END";
      
      public var params:Object;
      
      public function CommonHUDEvent(param1:String, param2:Object)
      {
         this.params = param2;
         super(param1);
      }
   }
}

