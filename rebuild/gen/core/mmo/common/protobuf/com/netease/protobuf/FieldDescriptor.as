// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.protobuf.com.netease.protobuf
{
   import flash.utils.ByteArray;
   
   public class FieldDescriptor extends BaseFieldDescriptor
   {
      
      public function FieldDescriptor()
      {
         super();
      }
      
      final public function read(param1:ByteArray, param2:Message) : void
      {
         param2[name] = readSingleField(param1);
      }
      
      override public function write(param1:WritingBuffer, param2:*) : void
      {
         WriteUtils.write$TYPE_UINT32(param1,tag);
         writeSingleField(param1,param2[name]);
      }
   }
}

