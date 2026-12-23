// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.catalog
{
   import flash.events.EventDispatcher;
   
   public class LoadBookEventDispatcher extends EventDispatcher
   {
      
      private static var _instence:LoadBookEventDispatcher;
      
      public function LoadBookEventDispatcher()
      {
         super();
      }
      
      public static function get instence() : LoadBookEventDispatcher
      {
         if(null == _instence)
         {
            _instence = new LoadBookEventDispatcher();
         }
         return _instence;
      }
   }
}

