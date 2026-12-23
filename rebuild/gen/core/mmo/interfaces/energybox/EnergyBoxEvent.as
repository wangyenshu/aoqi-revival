// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.energybox
{
   import flash.events.Event;
   
   public class EnergyBoxEvent extends Event
   {
      
      public static const SHOW_GET_BOX_PANEL:String = "show_get_box_panel";
      
      public var params:Object;
      
      public function EnergyBoxEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

