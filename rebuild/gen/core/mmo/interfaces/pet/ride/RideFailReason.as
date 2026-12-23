// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.ride
{
   public class RideFailReason
   {
      
      public static const Validate_Vip:int = 1;
      
      public static const Validate_Item:int = 2;
      
      public static const Validate_Family:int = 3;
      
      public static const Success:RideFailReason = new RideFailReason();
      
      public static const UserDefined:RideFailReason = new RideFailReason();
      
      private static const failReason:Object = {
         "0_1":"精灵不在背包中哦！",
         "0_2":"这只不是骑宠哦！",
         "0_3":"这个场景不能骑飞行坐骑哦！",
         "0_4":"这个位置不能骑陆地坐骑哦！",
         "0_5":"要在组队状态中才能使用哦！",
         "0_6":"只有队长可以使用组队坐骑哦！",
         "0_7":"你正在组队中哦！",
         "1_1":"你的vip等级还不到1级哦！",
         "1_2":"你的vip等级还不到2级哦！",
         "1_3":"你的vip等级还不到3级哦！",
         "1_4":"你的vip等级还不到4级哦！",
         "1_5":"你的vip等级还不到5级哦！",
         "2_1":"你没有#replace0#哦！",
         "2_2":"你的vip等级不能使用#replace0#！",
         "2_3":"你的#replace0#已经超过有效期了！",
         "2_4":"#replace0#",
         "3_1":"你要加入家族并成为#replace0#才可以哦！"
      };
      
      public var desc:String;
      
      public var errCode:String;
      
      public function RideFailReason()
      {
         super();
      }
      
      public static function getFailReason(param1:int, param2:int, param3:String = null) : RideFailReason
      {
         var _loc6_:int = 0;
         var _loc7_:Array = null;
         var _loc4_:RideFailReason = new RideFailReason();
         _loc4_.errCode = param1 + "_" + param2;
         var _loc5_:String = failReason[_loc4_.errCode];
         if(_loc5_ == null)
         {
            throw new Error("Error Code:" + _loc4_.errCode + " is not exist！");
         }
         if(param3 != null)
         {
            _loc6_ = 0;
            _loc7_ = param3.split(";");
            while(Boolean(1))
            {
               if(!(_loc5_.indexOf("#replace" + _loc6_ + "#") != -1 && _loc7_[_loc6_] != null))
               {
                  break;
               }
               _loc5_ = _loc5_.replace("#replace" + _loc6_ + "#",_loc7_[_loc6_]);
               _loc6_++;
            }
         }
         _loc4_.desc = _loc5_;
         return _loc4_;
      }
      
      public function get isUseVipDialog() : Boolean
      {
         return this.errCode.split("_")[0] == "1";
      }
   }
}

