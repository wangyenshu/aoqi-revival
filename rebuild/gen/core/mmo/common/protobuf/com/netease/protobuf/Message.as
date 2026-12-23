// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.protobuf.com.netease.protobuf
{
   import flash.utils.ByteArray;
   
   public class Message
   {
      
      public function Message()
      {
         super();
      }
      
      public function mergeFrom(param1:ByteArray) : void
      {
         param1.endian = "bigEndian";
         this.readFromSlice(param1,0);
      }
      
      public function mergeDelimitedFrom(param1:ByteArray) : void
      {
         param1.endian = "littleEndian";
         ReadUtils.read$TYPE_MESSAGE(param1,this);
      }
      
      final public function writeTo(param1:WritingBuffer) : void
      {
         var _loc2_:WritingBuffer = new WritingBuffer();
         this.writeToBuffer(_loc2_);
         _loc2_.toNormal(param1);
      }
      
      final public function writeDelimitedTo(param1:WritingBuffer) : void
      {
         var _loc2_:WritingBuffer = new WritingBuffer();
         WriteUtils.write$TYPE_MESSAGE(_loc2_,this);
         _loc2_.toNormal(param1);
      }
      
      public function readFromSlice(param1:ByteArray, param2:uint) : void
      {
      }
      
      public function writeToBuffer(param1:WritingBuffer) : void
      {
      }
      
      private function writeSingleUnknown(param1:WritingBuffer, param2:uint, param3:*) : void
      {
         WriteUtils.write$TYPE_UINT32(param1,param2);
         switch(param2 & 7)
         {
            case WireType.VARINT:
               WriteUtils.write$TYPE_UINT64(param1,param3);
               break;
            case WireType.FIXED_64_BIT:
               WriteUtils.write$TYPE_FIXED64(param1,param3);
               break;
            case WireType.LENGTH_DELIMITED:
               WriteUtils.write$TYPE_BYTES(param1,param3);
               break;
            case WireType.FIXED_32_BIT:
               WriteUtils.write$TYPE_FIXED32(param1,param3);
         }
      }
      
      final protected function writeUnknown(param1:WritingBuffer, param2:String) : void
      {
         var _loc3_:uint = Number(param2);
         if(_loc3_.toString() == "NaN")
         {
            return;
         }
         if(_loc3_ == 0)
         {
         }
         WriteUtils.writeUnknownPair(param1,_loc3_,this[param2]);
      }
      
      final protected function writeExtensionOrUnknown(param1:WritingBuffer, param2:String) : void
      {
         var fieldDescriptor:BaseFieldDescriptor = null;
         var output:WritingBuffer = param1;
         var fieldName:String = param2;
         try
         {
            fieldDescriptor = BaseFieldDescriptor.getExtensionByName(fieldName);
         }
         catch(e:Error)
         {
            writeUnknown(output,fieldName);
            return;
         }
         fieldDescriptor.write(output,this);
      }
      
      final protected function readUnknown(param1:ByteArray, param2:uint) : void
      {
         var _loc3_:* = undefined;
         switch(param2 & 7)
         {
            case WireType.VARINT:
               _loc3_ = ReadUtils.read$TYPE_UINT64(param1);
               break;
            case WireType.FIXED_64_BIT:
               _loc3_ = ReadUtils.read$TYPE_FIXED64(param1);
               break;
            case WireType.LENGTH_DELIMITED:
               _loc3_ = ReadUtils.read$TYPE_BYTES(param1);
               break;
            case WireType.FIXED_32_BIT:
               _loc3_ = ReadUtils.read$TYPE_FIXED32(param1);
         }
         var _loc4_:* = this[param2];
         if(!_loc4_)
         {
            this[param2] = _loc3_;
         }
         else if(_loc4_ is Array)
         {
            _loc4_.push(_loc3_);
         }
         else
         {
            this[param2] = [_loc4_,_loc3_];
         }
      }
      
      final protected function readExtensionOrUnknown(param1:Array, param2:ByteArray, param3:uint) : void
      {
         var _loc4_:Function = param1[param3];
         if(_loc4_ != null)
         {
            _loc4_(param2,this);
         }
         else
         {
            this.readUnknown(param2,param3);
         }
      }
      
      public function toString() : String
      {
         return "nothing to do!";
      }
   }
}

