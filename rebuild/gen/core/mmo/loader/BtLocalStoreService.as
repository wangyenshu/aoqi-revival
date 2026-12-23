// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader
{
   import flash.display.Loader;
   import flash.display.LoaderInfo;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.URLRequest;

   public class BtLocalStoreService
   {
      private static var __revival_one:BtLocalStoreService;
      public function BtLocalStoreService()
      {
         
      }
      public static function get instance() : BtLocalStoreService
      {
         if(__revival_one == null)
         {
            __revival_one = new BtLocalStoreService();
         }
         return __revival_one;
      }
      public function tryConnectCenter(param1:Function) : void
      {
         
      }
      public function getAccountInfos() : Array
      {
         return null;
      }
      public function setAccountInfo(param1:Object) : void
      {
         
      }
   }
}
