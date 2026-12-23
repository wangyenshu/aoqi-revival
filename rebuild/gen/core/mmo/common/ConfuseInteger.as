// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import com.hurlant.crypto.Crypto;
   import com.hurlant.util.Hex;
   import flash.utils.ByteArray;
   
   public class ConfuseInteger
   {
      
      private static const KEY_SOURCE:String = "0123456789abcdef";
      
      private var key:ByteArray;
      
      private var encryptedValue:ByteArray;
      
      public function ConfuseInteger(param1:int = 0)
      {
         super();
         this.key = Hex.toArray(this.getRandomString(14));
         this.setValue(param1);
      }
      
      public function setValue(param1:int) : int
      {
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.writeInt(param1);
         this.encryptedValue = this.encryptByDES(_loc2_);
         return 0;
      }
      
      public function getValue() : int
      {
         var _loc1_:ByteArray = this.decryptByDES(this.encryptedValue);
         _loc1_.position = 0;
         return _loc1_.readInt();
      }
      
      public function add(param1:int) : int
      {
         return this.setValue(this.getValue() + param1);
      }
      
      public function multi(param1:int) : int
      {
         return this.setValue(this.getValue() * param1);
      }
      
      private function getRandomString(param1:int) : String
      {
         var _loc4_:int = 0;
         var _loc2_:String = "";
         var _loc3_:int = 0;
         while(_loc3_ < param1)
         {
            _loc4_ = KEY_SOURCE.length * Math.random();
            _loc2_ += KEY_SOURCE.charAt(_loc4_);
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function encryptByDES(param1:ByteArray) : ByteArray
      {
         var _loc2_:ByteArray = this.copyArray(param1);
         Crypto.getCipher("simple-aes-cbc",this.key).encrypt(_loc2_);
         return _loc2_;
      }
      
      private function decryptByDES(param1:ByteArray) : ByteArray
      {
         var _loc2_:ByteArray = this.copyArray(param1);
         Crypto.getCipher("simple-aes-cbc",this.key).decrypt(_loc2_);
         return _loc2_;
      }
      
      private function copyArray(param1:ByteArray) : ByteArray
      {
         var _loc2_:ByteArray = new ByteArray();
         var _loc3_:int = int(param1.position);
         param1.position = 0;
         _loc2_.writeBytes(param1,0,param1.length);
         param1.position = _loc3_;
         return _loc2_;
      }
   }
}

