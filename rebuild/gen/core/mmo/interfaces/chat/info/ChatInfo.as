// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.chat.info
{
   public class ChatInfo
   {
      
      private var _nickName:String;
      
      private var _nickNameCardStr:String;
      
      private var _msg:String;
      
      private var _channel:int;
      
      private var _time:Date;
      
      private var _extData:Object;
      
      private var _showType:int;
      
      private var _useType:int = 0;
      
      private var _keyId:Number;
      
      private var _extraMsg:String;
      
      private var _vipType:int;
      
      private var _clothes:String;
      
      private var _noUserCardLink:Boolean;
      
      private var _baiXingLv:int;
      
      private var _chaoxinxingRankInfo:String;
      
      public function ChatInfo(param1:String, param2:String, param3:String, param4:int, param5:Date, param6:Object = null, param7:int = 0, param8:String = "", param9:Boolean = false, param10:int = 0)
      {
         super();
         this._vipType = param7;
         this._clothes = param8;
         this._nickName = param1;
         this._nickNameCardStr = param2;
         this._msg = param3;
         this._channel = param4;
         this._time = param5;
         this._extData = param6;
         this._noUserCardLink = param9;
         this._baiXingLv = param10;
      }
      
      public function get isBaiXing() : Boolean
      {
         return this._baiXingLv > 0;
      }
      
      public function get clothes() : String
      {
         return this._clothes;
      }
      
      public function get vipType() : int
      {
         return this._vipType;
      }
      
      public function get nickName() : String
      {
         return this._nickName;
      }
      
      public function get msg() : String
      {
         if(Boolean(this._msg.match(/^[\*]+$/)))
         {
            return this._msg + "||$";
         }
         return this._msg;
      }
      
      public function get channel() : int
      {
         return this._channel;
      }
      
      public function get time() : Date
      {
         return this._time;
      }
      
      public function get extData() : Object
      {
         return this._extData;
      }
      
      public function get showType() : int
      {
         return this._showType;
      }
      
      public function set showType(param1:int) : void
      {
         this._showType = param1;
      }
      
      public function get keyId() : Number
      {
         return this._keyId;
      }
      
      public function set keyId(param1:Number) : void
      {
         this._keyId = param1;
      }
      
      public function get extraMsg() : String
      {
         return this._extraMsg;
      }
      
      public function set extraMsg(param1:String) : void
      {
         this._extraMsg = param1;
      }
      
      public function set channel(param1:int) : void
      {
         this._channel = param1;
      }
      
      public function get useType() : int
      {
         return this._useType;
      }
      
      public function set useType(param1:int) : void
      {
         this._useType = param1;
      }
      
      public function get nickNameCardStr() : String
      {
         return this._nickNameCardStr;
      }
      
      public function get noUserCardLink() : Boolean
      {
         return this._noUserCardLink;
      }
      
      public function set chaoxinxingRankInfo(param1:String) : void
      {
         this._chaoxinxingRankInfo = param1;
      }
      
      public function get chaoxinxingRankInfo() : String
      {
         return this._chaoxinxingRankInfo;
      }
   }
}

