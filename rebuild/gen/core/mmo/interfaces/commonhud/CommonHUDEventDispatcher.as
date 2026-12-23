// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.commonhud
{
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   
   public class CommonHUDEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:CommonHUDEventDispatcher;
      
      public function CommonHUDEventDispatcher(param1:IEventDispatcher = null)
      {
         super(param1);
      }
      
      public static function get instance() : CommonHUDEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new CommonHUDEventDispatcher();
         }
         return _instance;
      }
   }
}

