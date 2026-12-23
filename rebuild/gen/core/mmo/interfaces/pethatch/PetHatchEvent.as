// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pethatch
{
   import flash.events.Event;
   
   public class PetHatchEvent extends Event
   {
      
      public static const OPEN_HATCHPANEL:String = "open_hatchpanel";
      
      public static const CLOST_HATCHPANEL:String = "clost_hatchpanel";
      
      public static const CLICK_PET:String = "click_pet";
      
      public static const CLICK_START:String = "click_start";
      
      public var params:Object;
      
      public function PetHatchEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
   }
}

