// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.common.DateUtil;
   import mmo.common.GlobalVariable;
   import mmo.loader.common.datastructures.HashMap;
   
   public class ActivityClient
   {
      
      private static var _instance:ActivityClient;
      
      private static var extensionName:String = "TempActivityExtension";
      
      public static const cmdGetInfo:String = "1005_1";
      
      public static const cmdAct:String = "1005_2";
      
      public static const cmdSetUserVar:String = "1005_3";
      
      public static const cmdUpdateAuto:String = "1005_A";
      
      public static const cmdUpdateBuy:String = "1005_B";
      
      public static const CMD_PROCESS:String = "1006_1";
      
      public static const DelayedGetInfoTime:Number = 220;
      
      private static const KEY_PREFIX:String = "Activity_";
      
      private var lastGetInfoTime:Number = 0;
      
      private var arrDelayedExtInfo:Array = [];
      
      private var delayedGetInfoTimer:Timer = new Timer(DelayedGetInfoTime,0);
      
      private var _cacheActivityIds:Array = [];
      
      private var _cacheHashMap:HashMap = new HashMap();
      
      public function ActivityClient()
      {
         super();
      }
      
      public static function get instance() : ActivityClient
      {
         if(_instance == null)
         {
            _instance = new ActivityClient();
         }
         return _instance;
      }
      
      public function getInfo(param1:String, param2:String = "", param3:int = 0) : void
      {
         var _loc4_:Object = {
            "ook":param1,
            "tck":param2,
            "ai":param3
         };
         this.getActivityInfo(_loc4_);
      }
      
      public function getInfoByNewOneOff(param1:String, param2:String = "", param3:String = "", param4:int = 0, param5:String = "", param6:String = "") : void
      {
         var _loc7_:Object = {
            "key":param1,
            "nook":param2,
            "tck":param3,
            "ai":param4,
            "wck":param5,
            "ltk":param6
         };
         this.getActivityInfo(_loc7_);
      }
      
      public function getInfoByCache(param1:String, param2:String = "", param3:String = "", param4:int = 0, param5:String = "", param6:String = "") : void
      {
         var _loc9_:Object = null;
         var _loc7_:String = KEY_PREFIX + param4;
         var _loc8_:Object = GlobalVariable.instance.getVar(_loc7_);
         if(_loc8_ != null)
         {
            SocketClient.instance.dispatchEvent(new SocketClientEvent(cmdGetInfo,_loc8_));
         }
         else
         {
            this._cacheActivityIds.push(param4);
            SocketClient.instance.addEventListener(cmdGetInfo,this.onCacheInfo);
            _loc9_ = {
               "key":param1,
               "nook":param2,
               "tck":param3,
               "ai":param4,
               "wck":param5,
               "ltk":param6
            };
            this._cacheHashMap.add(_loc7_,_loc9_);
            this.getActivityInfo(_loc9_);
         }
      }
      
      public function getActivityInfo(param1:Object) : void
      {
         this.sendGetInfoMessage(param1);
      }
      
      private function onTimer(param1:TimerEvent) : void
      {
         this.sendGetInfoMessage(this.arrDelayedExtInfo.shift());
         if(this.arrDelayedExtInfo.length == 0)
         {
            this.delayedGetInfoTimer.removeEventListener(TimerEvent.TIMER,this.onTimer);
            this.delayedGetInfoTimer.stop();
         }
      }
      
      private function sendGetInfoMessage(param1:Object) : void
      {
         this.sendXtMessage(cmdGetInfo,param1);
         this.lastGetInfoTime = DateUtil.getServerTime().getTime();
      }
      
      public function act(param1:int, param2:int, param3:int = 0, param4:Object = null) : void
      {
         if(param4 == null)
         {
            this.sendXtMessage(cmdAct,{
               "ai":param1,
               "id":param2,
               "ci":param3
            });
         }
         else
         {
            this.sendXtMessage(cmdAct,{
               "ai":param1,
               "id":param2,
               "ci":param3,
               "ip":param4
            });
         }
      }
      
      public function setUserVar(param1:String, param2:*) : void
      {
         this.sendXtMessage(cmdSetUserVar,{
            "uvk":param1,
            "uvv":param2
         });
      }
      
      public function updateAuto(param1:int, param2:int, param3:String) : void
      {
         this.sendXtMessage(cmdUpdateAuto,{
            "ai":param1,
            "id":param2,
            "cn":param3
         });
      }
      
      public function updateBuy(param1:int, param2:int, param3:String, param4:int = 0) : void
      {
         this.sendXtMessage(cmdUpdateBuy,{
            "ai":param1,
            "id":param2,
            "cn":param3,
            "ci":param4
         });
      }
      
      public function process(param1:int, param2:int, param3:int, param4:Object = null) : void
      {
         var _loc6_:* = undefined;
         var _loc5_:Object = {
            "ri":param1,
            "pi":param2,
            "ci":param3
         };
         if(param4 != null)
         {
            for(_loc6_ in param4)
            {
               _loc5_[_loc6_] = param4[_loc6_];
            }
         }
         SocketClient.instance.sendXtMessage("RoutineExtension",CMD_PROCESS,_loc5_);
      }
      
      public function setNewOneOffCache(param1:int, param2:String) : void
      {
         var _loc3_:String = KEY_PREFIX + param1;
         var _loc4_:Object = this.getCacheValue(_loc3_);
         if(_loc4_ == null)
         {
            return;
         }
         var _loc5_:Object = this._cacheHashMap.getValue(_loc3_);
         var _loc6_:String = _loc5_["nook"];
         var _loc7_:Array = _loc6_.split(",");
         var _loc8_:Array = _loc4_.noov;
         var _loc9_:int = _loc7_.indexOf(param2);
         if(_loc9_ == -1)
         {
            throw new Error("set fail!!!");
         }
         _loc8_[_loc9_] = 1;
      }
      
      public function updateTodayCounterCache(param1:int, param2:String, param3:int) : void
      {
         this.updateCounterCanche("tck",param1,param2,param3);
      }
      
      public function updateWeeklyCounterCache(param1:int, param2:String, param3:int) : void
      {
         this.updateCounterCanche("wck",param1,param2,param3);
      }
      
      public function updateLongTimeCounterCache(param1:int, param2:String, param3:int) : void
      {
         this.updateCounterCanche("ltk",param1,param2,param3);
      }
      
      public function getNewOneOffCache(param1:int, param2:String) : int
      {
         var _loc3_:String = KEY_PREFIX + param1;
         var _loc4_:Object = this.getCacheValue(_loc3_);
         if(_loc4_ == null)
         {
            return 0;
         }
         var _loc5_:Object = this._cacheHashMap.getValue(_loc3_);
         var _loc6_:String = _loc5_["nook"];
         var _loc7_:Array = _loc6_.split(",");
         var _loc8_:Array = _loc4_.noov;
         var _loc9_:int = _loc7_.indexOf(param2);
         if(_loc9_ == -1)
         {
            throw new Error("get fail!!!");
         }
         return int(_loc8_[_loc9_]);
      }
      
      public function getTodayCounterCache(param1:int, param2:String) : int
      {
         return this.getCounterCanche("tck",param1,param2);
      }
      
      public function getWeeklyCounterCache(param1:int, param2:String) : int
      {
         return this.getCounterCanche("wck",param1,param2);
      }
      
      public function getLongTimeCounterCache(param1:int, param2:String) : int
      {
         return this.getCounterCanche("ltk",param1,param2);
      }
      
      private function updateCounterCanche(param1:String, param2:int, param3:String, param4:int) : void
      {
         var _loc5_:String = KEY_PREFIX + param2;
         var _loc6_:Object = this.getCacheValue(_loc5_);
         if(_loc6_ == null)
         {
            return;
         }
         var _loc7_:Object = this._cacheHashMap.getValue(_loc5_);
         var _loc8_:Array = String(_loc7_[param1]).split(",");
         var _loc9_:String = param1.substring(0,param1.length - 1) + "v";
         var _loc10_:Array = String(_loc6_[_loc9_]).split(",");
         var _loc11_:int = _loc8_.indexOf(param3);
         if(_loc11_ == -1)
         {
            throw new Error("update fail!!!");
         }
         _loc10_[_loc11_] = param4;
         _loc6_[_loc9_] = _loc10_.join(",");
      }
      
      private function getCounterCanche(param1:String, param2:int, param3:String) : int
      {
         var _loc4_:String = KEY_PREFIX + param2;
         var _loc5_:Object = this.getCacheValue(_loc4_);
         if(_loc5_ == null)
         {
            return 0;
         }
         var _loc6_:Object = this._cacheHashMap.getValue(_loc4_);
         var _loc7_:Array = String(_loc6_[param1]).split(",");
         var _loc8_:String = param1.substring(0,param1.length - 1) + "v";
         var _loc9_:Array = String(_loc5_[_loc8_]).split(",");
         var _loc10_:int = _loc7_.indexOf(param3);
         if(_loc10_ == -1)
         {
            throw new Error("get fail!!!");
         }
         return int(_loc9_[_loc10_]);
      }
      
      private function onCacheInfo(param1:SocketClientEvent) : void
      {
         var _loc2_:int = int(param1.params.ai);
         if(this._cacheActivityIds.indexOf(param1.params.ai) == -1)
         {
            return;
         }
         SocketClient.instance.removeEventListener(ActivityClient.cmdGetInfo,this.onCacheInfo);
         var _loc3_:String = KEY_PREFIX + _loc2_;
         GlobalVariable.instance.setVar(_loc3_,param1.params);
      }
      
      private function getCacheValue(param1:String) : Object
      {
         var _loc3_:String = null;
         var _loc2_:Object = GlobalVariable.instance.getVar(param1);
         if(_loc2_ == null)
         {
            _loc3_ = "No " + param1 + " cache!!!";
            throw new Error(_loc3_);
         }
         return _loc2_;
      }
      
      private function sendXtMessage(param1:String, param2:Object) : *
      {
         SocketClient.instance.sendXtMessage(extensionName,param1,param2);
      }
   }
}

