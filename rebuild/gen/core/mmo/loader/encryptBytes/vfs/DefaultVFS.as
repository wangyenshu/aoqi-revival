// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.encryptBytes.vfs
{
   import flash.utils.ByteArray;
   import mmo.loader.encryptBytes.vfs.DefaultVFS;
   import mmo.loader.encryptBytes.vfs.PathUtils;

   public class DefaultVFS implements IVFS
   {
      public function DefaultVFS()
      {
         
      }
      public function addBackingStore(param1:IBackingStore, param2:String) : void
      {
         
      }
      public function addFile(param1:String, param2:ByteArray) : void
      {
         
      }
      public function addDirectory(param1:String) : void
      {
         
      }
      public function deleteFile(param1:String) : void
      {
         
      }
      public function set console(param1:ISpecialFile) : void
      {
         
      }
      public function get console() : ISpecialFile
      {
         return null;
      }
      public function addSpecialFile(param1:String, param2:ISpecialFile) : void
      {
         
      }
      public function getDirectoryEntries(param1:String) : Vector.<FileHandle>
      {
         return null;
      }
      public function getFileHandleFromPath(param1:String) : FileHandle
      {
         return null;
      }
      public function checkPath(param1:String) : String
      {
         return null;
      }
      public function openFile(param1:FileHandle, param2:int = -1) : int
      {
         return 0;
      }
      public function closeFile(param1:int) : void
      {
         
      }
      public function isValidFileDescriptor(param1:int) : Boolean
      {
         return false;
      }
      public function getFileHandleFromFileDescriptor(param1:int) : FileHandle
      {
         return null;
      }
   }
}
