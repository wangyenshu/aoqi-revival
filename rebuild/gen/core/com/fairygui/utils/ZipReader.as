// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.utils
{
   import flash.utils.ByteArray;
   import flash.utils.Endian;
   
   public class ZipReader
   {
      
      private var _stream:ByteArray;
      
      private var _entries:Object;
      
      public function ZipReader(param1:ByteArray)
      {
         super();
         this._stream = param1;
         this._stream.endian = Endian.LITTLE_ENDIAN;
         this._entries = {};
         this.readEntries();
      }
      
      public function get entries() : Object
      {
         return this._entries;
      }
      
      private function readEntries() : void
      {
         var _loc4_:uint = 0;
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:ZipEntry = null;
         var _loc1_:ByteArray = new ByteArray();
         _loc1_.endian = Endian.LITTLE_ENDIAN;
         this._stream.position = this._stream.length - 22;
         this._stream.readBytes(_loc1_,0,22);
         _loc1_.position = 10;
         var _loc2_:int = int(_loc1_.readUnsignedShort());
         _loc1_.position = 16;
         this._stream.position = _loc1_.readUnsignedInt();
         _loc1_.length = 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            this._stream.readBytes(_loc1_,0,46);
            _loc1_.position = 28;
            _loc4_ = _loc1_.readUnsignedShort();
            _loc5_ = this._stream.readUTFBytes(_loc4_);
            _loc6_ = this._stream.position + _loc1_.readUnsignedShort() + _loc1_.readUnsignedShort();
            _loc7_ = _loc5_.charAt(_loc5_.length - 1);
            if(_loc7_ == "/" || _loc7_ == "\\")
            {
               this._stream.position = _loc6_;
            }
            else
            {
               _loc5_ = _loc5_.replace(/\\/g,"/");
               _loc8_ = new ZipEntry();
               _loc8_.name = _loc5_;
               _loc1_.position = 10;
               _loc8_.compress = _loc1_.readUnsignedShort();
               _loc1_.position = 16;
               _loc8_.crc = _loc1_.readUnsignedInt();
               _loc8_.size = _loc1_.readUnsignedInt();
               _loc8_.sourceSize = _loc1_.readUnsignedInt();
               _loc1_.position = 42;
               _loc8_.offset = _loc1_.readUnsignedInt();
               this._stream.position = _loc8_.offset;
               this._stream.readBytes(_loc1_,0,30);
               _loc1_.position = 26;
               _loc8_.offset += _loc1_.readUnsignedShort() + _loc1_.readUnsignedShort() + 30;
               this._stream.position = _loc6_;
               this._entries[_loc5_] = _loc8_;
            }
            _loc3_++;
         }
      }
      
      public function getEntryData(param1:String) : ByteArray
      {
         var _loc2_:ZipEntry = this._entries[param1];
         if(!_loc2_)
         {
            return null;
         }
         var _loc3_:ByteArray = new ByteArray();
         if(!_loc2_.size)
         {
            return _loc3_;
         }
         this._stream.position = _loc2_.offset;
         this._stream.readBytes(_loc3_,0,_loc2_.size);
         if(Boolean(_loc2_.compress))
         {
            _loc3_.inflate();
         }
         return _loc3_;
      }
   }
}

class ZipEntry
{
   
   public var name:String;
   
   public var offset:uint;
   
   public var size:uint;
   
   public var sourceSize:uint;
   
   public var compress:int;
   
   public var crc:uint;
   
   public function ZipEntry()
   {
      super();
   }
}
