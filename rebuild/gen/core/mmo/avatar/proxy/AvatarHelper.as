// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.proxy
{
   import com.adobe.utils.ArrayUtil;
   import mmo.interfaces.avatar.UserAvatarCommonConfig;
   
   public class AvatarHelper
   {
      
      public function AvatarHelper()
      {
         super();
      }
      
      public static function combineList2Str(param1:Array) : String
      {
         var result:Array = null;
         var hide:String = null;
         var needHideList:Array = param1;
         result = ArrayUtil.fill([],1,0,4);
         var i:int = 0;
         while(i < needHideList.length)
         {
            hide = needHideList[i];
            hide.split("#").forEach(function(param1:String, param2:int, ... rest):void
            {
               result[param2] = result[param2] <= 0 || parseInt(param1) <= 0 ? 0 : 1;
            });
            i++;
         }
         return result.join("#");
      }
      
      public static function checkIsNeedHideClothesParts(param1:String, param2:int) : Boolean
      {
         var _loc5_:int = 0;
         var _loc3_:Array = param1.split("#");
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            if(parseInt(_loc3_[_loc4_]) <= 0)
            {
               _loc5_ = int(UserAvatarCommonConfig.hidePartsMap.getValue(_loc4_));
               if(param2 == _loc5_)
               {
                  return true;
               }
            }
            _loc4_++;
         }
         return false;
      }
   }
}

