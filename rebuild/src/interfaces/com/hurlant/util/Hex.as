// REVIVAL: the hex helpers of the crypto library the later client code uses (com.hurlant.util.Hex),
// written for this project: the decompiled live class does not compile with the Royale compiler,
// so the core had a stub that returned nothing, and mmo.common.ConfuseInteger (which keeps the
// numbers of the scene scripts: 小空的英雄战气 …) threw on its null key.
package com.hurlant.util
{
   import flash.utils.ByteArray;

   public class Hex
   {
      public function Hex()
      {
         super();
      }

      /** Hex digits (spaces and colons ignored) to bytes. */
      public static function toArray(hex:String) : ByteArray
      {
         var s:String = hex.replace(/[\s:]/g, "");
         if(s.length % 2 == 1)
         {
            s = "0" + s;
         }
         var out:ByteArray = new ByteArray();
         var i:int = 0;
         while(i < s.length)
         {
            out.writeByte(parseInt(s.substr(i, 2), 16));
            i += 2;
         }
         out.position = 0;
         return out;
      }

      /** Bytes to hex digits, with colons between them if asked. */
      public static function fromArray(bytes:ByteArray, colons:Boolean = false) : String
      {
         var s:String = "";
         var i:int = 0;
         while(i < bytes.length)
         {
            s += ("0" + int(bytes[i]).toString(16)).substr(-2, 2);
            if(colons && i < bytes.length - 1)
            {
               s += ":";
            }
            i++;
         }
         return s;
      }

      public static function toString(hex:String) : String
      {
         var b:ByteArray = toArray(hex);
         return b.readUTFBytes(b.length);
      }

      public static function fromString(text:String, colons:Boolean = false) : String
      {
         var b:ByteArray = new ByteArray();
         b.writeUTFBytes(text);
         return fromArray(b, colons);
      }
   }
}
