// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.petexppool
{
   import flash.events.Event;
   
   public class PetExpPoolEvent extends Event
   {
      
      public static const EXP_UPDATE:String = "EXP_UPDATE";
      
      public var params:Object;
      
      public function PetExpPoolEvent(param1:String, param2:Object = null)
      {
         super(param1,false,false);
         this.params = param2;
      }
   }
}

