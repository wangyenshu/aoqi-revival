// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.scheduler
{
   import flash.display.Loader;
   import flash.display.LoaderInfo;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.system.ApplicationDomain;
   import flash.system.Capabilities;
   import flash.system.LoaderContext;
   import flash.utils.ByteArray;
   import mmo.loader.encrpyt.EncryptFile;
   import mmo.loader.error.InspectorErrorWatch;
   import mmo.loader.scheduler.data.ResDomainInfo;

   public class DomainLoader extends BaseLoader
   {
      public function DomainLoader(param1:ResInfo, param2:ByteArray)
      {
         super(param1,EncryptFile.isEncryptFile(param1.url) ? EncryptFile.decryptBytes(param2,param1.url) : param2);
      }
      override public function load() : void
      {
         
      }
      override protected function dispose() : void
      {
         
      }
   }
}
