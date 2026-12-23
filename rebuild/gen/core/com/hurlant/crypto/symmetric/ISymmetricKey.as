// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.hurlant.crypto.symmetric
{
   import flash.utils.ByteArray;
   
   public interface ISymmetricKey
   {
      
      function getBlockSize() : uint;
      
      function encrypt(param1:ByteArray, param2:uint = 0) : void;
      
      function decrypt(param1:ByteArray, param2:uint = 0) : void;
      
      function dispose() : void;
      
      function toString() : String;
   }
}

