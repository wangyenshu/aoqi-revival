// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.protobuf.client
{
   import flash.errors.IOError;
   import flash.utils.ByteArray;
   import mmo.common.protobuf.com.netease.protobuf.Message;
   import mmo.common.protobuf.com.netease.protobuf.ReadUtils;
   import mmo.common.protobuf.com.netease.protobuf.WireType;
   import mmo.common.protobuf.com.netease.protobuf.WriteUtils;
   import mmo.common.protobuf.com.netease.protobuf.WritingBuffer;
   import mmo.common.protobuf.com.netease.protobuf.fieldDescriptors.FieldDescriptor$TYPE_STRING;
   import mmo.common.protobuf.com.netease.protobuf.fieldDescriptors.FieldDescriptor$TYPE_UINT32;
   
   public final dynamic class ProtoToolResponse extends Message
   {
      
      public static const STATUS:FieldDescriptor$TYPE_UINT32 = new FieldDescriptor$TYPE_UINT32("ProtoToolResponse.status","status",1 << 3 | WireType.VARINT);
      
      public static const MSG:FieldDescriptor$TYPE_STRING = new FieldDescriptor$TYPE_STRING("ProtoToolRequest.msg","content",2 << 3 | WireType.LENGTH_DELIMITED);
      
      public var status:uint;
      
      public var msg:String;
      
      public function ProtoToolResponse()
      {
         super();
      }
      
      final override public function writeToBuffer(param1:WritingBuffer) : void
      {
         var _loc2_:* = undefined;
         WriteUtils.writeTag(param1,WireType.VARINT,1);
         WriteUtils.write$TYPE_UINT32(param1,this.status);
         WriteUtils.writeTag(param1,WireType.LENGTH_DELIMITED,2);
         WriteUtils.write$TYPE_STRING(param1,this.msg);
         for(_loc2_ in this)
         {
            super.writeUnknown(param1,_loc2_);
         }
      }
      
      final override public function readFromSlice(param1:ByteArray, param2:uint) : void
      {
         var _loc5_:uint = 0;
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         while(param1.bytesAvailable > param2)
         {
            _loc5_ = ReadUtils.read$TYPE_UINT32(param1);
            switch(_loc5_ >> 3)
            {
               case 1:
                  if(_loc3_ != 0)
                  {
                     throw new IOError("Bad data format: ProtoToolResponse.status cannot be set twice.");
                  }
                  _loc3_++;
                  this.status = ReadUtils.read$TYPE_UINT32(param1);
                  break;
               case 2:
                  if(_loc4_ != 0)
                  {
                     throw new IOError("Bad data format: ProtoToolResponse.msg cannot be set twice.");
                  }
                  _loc4_++;
                  this.msg = ReadUtils.read$TYPE_STRING(param1);
                  break;
               default:
                  super.readUnknown(param1,_loc5_);
            }
         }
      }
   }
}

