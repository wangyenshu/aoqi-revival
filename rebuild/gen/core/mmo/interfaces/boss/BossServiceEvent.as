// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.boss
{
   import flash.events.Event;
   
   public class BossServiceEvent extends Event
   {
      
      public var params:Object;
      
      public function BossServiceEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

