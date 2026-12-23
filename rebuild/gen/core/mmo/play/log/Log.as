// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.log
{
   import mmo.config.ConfigReader;
   import mmo.loader.LoaderContainer;
   
   public class Log
   {
      
      private static var sLoggable:Loggable;
      
      internal static const TYPE_VERBOSE:String = "VERBOSE";
      
      internal static const TYPE_DEBUG:String = "DEBUG";
      
      internal static const TYPE_INFO:String = "INFO";
      
      internal static const TYPE_WARN:String = "WARN";
      
      internal static const TYPE_ERROR:String = "ERROR";
      
      private static const DEBUG:Boolean = ConfigReader.instance.debug;
      
      if(LoaderContainer.instance.stage.loaderInfo.url.indexOf("file://") != 0)
      {
         sLoggable = new Log2Socket();
      }
      else
      {
         sLoggable = new Log2Native();
      }
      
      public function Log()
      {
         super();
      }
      
      public static function v(param1:String, ... rest) : void
      {
         print(TYPE_VERBOSE,param1,rest);
      }
      
      public static function d(param1:String, ... rest) : void
      {
         print(TYPE_DEBUG,param1,rest);
      }
      
      public static function i(param1:String, ... rest) : void
      {
         print(TYPE_INFO,param1,rest);
      }
      
      public static function w(param1:String, ... rest) : void
      {
         print(TYPE_WARN,param1,rest);
      }
      
      public static function e(param1:String, ... rest) : void
      {
         print(TYPE_ERROR,param1,rest);
      }
      
      internal static function print(param1:String, param2:String, param3:Array) : void
      {
         if(DEBUG)
         {
            sLoggable.print(param1,param2,param3);
         }
      }
   }
}

