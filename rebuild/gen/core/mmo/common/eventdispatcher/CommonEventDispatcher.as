// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.eventdispatcher
{
   import flash.events.EventDispatcher;
   
   public class CommonEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:CommonEventDispatcher;
      
      public static const onShowModifyInfo:* = "onShowModifyInfo";
      
      public function CommonEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : CommonEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new CommonEventDispatcher();
         }
         return _instance;
      }
   }
}

