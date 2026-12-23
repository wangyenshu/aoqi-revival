// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.scarepet
{
   import flash.events.Event;
   
   public class ScarePetEvent extends Event
   {
      
      public static const SCAREPETGENERATOR:String = "scarepetgenerator";
      
      public static const SCAREPETDISPOSE:String = "scarepetdispose";
      
      public var params:Object;
      
      public function ScarePetEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

