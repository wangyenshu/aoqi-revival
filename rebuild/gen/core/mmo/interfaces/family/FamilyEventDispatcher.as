// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.family
{
   import flash.events.EventDispatcher;
   
   public class FamilyEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:FamilyEventDispatcher;
      
      public function FamilyEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : FamilyEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new FamilyEventDispatcher();
         }
         return _instance;
      }
   }
}

