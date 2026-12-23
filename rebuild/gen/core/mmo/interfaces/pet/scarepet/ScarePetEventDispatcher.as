// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.scarepet
{
   import flash.events.EventDispatcher;
   
   public class ScarePetEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:ScarePetEventDispatcher;
      
      public function ScarePetEventDispatcher()
      {
         super(null);
      }
      
      public static function getInstance() : ScarePetEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new ScarePetEventDispatcher();
         }
         return _instance;
      }
   }
}

