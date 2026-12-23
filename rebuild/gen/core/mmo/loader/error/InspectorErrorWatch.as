// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.error
{
   import flash.display.LoaderInfo;
   import flash.events.ErrorEvent;
   import flash.events.IOErrorEvent;
   import flash.events.UncaughtErrorEvent;
   import flash.net.SharedObject;
   import flash.utils.Dictionary;
   import mmo.config.ConfigReader;

   public class InspectorErrorWatch
   {
      private static var __revival_one:InspectorErrorWatch;
      public function InspectorErrorWatch()
      {
         
      }
      public static function get instance() : InspectorErrorWatch
      {
         if(__revival_one == null)
         {
            __revival_one = new InspectorErrorWatch();
         }
         return __revival_one;
      }
      public function watch(param1:LoaderInfo) : void
      {
         
      }
      public function addErrorLog(param1:InspectorErrorLog) : void
      {
         
      }
      public function addIOErrorLog(param1:String) : void
      {
         
      }
   }
}
