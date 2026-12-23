// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.protobuf.client
{
   public class ProtoToolCode
   {
      
      private var _isEmpty:Boolean;
      
      private var _id:int;
      
      private var _msg:String;
      
      private var _needClose:Boolean;
      
      private var _needAddSvcMsg:Boolean;
      
      public function ProtoToolCode(param1:int, param2:String, param3:Boolean = true, param4:Boolean = false, param5:Boolean = false)
      {
         super();
         this._id = param1;
         this._msg = param2;
         this._needClose = param3;
         this._needAddSvcMsg = param4;
         this._isEmpty = param5;
      }
      
      public static function getEmpty(param1:int) : ProtoToolCode
      {
         return new ProtoToolCode(param1,"未知状态码！" + param1,true,false,true);
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function get msg() : String
      {
         return this._msg;
      }
      
      public function get needClose() : Boolean
      {
         return this._needClose;
      }
      
      public function get needAddSvcMsg() : Boolean
      {
         return this._needAddSvcMsg;
      }
      
      public function get isEmpty() : Boolean
      {
         return this._isEmpty;
      }
   }
}

