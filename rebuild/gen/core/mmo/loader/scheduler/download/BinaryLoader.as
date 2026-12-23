// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.scheduler.download
{
   import com.hurlant.util.Base64;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.external.ExternalInterface;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.utils.ByteArray;
   import mmo.loader.LoaderANE;
   import mmo.loader.scheduler.ResInfo;
   import mmo.loader.scheduler.VersManager;
   import mmo.loader.util.MD5Util;

   public class BinaryLoader extends EventDispatcher
   {
      public static const INDEX_DB_ERROR_POS_INIT_CALLBACK:int = 0;
      public static const INDEX_DB_ERROR_POS_INIT:int = 1;
      public static const INDEX_DB_ERROR_POS_LOAD:int = 2;
      public static const INDEX_DB_ERROR_POS_STORE:int = 3;
      protected var _resInfo:ResInfo;
      public function BinaryLoader()
      {
         super();
      }
      public static function initIndexedDBManual__(param1:Function, param2:Function) : void
      {
         
      }
      public function get priority() : int
      {
         return 0;
      }
      public function get resInfo() : ResInfo
      {
         return null;
      }
      public function getByteArray() : ByteArray
      {
         return null;
      }
      public function load(param1:ResInfo) : void
      {
         
      }
      public function destroy() : void
      {
         
      }
   }
}
