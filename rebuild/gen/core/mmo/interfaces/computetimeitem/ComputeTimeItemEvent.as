// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.computetimeitem
{
   import flash.events.Event;
   
   public class ComputeTimeItemEvent extends Event
   {
      
      public static const STOPCOMPUTETIME:String = "stopcomputetime";
      
      public static const STARTCOMPUTETIME:String = "startcomputetime";
      
      public var params:Object;
      
      public function ComputeTimeItemEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

