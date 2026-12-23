// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.hurlant.crypto.hash
{
   import flash.utils.ByteArray;
   
   public interface IHash
   {
      
      function getInputSize() : uint;
      
      function getHashSize() : uint;
      
      function hash(param1:ByteArray) : ByteArray;
      
      function toString() : String;
   }
}

