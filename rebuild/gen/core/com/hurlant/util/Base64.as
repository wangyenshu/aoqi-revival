// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.hurlant.util
{
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   
   public class Base64
   {
      
      private static const BASE64_CHARS:String = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=";
      
      private static const BASE64_CHAR_VEC:Vector.<String> = new Vector.<String>(BASE64_CHARS.length);
      
      private static const BASE64_CHAR_INDEX_MAP:Dictionary = new Dictionary();
      
      public static const version:String = "1.0.0";
      
      (function():*
      {
         var _loc1_:* = 0;
         while(_loc1_ < BASE64_CHARS.length)
         {
            BASE64_CHAR_INDEX_MAP[BASE64_CHARS.charAt(_loc1_)] = _loc1_;
            BASE64_CHAR_VEC[_loc1_] = BASE64_CHARS.charAt(_loc1_);
            _loc1_++;
         }
      })();
      
      public function Base64()
      {
         super();
         throw new Error("Base64 class is static container only");
      }
      
      public static function encode(param1:String) : String
      {
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.writeUTFBytes(param1);
         return encodeByteArray(_loc2_);
      }
      
      public static function encodeByteArray(param1:ByteArray) : String
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc2_:Vector.<String> = new Vector.<String>();
         param1.position = 0;
         while(param1.bytesAvailable > 0)
         {
            _loc3_ = 0;
            if(param1.bytesAvailable > 0)
            {
               _loc4_ = int(param1.readUnsignedByte());
               _loc3_ = 1;
               if(param1.bytesAvailable > 0)
               {
                  _loc5_ = int(param1.readUnsignedByte());
                  _loc3_ = 2;
                  if(param1.bytesAvailable > 0)
                  {
                     _loc6_ = int(param1.readUnsignedByte());
                     _loc3_ = 3;
                  }
               }
            }
            _loc7_ = (_loc4_ & 0xFC) >> 2;
            _loc8_ = (_loc4_ & 3) << 4 | _loc5_ >> 4;
            _loc9_ = (_loc5_ & 0x0F) << 2 | _loc6_ >> 6;
            _loc10_ = _loc6_ & 0x3F;
            if(_loc3_ < 3)
            {
               _loc10_ = 64;
               if(_loc3_ < 2)
               {
                  _loc9_ = 64;
                  if(_loc3_ < 1)
                  {
                     _loc8_ = 64;
                  }
               }
            }
            _loc2_.push(BASE64_CHAR_VEC[_loc7_] + BASE64_CHAR_VEC[_loc8_] + BASE64_CHAR_VEC[_loc9_] + BASE64_CHAR_VEC[_loc10_]);
         }
         return _loc2_.join("");
      }
      
      public static function decode(param1:String) : String
      {
         var _loc2_:ByteArray = decodeToByteArray(param1);
         return _loc2_.readUTFBytes(_loc2_.length);
      }
      
      public static function decodeToByteArray(param1:String) : ByteArray
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc2_:ByteArray = new ByteArray();
         var _loc10_:uint = 0;
         while(_loc10_ < param1.length)
         {
            _loc3_ = int(BASE64_CHAR_INDEX_MAP[param1.charAt(_loc10_)]);
            _loc4_ = int(BASE64_CHAR_INDEX_MAP[param1.charAt(_loc10_ + 1)]);
            _loc5_ = int(BASE64_CHAR_INDEX_MAP[param1.charAt(_loc10_ + 2)]);
            _loc6_ = int(BASE64_CHAR_INDEX_MAP[param1.charAt(_loc10_ + 3)]);
            _loc7_ = (_loc3_ << 2) + ((_loc4_ & 0x30) >> 4);
            _loc8_ = ((_loc4_ & 0x0F) << 4) + ((_loc5_ & 0x3C) >> 2);
            _loc9_ = ((_loc5_ & 3) << 6) + _loc6_;
            if(_loc4_ != 64)
            {
               _loc2_.writeByte(_loc7_);
               if(_loc5_ != 64)
               {
                  _loc2_.writeByte(_loc8_);
                  if(_loc6_ != 64)
                  {
                     _loc2_.writeByte(_loc9_);
                  }
               }
            }
            _loc10_ += 4;
         }
         _loc2_.position = 0;
         return _loc2_;
      }
   }
}

