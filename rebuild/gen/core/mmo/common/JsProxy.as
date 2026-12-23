// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.user.UserInfo;
   import mmo.loader.FlashJSConnector;
   import mmo.loader.scheduler.VersManager;
   
   public class JsProxy extends EventDispatcher
   {
      
      private static var _instance:JsProxy;
      
      public function JsProxy()
      {
         super();
         try
         {
            FlashJSConnector.callASFromJS(this.callFromJs);
         }
         catch(errObject:Error)
         {
         }
      }
      
      public static function getInstance() : JsProxy
      {
         if(_instance == null)
         {
            _instance = new JsProxy();
         }
         return _instance;
      }
      
      public static function getValue(param1:String, param2:*, ... rest) : *
      {
         var result:* = undefined;
         var fun:String = param1;
         var defaultValue:* = param2;
         var arguments:Array = rest;
         try
         {
            if(!FlashJSConnector.isAvailable())
            {
               return defaultValue;
            }
            result = FlashJSConnector.callFunction(fun,arguments);
            return result == undefined ? defaultValue : result;
         }
         catch(errObject:Error)
         {
            return defaultValue;
         }
      }
      
      public static function compileMe() : void
      {
      }
      
      public static function addFavorite(param1:String = "") : *
      {
         return getValue("addFav",null,param1);
      }
      
      public static function setHomePage() : void
      {
         getValue("setHomePage",null);
      }
      
      public static function payBalance() : void
      {
         try
         {
            FlashJSConnector.payBalance(UserInfo.userName,UserInfo.sessionId);
         }
         catch(errObject:Error)
         {
         }
      }
      
      public static function showPaymentPage() : void
      {
         try
         {
            FlashJSConnector.payMember(UserInfo.userName,UserInfo.sessionId);
         }
         catch(errObject:Error)
         {
         }
      }
      
      public static function showSellCardBox() : void
      {
         try
         {
            FlashJSConnector.showSellCardBox(UserInfo.userName,UserInfo.sessionId);
         }
         catch(errObject:Error)
         {
         }
      }
      
      public static function showPayBuddyPage() : void
      {
         try
         {
            FlashJSConnector.payMemberForFriend(UserInfo.userName,UserInfo.sessionId);
         }
         catch(errObject:Error)
         {
         }
      }
      
      public static function getReferer() : *
      {
         return getValue("getRef","",null);
      }
      
      public static function get canSupportH5Canvas() : Boolean
      {
         return getValue("canSupportH5Canvas","",null);
      }
      
      public static function loadWebGame(param1:String) : void
      {
         var gameUrl:* = undefined;
         var url:String = param1;
         var showNotSupportH5GameUrl:Function = function():void
         {
            var _loc1_:* = VersManager.getVerURLRequest("notSupportH5","html").url;
            JsProxy.getValue("showUrlByInnerHtml",null,_loc1_,true);
         };
         if(FlashJSConnector.isAvailable())
         {
            if(canSupportH5Canvas)
            {
               gameUrl = VersManager.getVerURLRequest(url,"html").url;
               JsProxy.getValue("showUrlByInnerHtml",null,gameUrl);
            }
            else
            {
               showNotSupportH5GameUrl();
            }
         }
         else
         {
            showNotSupportH5GameUrl();
         }
      }
      
      public static function getBrowserVersion() : *
      {
         return JsProxy.getValue("getBrowserVersion",null);
      }
      
      public static function getBrowserEngine() : *
      {
         return JsProxy.getValue("getBrowserEngine",null);
      }
      
      public static function getBrowserName() : *
      {
         return JsProxy.getValue("getBrowserName",null);
      }
      
      public static function getDevice() : *
      {
         return JsProxy.getValue("getDevice",null);
      }
      
      public static function getDeviceInfo() : *
      {
         return JsProxy.getValue("getDeviceInfo",null);
      }
      
      private function callFromJs(... rest) : void
      {
         var _loc2_:String = rest[0];
         if(_loc2_.indexOf("QQLogin#") >= 0)
         {
            _loc2_ = _loc2_.replace("QQLogin#","");
            this.dispatchEvent(new CommonEvent("QQLoginRspnd",_loc2_));
            return;
         }
         var _loc3_:* = {};
         if(rest.length > 1)
         {
            _loc3_ = rest[1];
            this.dispatchEvent(new CommonEvent(_loc2_,_loc3_));
         }
         else
         {
            this.dispatchEvent(new Event(_loc2_));
         }
      }
   }
}

