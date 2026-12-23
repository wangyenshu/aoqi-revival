// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.luandou
{
   import flash.events.EventDispatcher;
   
   public class LuanDouEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:LuanDouEventDispatcher;
      
      public function LuanDouEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : LuanDouEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new LuanDouEventDispatcher();
         }
         return _instance;
      }
   }
}

