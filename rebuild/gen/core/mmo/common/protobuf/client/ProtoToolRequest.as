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
   
   public class ProtoToolRequest extends Message
   {
      
      public static const Type:FieldDescriptor$TYPE_UINT32 = new FieldDescriptor$TYPE_UINT32("ProtoToolRequest.user_type","type",1 << 3 | WireType.VARINT);
      
      public static const USER_NAME:FieldDescriptor$TYPE_STRING = new FieldDescriptor$TYPE_STRING("ProtoToolRequest.user_name","userName",2 << 3 | WireType.LENGTH_DELIMITED);
      
      public static const CONTENT:FieldDescriptor$TYPE_STRING = new FieldDescriptor$TYPE_STRING("ProtoToolRequest.content","content",3 << 3 | WireType.LENGTH_DELIMITED);
      
      public var type:int;
      
      public var userName:String;
      
      public var content:String;
      
      public function ProtoToolRequest()
      {
         super();
      }
      
      final override public function writeToBuffer(param1:WritingBuffer) : void
      {
         var _loc2_:* = undefined;
         WriteUtils.writeTag(param1,WireType.VARINT,1);
         WriteUtils.write$TYPE_UINT32(param1,this.type);
         WriteUtils.writeTag(param1,WireType.LENGTH_DELIMITED,2);
         WriteUtils.write$TYPE_STRING(param1,this.userName);
         WriteUtils.writeTag(param1,WireType.LENGTH_DELIMITED,3);
         WriteUtils.write$TYPE_STRING(param1,this.content);
         for(_loc2_ in this)
         {
            super.writeUnknown(param1,_loc2_);
         }
      }
      
      final override public function readFromSlice(param1:ByteArray, param2:uint) : void
      {
         var _loc6_:uint = 0;
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc5_:uint = 0;
         while(param1.bytesAvailable > param2)
         {
            _loc6_ = ReadUtils.read$TYPE_UINT32(param1);
            switch(_loc6_ >> 3)
            {
               case 1:
                  if(_loc3_ != 0)
                  {
                     throw new IOError("Bad data format: ProtoToolRequest.type cannot be set twice.");
                  }
                  _loc3_++;
                  this.type = ReadUtils.read$TYPE_UINT32(param1);
                  break;
               case 2:
                  if(_loc4_ != 0)
                  {
                     throw new IOError("Bad data format: ProtoToolRequest.userName cannot be set twice.");
                  }
                  _loc4_++;
                  this.userName = ReadUtils.read$TYPE_STRING(param1);
                  break;
               case 3:
                  if(_loc5_ != 0)
                  {
                     throw new IOError("Bad data format: ProtoToolRequest.content cannot be set twice.");
                  }
                  _loc5_++;
                  this.content = ReadUtils.read$TYPE_STRING(param1);
                  break;
               default:
                  super.readUnknown(param1,_loc6_);
            }
         }
      }
   }
}

