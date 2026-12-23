// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.dragontownfight
{
   public class DragonTownFightRank
   {
      
      public static var rankType:Array = ["王者之座","元帅殿","将军殿","校尉殿","精兵殿","护卫殿","新兵殿","小兵殿"];
      
      public function DragonTownFightRank()
      {
         super();
      }
      
      public static function getMyRankInfo(param1:int, param2:int) : DragonTownFightRankInfo
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(param1 == 0)
         {
            _loc3_ = param1;
            _loc4_ = 7;
         }
         else if(param1 == 1)
         {
            _loc3_ = param1;
            _loc4_ = 0;
         }
         else if(param1 <= 10)
         {
            _loc3_ = param1;
            _loc4_ = 1;
         }
         else if(param1 <= 100)
         {
            _loc3_ = param1;
            _loc4_ = 2;
         }
         else if(param1 <= 1000)
         {
            _loc3_ = param1;
            _loc4_ = 3;
         }
         else if(param1 > 1000 && param1 <= param2 * 0.15)
         {
            _loc3_ = param1;
            _loc4_ = 4;
         }
         else if(param1 > param2 * 0.15 && param1 <= param2 * 0.35)
         {
            _loc3_ = param1;
            _loc4_ = 5;
         }
         else if(param1 > param2 * 0.35 && param1 <= param2 * 0.6)
         {
            _loc3_ = param1;
            _loc4_ = 6;
         }
         else if(param1 > param2 * 0.6 && param1 <= param2 * 1)
         {
            _loc3_ = param1;
            _loc4_ = 7;
         }
         else
         {
            _loc3_ = param1;
            _loc4_ = 7;
         }
         return new DragonTownFightRankInfo(_loc3_,_loc4_);
      }
   }
}

