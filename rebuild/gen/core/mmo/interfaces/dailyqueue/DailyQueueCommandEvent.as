// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dailyqueue
{
   import flash.events.Event;
   
   public class DailyQueueCommandEvent extends Event
   {
      
      public static const INIT_INVOKED:String = "init_invoked";
      
      public static const INIT_FINISH:String = "init_finish";
      
      public static const COMMAND_INVOKED:String = "command_invoked";
      
      public static const INITED:String = "inited";
      
      public static const EXECUTED:String = "executed";
      
      public static const COMMAND_DELETE:String = "command_delete";
      
      public var params:Object = null;
      
      public function DailyQueueCommandEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this.params = param2;
      }
   }
}

