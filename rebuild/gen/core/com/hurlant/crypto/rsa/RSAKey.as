// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package com.hurlant.crypto.rsa
{
   import com.hurlant.crypto.prng.Random;
   import com.hurlant.math.BigInteger;
   import com.hurlant.util.Memory;
   import flash.utils.ByteArray;

   public class RSAKey
   {
      public var e:int;
      public var n:BigInteger;
      public var d:BigInteger;
      public var p:BigInteger;
      public var q:BigInteger;
      public var dmp1:BigInteger;
      public var dmq1:BigInteger;
      public var coeff:BigInteger;
      protected var canDecrypt:Boolean;
      protected var canEncrypt:Boolean;
      public function RSAKey(param1:BigInteger, param2:int, param3:BigInteger = null, param4:BigInteger = null, param5:BigInteger = null, param6:BigInteger = null, param7:BigInteger = null, param8:BigInteger = null)
      {
         
      }
      public static function parsePublicKey(param1:String, param2:String) : RSAKey
      {
         return null;
      }
      public static function parsePrivateKey(param1:String, param2:String, param3:String, param4:String = null, param5:String = null, param6:String = null, param7:String = null, param8:String = null) : RSAKey
      {
         return null;
      }
      public static function generate(param1:uint, param2:String) : RSAKey
      {
         return null;
      }
      protected static function bigRandom(param1:int, param2:Random) : BigInteger
      {
         return null;
      }
      public function getBlockSize() : uint
      {
         return 0;
      }
      public function dispose() : void
      {
         
      }
      public function encrypt(param1:ByteArray, param2:ByteArray, param3:uint, param4:Function = null) : void
      {
         
      }
      public function decrypt(param1:ByteArray, param2:ByteArray, param3:uint, param4:Function = null) : void
      {
         
      }
      public function sign(param1:ByteArray, param2:ByteArray, param3:uint, param4:Function = null) : void
      {
         
      }
      public function verify(param1:ByteArray, param2:ByteArray, param3:uint, param4:Function = null) : void
      {
         
      }
      public function toString() : String
      {
         return null;
      }
      public function dump() : String
      {
         return null;
      }
      protected function doPublic(param1:BigInteger) : BigInteger
      {
         return null;
      }
      protected function doPrivate2(param1:BigInteger) : BigInteger
      {
         return null;
      }
      protected function doPrivate(param1:BigInteger) : BigInteger
      {
         return null;
      }
   }
}
