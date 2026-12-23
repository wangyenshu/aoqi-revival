// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.gather
{
   import flash.events.Event;
   
   public class GatherServiceEvent extends Event
   {
      
      public static const onCollected:String = "onCollected";
      
      public static const onCollectEnd:String = "onCollectEnd";
      
      public var params:Object = {};
      
      public function GatherServiceEvent(param1:String, param2:Object, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.params = param2;
      }
   }
}

