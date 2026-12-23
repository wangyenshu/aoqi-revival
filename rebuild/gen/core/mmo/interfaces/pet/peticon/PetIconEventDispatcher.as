// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.peticon
{
   import flash.events.EventDispatcher;
   
   public class PetIconEventDispatcher extends EventDispatcher
   {
      
      private static var _instance:PetIconEventDispatcher;
      
      public function PetIconEventDispatcher()
      {
         super();
      }
      
      public static function get instance() : PetIconEventDispatcher
      {
         if(_instance == null)
         {
            _instance = new PetIconEventDispatcher();
         }
         return _instance;
      }
   }
}

