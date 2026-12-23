// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fly
{
   import flash.events.Event;
   
   public class FlyServiceEvent extends Event
   {
      
      public static const LAND_SUC:String = "LAND_SUC";
      
      public static const BEFORE_CHECK_FLY:String = "BEFORE_CHECK_FLY";
      
      public static const FLY_SUCC:String = "FLY_SUCC";
      
      public var params:Object;
      
      public function FlyServiceEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

