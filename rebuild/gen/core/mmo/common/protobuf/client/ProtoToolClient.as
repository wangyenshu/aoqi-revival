// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.protobuf.client
{
   import com.adobe.utils.StringUtil;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.Socket;
   import flash.system.Security;
   import flash.utils.ByteArray;
   import mmo.common.CommonUtil;
   import mmo.common.protobuf.com.netease.protobuf.WritingBuffer;
   import mmo.common.user.UserInfo;
   
   public class ProtoToolClient
   {
      
      private static var _inst:ProtoToolClient;
      
      public static const Type_SceneEt:int = 2;
      
      public static const Type_SceneEt_Clean:int = 3;
      
      public static const Type_Excel_Task:int = 4;
      
      public static const Type_Art_Task:int = 5;
      
      private static const IP:String = "10.18.8.5";
      
      private static const PORT:int = 7266;
      
      private static const STATUS_SOCKET_CONNECTED:int = 9997;
      
      private static const STATUS_SOCKET_CONNECT_FAIL:int = 9998;
      
      private static const ObjCodeMap:Object = {
         "0":new ProtoToolCode(0,"有报错信息：",true,true),
         "9997":new ProtoToolCode(9997,"上一个任务还在传输中，请稍后再试",true),
         "9998":new ProtoToolCode(9998,"连接失败，检查服务器是否已经开启",true),
         "9999":new ProtoToolCode(9999,"上传完毕，等待邮件或者企业微信通知",true)
      };
      
      private var _userName:String;
      
      private var _type:int;
      
      private var _data:String;
      
      private var _socket:Socket;
      
      private var _callback:Function;
      
      private var _totalLength:int;
      
      private var _connentFailCounter:int;
      
      private const FailConnentTimesLimit:int = 3;
      
      public function ProtoToolClient()
      {
         super();
         this._connentFailCounter = 0;
         this._socket = new Socket();
      }
      
      public static function get instance() : ProtoToolClient
      {
         return _inst = _inst || new ProtoToolClient();
      }
      
      private function getCode(param1:int) : ProtoToolCode
      {
         if(ObjCodeMap.hasOwnProperty(param1 + ""))
         {
            return ObjCodeMap[param1];
         }
         return ProtoToolCode.getEmpty(param1);
      }
      
      public function upload(param1:int, param2:String, param3:Function, param4:String) : void
      {
         var _loc5_:ProtoToolCode = null;
         if(this._socket.connected)
         {
            _loc5_ = this.getCode(STATUS_SOCKET_CONNECTED);
            CommonUtil.applyCallback(this._callback,[_loc5_.msg]);
            ++this._connentFailCounter;
            if(this._connentFailCounter > this.FailConnentTimesLimit)
            {
               this._connentFailCounter = 0;
               this.tryCloseScoket();
            }
            return;
         }
         this._connentFailCounter = 0;
         this._type = param1;
         this._userName = StringUtil.format("%s|%s(%s)-%s",UserInfo.userName,UserInfo.nickName,UserInfo.userIp,param4);
         this._data = param2;
         this._callback = param3;
         this._socket.addEventListener(Event.CONNECT,this.onConnect);
         this._socket.addEventListener(IOErrorEvent.IO_ERROR,this.onIOError);
         this._socket.addEventListener(SecurityErrorEvent.SECURITY_ERROR,this.onSecurityError);
         this._socket.addEventListener(Event.CLOSE,this.onClose);
         this._socket.addEventListener(ProgressEvent.SOCKET_DATA,this.onSocketData);
         Security.loadPolicyFile(StringUtil.format("xmlsocket://%s:%d",IP,PORT));
         this._socket.connect(IP,PORT);
      }
      
      private function onConnect(param1:Event) : void
      {
         this._socket.removeEventListener(Event.CONNECT,this.onConnect);
         this.sendMsg();
      }
      
      private function sendMsg() : void
      {
         var _loc1_:ByteArray = new ByteArray();
         _loc1_.endian = "bigEndian";
         this.writeInt64(2,_loc1_);
         var _loc2_:WritingBuffer = new WritingBuffer();
         _loc2_.endian = "bigEndian";
         var _loc3_:* = new ProtoToolRequest();
         _loc3_.userName = this._userName;
         _loc3_.content = this._data;
         _loc3_.type = this._type;
         _loc3_.writeTo(_loc2_);
         var _loc4_:int = _loc1_.length + _loc2_.length;
         var _loc5_:ByteArray = new ByteArray();
         _loc5_.endian = "bigEndian";
         this.writeInt64(_loc4_,_loc5_);
         var _loc6_:ByteArray = new ByteArray();
         _loc5_.position = 0;
         _loc6_.writeBytes(_loc5_,0,_loc5_.length);
         _loc1_.position = 0;
         _loc6_.writeBytes(_loc1_,0,_loc1_.length);
         _loc2_.position = 0;
         _loc6_.writeBytes(_loc2_,0,_loc2_.length);
         _loc6_.position = 0;
         this._socket.writeBytes(_loc6_);
         this._socket.flush();
      }
      
      private function onIOError(param1:IOErrorEvent) : void
      {
         this.tryCloseScoket();
         var _loc2_:ProtoToolCode = this.getCode(STATUS_SOCKET_CONNECT_FAIL);
         CommonUtil.applyCallback(this._callback,[_loc2_.msg]);
      }
      
      private function onSecurityError(param1:SecurityErrorEvent) : void
      {
         this.tryCloseScoket();
         var _loc2_:ProtoToolCode = this.getCode(STATUS_SOCKET_CONNECT_FAIL);
         CommonUtil.applyCallback(this._callback,[_loc2_.msg]);
      }
      
      private function onSocketData(param1:ProgressEvent) : void
      {
         this.checkResponse();
      }
      
      private function checkResponse() : void
      {
         var _loc1_:ByteArray = null;
         var _loc2_:WritingBuffer = null;
         var _loc3_:* = undefined;
         var _loc4_:ProtoToolCode = null;
         var _loc5_:String = null;
         while(Boolean(this._socket) && Boolean(this._socket.connected) && this._socket.bytesAvailable > 8)
         {
            _loc1_ = new ByteArray();
            _loc1_.endian = "bigEndian";
            this._socket.readBytes(_loc1_,0,8);
            this._totalLength = this.readInt64(_loc1_);
            if(this._totalLength > 0 && this._socket.bytesAvailable >= this._totalLength)
            {
               _loc2_ = new WritingBuffer();
               this._socket.readBytes(_loc2_,0,this._totalLength);
               _loc3_ = new ProtoToolResponse();
               _loc3_.mergeFrom(_loc2_);
               _loc4_ = this.getCode(_loc3_.status);
               _loc5_ = _loc4_.msg;
               if(_loc4_.needAddSvcMsg)
               {
                  _loc5_ += _loc3_.msg;
               }
               CommonUtil.applyCallback(this._callback,[_loc5_]);
               if(_loc4_.needClose)
               {
                  this.tryCloseScoket();
               }
            }
         }
      }
      
      private function tryCloseScoket() : void
      {
         if(Boolean(this._socket))
         {
            this._socket.close();
         }
      }
      
      private function onClose(param1:Event) : void
      {
      }
      
      private function readInt64(param1:ByteArray) : Number
      {
         var _loc2_:uint = param1.readUnsignedInt();
         var _loc3_:Number = param1.readUnsignedInt();
         var _loc4_:int = _loc2_ & 0x7FFFFFFF;
         if(0 != uint(0x80000000 & _loc2_))
         {
            return (4294967296 * _loc4_ + _loc3_) * -1;
         }
         return 4294967296 * _loc4_ + _loc3_;
      }
      
      private function writeInt64(param1:Number, param2:ByteArray) : void
      {
         var _loc3_:Number = param1;
         if(0 > param1)
         {
            _loc3_ *= -1;
         }
         var _loc4_:uint = _loc3_ % 4294967296;
         var _loc5_:uint = (_loc3_ - _loc4_) / 4294967296;
         if(0 > param1)
         {
            _loc5_ |= 2147483648;
         }
         param2.writeUnsignedInt(_loc5_);
         param2.writeUnsignedInt(_loc4_);
      }
   }
}

