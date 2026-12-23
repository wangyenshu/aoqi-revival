// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.zoo.event
{
   import flash.events.EventDispatcher;
   
   public class ZooEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:ZooEventDispatcher;
      
      public function ZooEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : ZooEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new ZooEventDispatcher();
         }
         return _instance;
      }
   }
}

