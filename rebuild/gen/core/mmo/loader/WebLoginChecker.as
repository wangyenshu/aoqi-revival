// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader
{
   import com.adobe.utils.StringUtil;
   import flash.net.SharedObject;
   import flash.system.Capabilities;
   import flash.utils.getDefinitionByName;
   import mmo.config.ConfigReader;
   import mmo.loader.error.HttpCollectClientLogService;

   public class WebLoginChecker
   {
      public static const CLIENT_NORMAL:int = 0;
      public static const CLIENT_H5:int = 1;
      public static const CLIENT_MINI_DESKTOP:int = 2;
      public function WebLoginChecker()
      {
         
      }
      public static function getClientLoginType() : int
      {
         return 0;
      }
      public static function get checkHasLoginCookie() : Boolean
      {
         return false;
      }
      public static function gotoWebLogin(param1:String = "startgame", param2:String = "", param3:Boolean = false, param4:int = 0) : void
      {
         
      }
      public static function synchronizeBtLocalStore(param1:Function = null) : void
      {
         
      }
      public static function deleteUserCookie(param1:int) : void
      {
         
      }
      public static function callJS(param1:String, param2:*, ... rest) : *
      {
         return null;
      }
      public static function getCookie(param1:String) : String
      {
         return null;
      }
      public static function getShowPhase() : int
      {
         return 0;
      }
      public function checkAndGotoWebLog() : Boolean
      {
         return false;
      }
   }
}
