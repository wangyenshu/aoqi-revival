// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.scheduler.data
{
   import flash.display.DisplayObjectContainer;
   import flash.display.LoaderInfo;
   import flash.events.TimerEvent;
   import flash.system.ApplicationDomain;
   import flash.utils.Timer;
   import mmo.config.ConfigReader;

   public class ResDomainInfo
   {
      public function ResDomainInfo(param1:ApplicationDomain)
      {
         
      }
      public function getDomain() : ApplicationDomain
      {
         return null;
      }
      public function isEmpty() : Boolean
      {
         return false;
      }
      public function getCallbackCount() : int
      {
         return 0;
      }
      public function addCallback(param1:ResCallbackInfo) : void
      {
         
      }
      public function removeCallback(param1:Function) : void
      {
         
      }
      public function runFirstCallback(param1:*) : void
      {
         
      }
      public function runCompleteCallback(param1:LoaderInfo, param2:String) : void
      {
         
      }
      public function runProgressCallback(param1:Array) : Boolean
      {
         return false;
      }
      public function runIOErrorCallback(param1:Array) : Boolean
      {
         return false;
      }
   }
}
