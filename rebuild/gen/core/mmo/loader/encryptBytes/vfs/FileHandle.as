// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.encryptBytes.vfs
{
   import flash.utils.ByteArray;
   import mmo.loader.encryptBytes.vfs.CheckPath;
   import mmo.loader.encryptBytes.vfs.FileHandle;
   import mmo.loader.encryptBytes.vfs.IVFS;

   public class FileHandle
   {
      public var readable:Boolean;
      public var writeable:Boolean;
      public var appending:Boolean;
      public var position:uint;
      public function FileHandle(param1:IBackingStore = null, param2:String = null, param3:ByteArray = null, param4:ISpecialFile = null, param5:Boolean = true, param6:Boolean = false, param7:Boolean = false, param8:Boolean = false, param9:String = null, param10:uint = 0)
      {
         
      }
      public static function makeSpecialFile(param1:ISpecialFile) : FileHandle
      {
         return null;
      }
      public static function makeRegularFile(param1:String, param2:String, param3:IBackingStore, param4:ByteArray, param5:Boolean) : FileHandle
      {
         return null;
      }
      public function get backingStore() : IBackingStore
      {
         return null;
      }
      public function get backingStoreRelativePath() : String
      {
         return null;
      }
      public function get bytes() : ByteArray
      {
         return null;
      }
      public function get callback() : ISpecialFile
      {
         return null;
      }
      public function get isDirectory() : Boolean
      {
         return false;
      }
      public function get path() : String
      {
         return null;
      }
   }
}
