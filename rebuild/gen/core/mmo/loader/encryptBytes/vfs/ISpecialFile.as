// LATER: decompiled from the live loader (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.loader.encryptBytes.vfs
{

   public interface ISpecialFile
   {
      function read(param1:int, param2:int, param3:int, param4:int) : int;
      function write(param1:int, param2:int, param3:int, param4:int) : int;
      function fcntl(param1:int, param2:int, param3:int, param4:int) : int;
      function ioctl(param1:int, param2:int, param3:int, param4:int) : int;
   }
}
