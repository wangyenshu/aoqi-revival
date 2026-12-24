// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.newactivity.versionoverview
{
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import mmo.config.ConfigReader;
   import mmo.play.dialog.InteractUtil;
   
   public class WeChatHandler
   {
      
      public function WeChatHandler()
      {
         super();
      }
      
      public static function sendMsg(param1:Object, param2:Function = null, param3:Function = null) : void
      {
         var loader:URLLoader = null;
         var onComplete:Function = null;
         var onError:Function = null;
         var content:Object = param1;
         var succ:Function = param2;
         var fail:Function = param3;
         onComplete = function(param1:Event):void
         {
            removeEvent();
            InteractUtil.applyCallback(succ);
         };
         onError = function(param1:Event):void
         {
            removeEvent();
            loader.close();
            InteractUtil.applyCallback(fail);
         };
         var removeEvent:Function = function():void
         {
            loader.removeEventListener(IOErrorEvent.IO_ERROR,onError);
            loader.removeEventListener(SecurityErrorEvent.SECURITY_ERROR,onError);
            loader.removeEventListener(Event.COMPLETE,onComplete);
         };
         var request:URLRequest = new URLRequest(ConfigReader.instance.wechatSite);
         request.method = URLRequestMethod.POST;
         request.data = JSON.stringify(content);
         request.contentType = "application/json";
         loader = new URLLoader();
         loader.addEventListener(IOErrorEvent.IO_ERROR,onError);
         loader.addEventListener(SecurityErrorEvent.SECURITY_ERROR,onError);
         loader.addEventListener(Event.COMPLETE,onComplete);
         loader.load(request);
      }
   }
}

