// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.riddlingpet
{
   import flash.events.Event;
   
   public class RiddlingPetEvent extends Event
   {
      
      public static const SHOW_RIDDLING_PET_PANEL:String = "show_riddling_pet_panel";
      
      private var _params:Object;
      
      public function RiddlingPetEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._params = param2;
      }
   }
}

