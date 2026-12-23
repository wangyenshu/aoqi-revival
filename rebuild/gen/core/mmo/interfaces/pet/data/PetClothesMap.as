// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   public class PetClothesMap
   {
      
      private static const specialMap:Object = {};
      
      public function PetClothesMap()
      {
         super();
      }
      
      public static function getClothesId(param1:int) : int
      {
         if(specialMap[param1] == null)
         {
            return param1 + 20000;
         }
         return specialMap[param1];
      }
   }
}

