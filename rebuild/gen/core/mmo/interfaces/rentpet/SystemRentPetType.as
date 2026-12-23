// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.rentpet
{
   public class SystemRentPetType
   {
      
      private static const LIST:Array = [];
      
      public static const ALL:SystemRentPetType = _enum(0);
      
      public static const PVP:SystemRentPetType = _enum(1);
      
      private var _v:int;
      
      public function SystemRentPetType()
      {
         super();
      }
      
      private static function _enum(param1:int) : SystemRentPetType
      {
         var _loc2_:SystemRentPetType = new SystemRentPetType();
         _loc2_._v = param1;
         LIST.push(_loc2_);
         return _loc2_;
      }
      
      public static function valueOf(param1:int) : SystemRentPetType
      {
         var _loc2_:int = 0;
         while(_loc2_ < LIST.length)
         {
            if(LIST[_loc2_]._v == param1)
            {
               return LIST[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
   }
}

