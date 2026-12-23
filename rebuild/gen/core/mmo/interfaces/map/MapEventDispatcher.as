// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.map
{
   import flash.events.EventDispatcher;
   
   public class MapEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:MapEventDispatcher;
      
      public function MapEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : MapEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new MapEventDispatcher();
         }
         return _instance;
      }
   }
}

