// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.crystaltower
{
   public class BattleInfoTypeParser
   {
      
      public function BattleInfoTypeParser()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : BattleInfo
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:int = 0;
         var _loc2_:int = int(param1.t);
         if(Boolean(BattleInfoType.PVB_TYPE.indexOf(_loc2_)))
         {
            _loc3_ = param1.a;
            _loc5_ = int(param1.d);
            return new BattleInfoPVB(_loc2_,_loc3_,_loc5_);
         }
         if(Boolean(BattleInfoType.PVP_TYPE.indexOf(_loc2_)))
         {
            _loc3_ = param1.a;
            _loc4_ = param1.d;
            return new BattleInfoPVP(_loc2_,_loc3_,_loc4_);
         }
         return null;
      }
   }
}

