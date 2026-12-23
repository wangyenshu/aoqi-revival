// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.energy
{
   import flash.events.Event;
   
   public class EnergyEvent extends Event
   {
      
      public static const ENERGYCHANGE:String = "energy_change";
      
      public var params:Object;
      
      public function EnergyEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

