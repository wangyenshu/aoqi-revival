// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.item
{
   public class StorageTableTypes
   {
      
      public static const ALL:int = 0;
      
      public static const HOUSE:int = 1;
      
      public static const NORMAL:int = 2;
      
      public static const FURNISHINGS:int = 3;
      
      public static const WALLPAPER:int = 4;
      
      public static const FLOOR:int = 5;
      
      public static const WALL_ORNAMENT:int = 6;
      
      public static const FUNCTIONAL:int = 7;
      
      public static const KIT:int = 100;
      
      public function StorageTableTypes()
      {
         super();
      }
      
      public static function getTypes() : Array
      {
         return [HOUSE,ALL,WALL_ORNAMENT,NORMAL,FURNISHINGS,KIT,FUNCTIONAL];
      }
   }
}

