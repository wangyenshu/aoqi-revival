// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.multipetmelee
{
   import flash.events.Event;
   
   public class MultiPetMeleeEvent extends Event
   {
      
      public static const MULTIPETMELEE_FIGHT:String = "multipetmelee_fight";
      
      public var params:Object;
      
      public function MultiPetMeleeEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

