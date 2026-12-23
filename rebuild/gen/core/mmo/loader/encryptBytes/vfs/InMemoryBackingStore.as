// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.encryptBytes.vfs
{
   import flash.events.EventDispatcher;
   import flash.utils.ByteArray;

   public class InMemoryBackingStore extends EventDispatcher implements IBackingStore
   {
      public function InMemoryBackingStore()
      {
         super();
      }
      public function get readOnly() : Boolean
      {
         return false;
      }
      public function getPaths() : Vector.<String>
      {
         return null;
      }
      public function flush() : void
      {
         
      }
      public function deleteFile(param1:String) : void
      {
         
      }
      public function addFile(param1:String, param2:ByteArray) : void
      {
         
      }
      public function addDirectory(param1:String) : void
      {
         
      }
      public function getFile(param1:String) : ByteArray
      {
         return null;
      }
      public function isDirectory(param1:String) : Boolean
      {
         return false;
      }
      public function pathExists(param1:String) : Boolean
      {
         return false;
      }
   }
}
