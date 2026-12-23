// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.perfect
{
   import flash.events.Event;
   
   public class PerfectEvent extends Event
   {
      
      public static const FREE_PERFECT:String = "free_perfect";
      
      public var params:Object;
      
      public function PerfectEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

