// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.golddiamondclub
{
   public class GoldDiamondClubTypes
   {
      
      public static const NONE:int = 0;
      
      public static const WHITE:int = 1;
      
      public static const GOLD:int = 2;
      
      public static const DESC:Object = {
         "0":"非贵族",
         "1":"白钻贵族",
         "2":"金钻贵族"
      };
      
      public function GoldDiamondClubTypes()
      {
         super();
      }
      
      public static function getDescByType(param1:int) : String
      {
         return DESC[param1];
      }
   }
}

