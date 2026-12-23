// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task
{
   import flash.events.EventDispatcher;
   
   public class TaskEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:TaskEventDispatcher;
      
      public function TaskEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : TaskEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new TaskEventDispatcher();
         }
         return _instance;
      }
   }
}

