// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.item
{
   public class HouseItemTypes
   {
      
      public static const HOUSE_STRUCTURE:int = 1;
      
      public static const FLOOR_ORNAMENT:int = 2;
      
      public static const NON_LIMITED:int = 3;
      
      public static const WALLPAPER:int = 4;
      
      public static const FLOOR:int = 5;
      
      public static const WALL_ORNAMENT:int = 6;
      
      public static const FIX:int = 7;
      
      public function HouseItemTypes()
      {
         super();
      }
      
      public static function isExcludeType(param1:int) : Boolean
      {
         if(param1 == FLOOR || param1 == WALLPAPER)
         {
            return true;
         }
         return false;
      }
      
      public static function isFixType(param1:int) : Boolean
      {
         if(param1 == FIX || param1 == WALLPAPER || param1 == FLOOR)
         {
            return true;
         }
         return false;
      }
      
      public static function hasMountPoint(param1:int) : Boolean
      {
         if(param1 == FIX)
         {
            return false;
         }
         return true;
      }
   }
}

