// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fairy.level
{
   import flash.system.ApplicationDomain;
   
   public class FairyLevelExpTypes
   {
      
      private static var cls:Class = ApplicationDomain.currentDomain.getDefinition("mmo.fairyconfig.FairyExpTypeData") as Class;
      
      private static var _datas:Array = cls["data"];
      
      public function FairyLevelExpTypes()
      {
         super();
      }
      
      public static function getLevelByExpType(param1:int, param2:int) : int
      {
         var _loc4_:FairyLevelExpType = null;
         var _loc5_:int = 0;
         if(param2 < 0)
         {
            throw new Error("经验值为负数！");
         }
         var _loc3_:int = _datas.length - 1;
         while(_loc3_ >= 0)
         {
            _loc4_ = _datas[_loc3_];
            _loc5_ = int(_loc4_.typeList[param1]);
            if(param2 >= _loc5_)
            {
               return _loc4_.level;
            }
            _loc3_--;
         }
         throw new Error("经验值错了啊！");
      }
      
      public static function getNeedExpByType(param1:int, param2:int) : int
      {
         if(param2 <= 0 || param2 > 100)
         {
            throw new Error("等级错误！");
         }
         var _loc3_:FairyLevelExpType = _datas[param2 - 1];
         return _loc3_.typeList[param1];
      }
   }
}

