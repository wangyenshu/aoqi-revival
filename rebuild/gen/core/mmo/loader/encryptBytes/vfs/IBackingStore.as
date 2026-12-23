// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.encryptBytes.vfs
{
   import flash.utils.ByteArray;

   public interface IBackingStore
   {
      function addFile(param1:String, param2:ByteArray) : void;
      function deleteFile(param1:String) : void;
      function getPaths() : Vector.<String>;
      function getFile(param1:String) : ByteArray;
      function pathExists(param1:String) : Boolean;
      function isDirectory(param1:String) : Boolean;
      function flush() : void;
      function get readOnly() : Boolean;
   }
}
