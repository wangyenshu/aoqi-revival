// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.hurlant.crypto.prng
{
   import flash.utils.ByteArray;
   
   public interface IPRNG
   {
      
      function getPoolSize() : uint;
      
      function init(param1:ByteArray) : void;
      
      function next() : uint;
      
      function dispose() : void;
      
      function toString() : String;
   }
}

