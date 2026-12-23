// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.shareobject
{
   import flash.net.SharedObject;
   import flash.utils.Dictionary;
   import mmo.common.DateUtil;
   import mmo.common.user.UserInfo;
   
   public class LocalStore
   {
      
      private static var DEFAULT_NAME:* = "aobiso";
      
      private static var sLocalDataSimple:LocalData = null;
      
      private static const LOCAL_DATA_MAP:Dictionary = new Dictionary(true);
      
      public function LocalStore()
      {
         super();
      }
      
      public static function getValue(param1:Object, param2:String = null) : Object
      {
         var _loc3_:SharedObject = getLocalByName(param2);
         return _loc3_.data[param1];
      }
      
      public static function setValue(param1:Object, param2:Object, param3:String = null) : void
      {
         var _loc4_:SharedObject = getLocalByName(param3);
         _loc4_.data[param1] = param2;
         try
         {
            _loc4_.flush();
         }
         catch(error:Error)
         {
         }
      }
      
      public static function getValueS(param1:String) : Object
      {
         if(sLocalDataSimple == null)
         {
            sLocalDataSimple = getLocalData(null);
         }
         return sLocalDataSimple.getValue(param1);
      }
      
      public static function setValueS(param1:String, param2:Object) : void
      {
         if(sLocalDataSimple == null)
         {
            sLocalDataSimple = getLocalData(null);
         }
         sLocalDataSimple.setValue(param1,param2);
         sLocalDataSimple.flush();
      }
      
      public static function getValueB(param1:String, param2:String) : Object
      {
         return getLocalData(param1).getValue(param2);
      }
      
      public static function setValueB(param1:String, param2:String, param3:Object) : void
      {
         getLocalData(param1).setValue(param2,param3);
         getLocalData(param1).flush();
      }
      
      public static function getWeeklyVersion() : String
      {
         var _loc5_:Date = null;
         var _loc1_:Number = 1 * 24 * 60 * 60 * 1000;
         var _loc2_:String = "";
         var _loc3_:Date = DateUtil.getServerTime();
         var _loc4_:int = 0;
         while(_loc4_ < 7)
         {
            _loc5_ = new Date(_loc3_.time - _loc4_ * _loc1_);
            if(_loc5_.day == 5)
            {
               _loc2_ = DateUtil.formatDateYMD(_loc5_);
               break;
            }
            _loc4_++;
         }
         return _loc2_;
      }
      
      private static function getLocalByName(param1:String) : SharedObject
      {
         return SharedObject.getLocal(param1 == null ? DEFAULT_NAME : param1,"/");
      }
      
      public static function getLocalData(param1:String) : LocalData
      {
         if(UserInfo.userName == null)
         {
            throw new Error("Can not call before login.");
         }
         if(param1 != null && LOCAL_DATA_MAP.hasOwnProperty(param1))
         {
            return LOCAL_DATA_MAP[param1];
         }
         return new LocalDataBySharedObject(SharedObject.getLocal("aq" + UserInfo.userName + (param1 == null ? "" : "_" + param1),"/"));
      }
      
      public static function compileMe() : void
      {
      }
   }
}

