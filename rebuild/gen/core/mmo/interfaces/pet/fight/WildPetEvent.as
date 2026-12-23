// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.fight
{
   import flash.events.Event;
   
   public class WildPetEvent extends Event
   {
      
      public static const CREATE_RAREPET:String = "create_rarepet";
      
      public static const WILDPET_ADDED:String = "wildpet_added";
      
      public var params:Object;
      
      public function WildPetEvent(param1:String, param2:Object)
      {
         super(param1);
         this.params = param2;
      }
   }
}

