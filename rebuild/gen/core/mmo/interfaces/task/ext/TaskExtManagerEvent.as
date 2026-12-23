// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task.ext
{
   import flash.events.Event;
   
   public class TaskExtManagerEvent extends Event
   {
      
      public static const onAllTaskInited:String = "onAllTaskInited";
      
      public function TaskExtManagerEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
   }
}

