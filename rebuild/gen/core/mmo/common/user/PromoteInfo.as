// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.user
{
   import mmo.common.JsProxy;
   
   public class PromoteInfo
   {
      
      private static var _source:String;
      
      private static var _medium:String;
      
      private static var _isFromPlatform:Boolean;
      
      public static const PAOQI_SOURCE:String = "paoqi_source";
      
      public static const PAOQI_MEDIUM:String = "paoqi_medium";
      
      private static const GET_COOKIE:String = "getCookie";
      
      private static const DEL_COOKIE:String = "delCookie";
      
      public function PromoteInfo()
      {
         super();
      }
      
      public static function init() : void
      {
         _source = JsProxy.getValue(GET_COOKIE,"",PAOQI_SOURCE);
         _medium = JsProxy.getValue(GET_COOKIE,"",PAOQI_MEDIUM);
         _isFromPlatform = _source != null && _source.length > 0;
         JsProxy.getValue(DEL_COOKIE,null,PAOQI_SOURCE);
         JsProxy.getValue(DEL_COOKIE,null,PAOQI_MEDIUM);
      }
      
      public static function get isPromoteNewbie() : Boolean
      {
         return _source != null && _source.length > 0;
      }
      
      public static function get isFromPlatform() : Boolean
      {
         return _isFromPlatform;
      }
      
      public static function get isUsed() : Boolean
      {
         return true;
      }
      
      public static function set source(param1:String) : void
      {
         if(param1 == null)
         {
            param1 = "";
         }
         _source = param1;
      }
      
      public static function get source() : String
      {
         return _source;
      }
      
      public static function set medium(param1:String) : void
      {
         if(param1 == null)
         {
            param1 = "";
         }
         _medium = param1;
      }
      
      public static function get medium() : String
      {
         return _medium;
      }
   }
}

