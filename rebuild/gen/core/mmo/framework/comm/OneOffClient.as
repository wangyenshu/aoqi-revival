// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   import flash.utils.ByteArray;
   
   public class OneOffClient
   {
      
      private static var _instance:OneOffClient;
      
      public static const CMD_INIT_ONE_OFF:String = "13_1";
      
      public static const RQST_SET_ONE_OFF:String = "13_2";
      
      public static const RSPN_ON_ONE_OFF_UPDATE:String = "13_3";
      
      private static const EXTENSION_NAME:String = "OneOffExtension";
      
      private static const TIMELESS_KEY:String = "timeless";
      
      private static const WEEKLY_KEY:String = "weekly";
      
      private static const BIT_NUM_IN_BYTE:int = 8;
      
      private var _timelessState:Array;
      
      private var _weeklyState:Array;
      
      private var _type2State:Object;
      
      public function OneOffClient()
      {
         super();
         SocketClient.instance.addEventListener(RSPN_ON_ONE_OFF_UPDATE,this.onOneOffUpdate);
      }
      
      public static function get instance() : OneOffClient
      {
         if(_instance == null)
         {
            _instance = new OneOffClient();
         }
         return _instance;
      }
      
      private static function check1(param1:Object, param2:String) : void
      {
         if(!param1.hasOwnProperty(param2) || param1[param2] == null)
         {
            throw new Error("No field named " + param2 + ".");
         }
         if(!(param1[param2] is ByteArray))
         {
            throw new Error("The field named " + param2 + " is not instance of ByteArray.");
         }
      }
      
      public function getState() : void
      {
         SocketClient.instance.addEventListener(CMD_INIT_ONE_OFF,this.onGetState);
         this.sendXtMessage(CMD_INIT_ONE_OFF);
      }
      
      public function getTimeless(param1:int) : Boolean
      {
         return this._timelessState[param1];
      }
      
      public function setTimeless(param1:int) : void
      {
         var _loc2_:Boolean = Boolean(this._timelessState[param1]);
         if(_loc2_ == true)
         {
            return;
         }
         this.sendXtMessage(RQST_SET_ONE_OFF,{
            "t":TIMELESS_KEY,
            "id":param1
         });
      }
      
      public function getWeekly(param1:int) : Boolean
      {
         if(this._weeklyState == null)
         {
            return false;
         }
         return this._weeklyState[param1];
      }
      
      public function setWeekly(param1:int) : void
      {
         var _loc2_:Boolean = Boolean(this._weeklyState[param1]);
         if(_loc2_ == true)
         {
            return;
         }
         this.sendXtMessage(RQST_SET_ONE_OFF,{
            "t":WEEKLY_KEY,
            "id":param1
         });
      }
      
      private function onGetState(param1:SocketClientEvent) : void
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         if(param1.params == null)
         {
            throw new Error("Command 13_1 responded error, params is null.");
         }
         check1(param1.params,TIMELESS_KEY);
         check1(param1.params,WEEKLY_KEY);
         var _loc2_:ByteArray = param1.params[TIMELESS_KEY];
         this._timelessState = new Array(_loc2_.length * BIT_NUM_IN_BYTE);
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_.length)
         {
            _loc6_ = _loc2_.readByte();
            _loc7_ = 0;
            while(_loc7_ < BIT_NUM_IN_BYTE)
            {
               this._timelessState[_loc3_ * BIT_NUM_IN_BYTE + _loc7_] = Boolean(_loc6_ >> _loc7_ & 1);
               _loc7_++;
            }
            _loc3_++;
         }
         var _loc4_:ByteArray = param1.params[WEEKLY_KEY];
         this._weeklyState = new Array(_loc4_.length * BIT_NUM_IN_BYTE);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc8_ = _loc4_.readByte();
            _loc9_ = 0;
            while(_loc9_ < BIT_NUM_IN_BYTE)
            {
               this._weeklyState[_loc5_ * BIT_NUM_IN_BYTE + _loc9_] = Boolean(_loc8_ >> _loc9_ & 1);
               _loc9_++;
            }
            _loc5_++;
         }
         this._type2State = {};
         this._type2State[TIMELESS_KEY] = this._timelessState;
         this._type2State[WEEKLY_KEY] = this._weeklyState;
      }
      
      private function onOneOffUpdate(param1:SocketClientEvent) : void
      {
         var _loc2_:String = param1.params.t;
         var _loc3_:int = int(param1.params.id);
         if(this._type2State == null)
         {
            return;
         }
         var _loc4_:Array = this._type2State[_loc2_];
         _loc4_[_loc3_] = !_loc4_[_loc3_];
      }
      
      private function sendXtMessage(param1:String, param2:Object = null) : *
      {
         SocketClient.instance.sendXtMessage(EXTENSION_NAME,param1,param2);
      }
   }
}

