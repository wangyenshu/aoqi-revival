// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.protobuf.com.netease.protobuf.fieldDescriptors
{
   import flash.utils.ByteArray;
   import mmo.common.protobuf.com.netease.protobuf.FieldDescriptor;
   import mmo.common.protobuf.com.netease.protobuf.ReadUtils;
   import mmo.common.protobuf.com.netease.protobuf.WriteUtils;
   import mmo.common.protobuf.com.netease.protobuf.WritingBuffer;
   
   public final class FieldDescriptor$TYPE_STRING extends FieldDescriptor
   {
      
      public function FieldDescriptor$TYPE_STRING(param1:String, param2:String, param3:uint)
      {
         super();
         this.fullName = param1;
         this.name = param2;
         this.tag = param3;
      }
      
      override public function get type() : Class
      {
         return String;
      }
      
      override public function readSingleField(param1:ByteArray) : *
      {
         return ReadUtils.read$TYPE_STRING(param1);
      }
      
      override public function writeSingleField(param1:WritingBuffer, param2:*) : void
      {
         WriteUtils.write$TYPE_STRING(param1,param2);
      }
   }
}

