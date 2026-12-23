// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.httpclient
{
   import flash.events.Event;
   import flash.events.HTTPStatusEvent;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import mmo.config.ConfigReader;
   import mmo.loader.FlashJSConnector;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.loader.error.HttpCollectClientLogService;
   import mmo.loader.error.InspectorErrorLog;

   public class HttpRequest
   {
      private static var __revival_one:HttpRequest;
      public var successHandle:Function;
      public var ioErrorHandle:Function;
      public var logError:Boolean;
      public function HttpRequest()
      {
         
      }
      public static function resetBlackList() : void
      {
         
      }
      public static function borrow() : HttpRequest
      {
         if(__revival_one == null)
         {
            __revival_one = new HttpRequest();
         }
         return __revival_one;
      }
      public function recycle() : void
      {
         
      }
      public function send(param1:URLRequest) : void
      {
         
      }
      protected function onComplete(param1:Event) : void
      {
         
      }
      protected function onHTTPStatus(param1:HTTPStatusEvent) : void
      {
         
      }
      protected function onSecurityError(param1:SecurityErrorEvent) : void
      {
         
      }
      protected function onIOError(param1:IOErrorEvent) : void
      {
         
      }
   }
}
