// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the later farm interface (farm/farminterface, a later copy: the 2014 one is lost) opens two notices of later years on the first visit (农场更新公告 of the farm's change on a 5.22, 农场更新福利公告 of 2022-10-21); their once-only keys are taken as already seen.
package mmo.common.shareobject
{
   import com.adobe.utils.StringUtil;
   import mmo.common.DateUtil;
   import mmo.common.user.UserInfo;
   import mmo.config.ConfigReader;
   
   public class OnceKeyUtil
   {
      
      private static var MAX_ONCE:int;
      
      private static var MAX_DAILY:int;
      
      private static var _onceValues:Array;
      
      private static var _dailyValues:Array;
      
      private static const ONCE_KEY:String = "aoqionce";
      
      private static const DAILY_KEY:String = "aoqidaily";
      
      public function OnceKeyUtil()
      {
         super();
      }
      
      public static function isMark(param1:int) : Boolean
      {
         var _loc2_:String = null;
         if(_onceValues == null)
         {
            init();
         }
         if(param1 > MAX_ONCE)
         {
            throw new Error("超出bconfig.xml中配置项oncetype的值！");
         }
         if(param1 < _onceValues.length && _onceValues[param1] == "1")
         {
            return true;
         }
         doMark(_onceValues,param1);
         _loc2_ = _onceValues.toString();
         _loc2_ = StringUtil.replaceAll(_loc2_,",","");
         LocalStore.setValue(ONCE_KEY,_loc2_,UserInfo.userName);
         return false;
      }
      
      public static function isDailyMark(param1:int) : Boolean
      {
         var _loc2_:String = null;
         if(_dailyValues == null)
         {
            init();
         }
         if(param1 > MAX_DAILY)
         {
            throw new Error("超出bconfig.xml中配置项dailytype的值！");
         }
         if(param1 < _dailyValues.length && _dailyValues[param1] == "1")
         {
            return true;
         }
         doMark(_dailyValues,param1);
         _loc2_ = _dailyValues.toString();
         _loc2_ = StringUtil.replaceAll(_loc2_,",","");
         _loc2_ = _loc2_ + "#" + DateUtil.getServerTimeInMS();
         LocalStore.setValue(DAILY_KEY,_loc2_,UserInfo.userName);
         return false;
      }
      
      private static function init() : void
      {
         var _loc2_:Array = null;
         var _loc3_:Date = null;
         var _loc1_:String = LocalStore.getValue(ONCE_KEY,UserInfo.userName) as String;
         if(_loc1_ != null && _loc1_.length > 0)
         {
            _onceValues = _loc1_.split("");
         }
         else
         {
            _onceValues = [];
         }
         _loc1_ = LocalStore.getValue(DAILY_KEY,UserInfo.userName) as String;
         if(_loc1_ != null)
         {
            _loc2_ = _loc1_.split("#");
            _loc3_ = new Date();
            _loc3_.time = parseFloat(_loc2_[1]);
            if(DateUtil.isToday(_loc3_.fullYear,_loc3_.month,_loc3_.date))
            {
               _dailyValues = _loc2_[0].split("");
            }
            else
            {
               _dailyValues = [];
            }
         }
         else
         {
            _dailyValues = [];
         }
         MAX_ONCE = ConfigReader.instance.bxmlDoc.oncetype;
         MAX_DAILY = ConfigReader.instance.bxmlDoc.dailytype;
      }
      
      private static function doMark(param1:Array, param2:int) : void
      {
         var _loc3_:int = int(param1.length);
         while(_loc3_ < param2)
         {
            param1[_loc3_] = "0";
            _loc3_++;
         }
         param1[param2] = "1";
      }
      
      public static function getKey(param1:String, param2:Boolean = true) : Boolean
      {
         var _loc3_:Boolean = false;
         if(param1 == "farminterface_updatenotice_0" || param1 == "farminterface_offlinenotice")
         {
            return true;
         }
         var _loc4_:Object = LocalStore.getValue(param1,UserInfo.userName);
         if(_loc4_ == null || _loc4_ == false || _loc4_ == 0)
         {
            _loc3_ = false;
            if(param2)
            {
               setKeyDone(param1,true);
            }
         }
         else
         {
            _loc3_ = true;
         }
         return _loc3_;
      }
      
      public static function getStateWithKeyValue(param1:String) : Boolean
      {
         var _loc2_:Object = LocalStore.getValue(param1,UserInfo.userName);
         return Boolean(int(_loc2_));
      }
      
      public static function setKeyDone(param1:String, param2:*) : void
      {
         LocalStore.setValue(param1,param2,UserInfo.userName);
      }
   }
}

