// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.events.Event;
   import flash.events.IEventDispatcher;
   
   public class EventUtil
   {
      
      public function EventUtil()
      {
         super();
      }
      
      public static function addEventListenerOnce(param1:IEventDispatcher, param2:String, param3:Function, param4:Boolean = false, param5:Array = null) : Function
      {
         var eventHandler:Function = null;
         var target:IEventDispatcher = param1;
         var type:String = param2;
         var handler:Function = param3;
         var useParam:Boolean = param4;
         var param:Array = param5;
         eventHandler = function(param1:Event):void
         {
            target.removeEventListener(type,eventHandler);
            if(useParam)
            {
               handler.apply(null,param);
            }
            else
            {
               handler(param1);
            }
            handler = null;
         };
         target.addEventListener(type,eventHandler);
         return eventHandler;
      }
   }
}

