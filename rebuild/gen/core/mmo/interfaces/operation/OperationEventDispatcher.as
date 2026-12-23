// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.operation
{
   import flash.events.EventDispatcher;
   
   public class OperationEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:OperationEventDispatcher = null;
      
      public function OperationEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : OperationEventDispatcher
      {
         if(null == _instance)
         {
            _instance = new OperationEventDispatcher();
         }
         return _instance;
      }
   }
}

