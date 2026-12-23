// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.scheduler
{
   import flash.events.EventDispatcher;
   import flash.utils.ByteArray;

   public class BaseLoader extends EventDispatcher
   {
      protected var resInfo:ResInfo;
      protected var byteArray:ByteArray;
      public function BaseLoader(param1:ResInfo, param2:ByteArray)
      {
         super();
      }
      public function getResInfo() : ResInfo
      {
         return null;
      }
      public function load() : void
      {
         
      }
      protected function dispose() : void
      {
         
      }
   }
}
