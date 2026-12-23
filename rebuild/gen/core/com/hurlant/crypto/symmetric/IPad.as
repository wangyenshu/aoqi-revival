// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.hurlant.crypto.symmetric
{
   import flash.utils.ByteArray;
   
   public interface IPad
   {
      
      function pad(param1:ByteArray) : void;
      
      function unpad(param1:ByteArray) : void;
      
      function setBlockSize(param1:uint) : void;
   }
}

