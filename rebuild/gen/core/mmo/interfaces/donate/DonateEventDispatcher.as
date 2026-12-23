// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.donate
{
   import flash.events.EventDispatcher;
   
   public class DonateEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:DonateEventDispatcher;
      
      public function DonateEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : DonateEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new DonateEventDispatcher();
         }
         return _instance;
      }
   }
}

