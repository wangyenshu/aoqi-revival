// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.error
{
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.events.TimerEvent;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.system.Capabilities;
   import flash.utils.Timer;
   import flash.utils.getTimer;
   import mmo.common.DateUtil;
   import mmo.config.ConfigReader;
   import mmo.loader.FlashJSConnector;
   import mmo.loader.WebLoginChecker;
   import mmo.region.RegionInfo;

   public class HttpCollectClientLogService
   {
      public static var isNewMachine:Boolean;
      public static var webSite:String;
      public static var intervalTime:int;
      public static var flashStartTime:Number;
      public static var duoduoId:String = "";
      public static var sessionId:String = "";
      public static var roleId:int = 0;
      public static var Src:String = "";
      public static var IdintityId:String = "";
      public static var EventTime:String = "";
      public function HttpCollectClientLogService()
      {
         
      }
      public static function get platform() : String
      {
         return null;
      }
      public static function get platformId() : int
      {
         return 0;
      }
      public static function sendEventStatistics(param1:String, param2:Object = null) : void
      {
         
      }
      public static function collectErrorLog(param1:String, param2:Boolean = false) : void
      {
         
      }
      public static function collectLoginLog(param1:String, param2:String) : void
      {
         
      }
      public static function collectConnectOKLog(param1:String, param2:String) : void
      {
         
      }
      public static function collectPlayerVersion() : void
      {
         
      }
      public static function collectPVData(param1:Boolean, param2:Function) : void
      {
         
      }
      public static function collectNewUserEvent(param1:String, param2:Function = null) : void
      {
         
      }
      public static function collectAllUserEvent(param1:String, param2:* = null) : void
      {
         
      }
      public static function collectMicroClientEvent(param1:String) : void
      {
         
      }
      public static function collectNewUserRegisterEvent(param1:String) : void
      {
         
      }
      public static function collectPromoteNewbieEvent(param1:String, param2:String, param3:int = 0, param4:String = null, param5:int = -1) : void
      {
         
      }
      public static function collectBaiXingEvent(param1:String, param2:int, param3:int) : void
      {
         
      }
      public static function collectDownLoadFail(param1:String) : void
      {
         
      }
      public static function collectValidateMd5Fail(param1:String, param2:String) : void
      {
         
      }
      public static function collectZoneConnectFail(param1:String, param2:String, param3:int) : void
      {
         
      }
      public static function collectZoneLoginFail(param1:String, param2:String, param3:int) : void
      {
         
      }
      public static function collectZoneEnterFail(param1:String, param2:String, param3:int) : void
      {
         
      }
      public static function collectRoomEnterFail(param1:String, param2:String, param3:String, param4:int) : void
      {
         
      }
      public static function collectBigData(param1:int, param2:String = "") : void
      {
         
      }
      public static function isNullOrEmpty(param1:String) : Boolean
      {
         return false;
      }
   }
}
