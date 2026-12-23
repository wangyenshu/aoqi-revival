// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.farm.farminterface
{
   import flash.events.Event;
   
   public class FarmInterfaceEvent extends Event
   {
      
      public static const UPDATABUDDYINFO:String = "updata_buddyinfo";
      
      public var params:Object;
      
      public function FarmInterfaceEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

