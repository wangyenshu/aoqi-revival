// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dailyqueue
{
   import flash.events.EventDispatcher;
   
   public class DailyQueueCommandEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:DailyQueueCommandEventDispatcher = null;
      
      public function DailyQueueCommandEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : DailyQueueCommandEventDispatcher
      {
         if(null == _instance)
         {
            _instance = new DailyQueueCommandEventDispatcher();
         }
         return _instance;
      }
   }
}

