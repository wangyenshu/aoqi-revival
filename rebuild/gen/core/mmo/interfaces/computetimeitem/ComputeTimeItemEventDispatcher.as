// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.computetimeitem
{
   import flash.events.EventDispatcher;
   
   public class ComputeTimeItemEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:ComputeTimeItemEventDispatcher;
      
      public function ComputeTimeItemEventDispatcher()
      {
         super(null);
      }
      
      public static function getInstance() : ComputeTimeItemEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new ComputeTimeItemEventDispatcher();
         }
         return _instance;
      }
   }
}

