// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.utils.share
{
   import com.adobe.images.JPGEncoder;
   import com.adobe.utils.StringUtil;
   import flash.display.BitmapData;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestHeader;
   import flash.net.URLRequestMethod;
   import flash.net.navigateToURL;
   import flash.utils.ByteArray;
   import mmo.common.DateUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.serialization.json.Json;
   import mmo.common.user.UserInfo;
   import mmo.config.ConfigReader;
   import mmo.loader.FlashJSConnector;
   import mmo.loader.LoaderContainer;
   import mmo.region.RegionInfo;

   public class ShareUtil
   {
      public static var HOME_PAGE:String;
      public static var OFFICIAL_PAGE:String;
      public function ShareUtil()
      {
         
      }
      public static function share(param1:int, param2:String, param3:String = null, param4:String = null, param5:Boolean = true, param6:Boolean = true, param7:int = 0, param8:int = 0) : void
      {
         
      }
      public static function shareDetailed(param1:int, param2:String, param3:String = "", param4:String = "", param5:String = null, param6:String = null, param7:Boolean = true, param8:Boolean = true, param9:int = 0, param10:int = 0) : *
      {
         return null;
      }
      public static function uploadPictureAndShare(param1:BitmapData, param2:int, param3:String, param4:String = "", param5:String = "", param6:Function = null, param7:Function = null, param8:int = 60, param9:String = null, param10:Boolean = true, param11:Boolean = true) : void
      {
         
      }
   }
}
