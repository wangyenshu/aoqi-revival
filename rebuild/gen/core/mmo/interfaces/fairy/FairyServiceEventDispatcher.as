// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fairy
{
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   
   public class FairyServiceEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:FairyServiceEventDispatcher;
      
      public function FairyServiceEventDispatcher(param1:IEventDispatcher = null)
      {
         super(param1);
      }
      
      public static function get instance() : FairyServiceEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new FairyServiceEventDispatcher();
         }
         return _instance;
      }
   }
}

