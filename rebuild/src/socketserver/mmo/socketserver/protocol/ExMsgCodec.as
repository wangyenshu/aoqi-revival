package mmo.socketserver.protocol
{
   import flash.utils.ByteArray;
   import mmo.socketserver.util.ObjectSerializer;
   
   public class ExMsgCodec
   {
      
      private static var isXml:Boolean = false;
      
      public function ExMsgCodec()
      {
         super();
      }
      
      public static function initExMsgCodec() : void
      {
      }
      
      public static function readObject(param1:ByteArray) : Object
      {
         var _loc2_:Object = null;
         if(isXml)
         {
            _loc2_ = ObjectSerializer.getInstance().deserialize(param1.readUTF());
         }
         else
         {
            _loc2_ = param1.readObject();
         }
         return _loc2_;
      }
      
      public static function writeObject(param1:Object, param2:ByteArray) : void
      {
         var _loc3_:String = null;
         if(isXml)
         {
            _loc3_ = ObjectSerializer.getInstance().serialize(param1);
            param2.writeUTF(_loc3_);
         }
         else
         {
            param2.writeObject(param1);
         }
      }
   }
}

