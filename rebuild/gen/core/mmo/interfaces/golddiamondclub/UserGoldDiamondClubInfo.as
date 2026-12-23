// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.golddiamondclub
{
   public class UserGoldDiamondClubInfo
   {
      
      public var goldDays:int;
      
      public var whiteDays:int;
      
      public function UserGoldDiamondClubInfo()
      {
         super();
      }
      
      public static function parseServerResponce(param1:Object) : UserGoldDiamondClubInfo
      {
         var _loc2_:UserGoldDiamondClubInfo = new UserGoldDiamondClubInfo();
         _loc2_.goldDays = int(param1.gd);
         _loc2_.whiteDays = int(param1.wd);
         return _loc2_;
      }
      
      public function getGoldDiamondClubType() : int
      {
         if(this.goldDays > 0)
         {
            return GoldDiamondClubTypes.GOLD;
         }
         if(this.whiteDays > 0)
         {
            return GoldDiamondClubTypes.WHITE;
         }
         return GoldDiamondClubTypes.NONE;
      }
      
      public function getGoldDiamondClubTypeDesc() : String
      {
         return GoldDiamondClubTypes.getDescByType(this.getGoldDiamondClubType());
      }
   }
}

