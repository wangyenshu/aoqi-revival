// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.encrpyt
{
   import flash.utils.ByteArray;
   import flash.utils.Endian;
   import mmo.config.ConfigReader;
   import mmo.loader.encryptBytes.*;
   import mmo.loader.error.HttpCollectClientLogService;

   public class EncryptFile
   {
      public static var isLocal:Boolean = false;
      public function EncryptFile()
      {
         
      }
      public static function init() : void
      {
         
      }
      public static function isEncryptFile(param1:String) : Boolean
      {
         return false;
      }
      public static function decryptBytes(param1:ByteArray, param2:String) : ByteArray
      {
         return null;
      }
   }
}
