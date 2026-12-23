// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.util
{
   import flash.display.BitmapData;
   import flash.events.StatusEvent;
   import flash.system.Capabilities;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   import mmo.battle.entity.BattleBase;
   import mmo.battle.userinfo.BattleUserInfoCarrier;
   import mmo.interfaces.battle.data.BattleInfo;
   import mmo.interfaces.battle.data.BattleResult;
   import mmo.interfaces.battle.data.FighterInfo;
   import mmo.interfaces.battle.data.PlayerInfo;
   import mmo.interfaces.battle.data.TeamInfo;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.loader.layer.LayerManager;
   
   public class BattleBridgeANE
   {
      
      private static const CLOSED:String = "battleOuterClosed";
      
      private static const READY:String = "battleOuterReady";
      
      private var _context:Object;
      
      private var _statusListener:Function;
      
      private var _closedCallback:Function;
      
      private var _readyCallback:Function;
      
      private var _pending:Boolean;
      
      public function BattleBridgeANE()
      {
         super();
      }
      
      public static function canTryPlay(param1:Object) : Boolean
      {
         var _loc6_:TeamInfo = null;
         if(!BattleUserInfoCarrier.isDefault() || Capabilities.playerType != "Desktop" || Capabilities.version.indexOf("AND ") != 0)
         {
            return false;
         }
         var _loc2_:BattleBase = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_BATTLE) as BattleBase;
         if(_loc2_ == null || !_loc2_.battleOuterEnabled || getQualifiedClassName(_loc2_) != "mmo.battle.entity::BattleBase" || _loc2_.battleResult.battleParams != null || !_loc2_.skipBattleFlowButtonVisible || !_loc2_.switchSimpleBattleResVisible || _loc2_.skipBattleFlowButtonWaitTime > 0 || _loc2_.getSkipBattleFlowParams("autoSkipBattleTime") != null || _loc2_.getSkipBattleFlowParams("forceSimpleBattle") != null)
         {
            return false;
         }
         var _loc3_:BattleResult = _loc2_.battleResult;
         if(_loc3_.flashToH5Info == null)
         {
            return false;
         }
         var _loc4_:Object = _loc3_.flashToH5Info.oriBrData;
         if(_loc4_ == null || _loc4_.tbt != null || _loc4_.brs != null || _loc4_.or == null || !(_loc4_.fr is Array))
         {
            return false;
         }
         var _loc5_:BattleInfo = _loc3_.battleInfo;
         for each(_loc6_ in _loc5_.teamInfos)
         {
            if(_loc6_.playerInfos.length != 1)
            {
               return false;
            }
         }
         return true;
      }
      
      public static function canPlay(param1:Object) : Boolean
      {
         var _loc4_:TeamInfo = null;
         var _loc5_:PlayerInfo = null;
         var _loc6_:FighterInfo = null;
         var _loc7_:Array = null;
         if(!BattleBridgeANE.canTryPlay(param1))
         {
            return false;
         }
         var _loc2_:IBattleConfig = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_BATTLE_CONFIG);
         var _loc3_:BattleInfo = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_BATTLE_INFO);
         loop0:
         for each(_loc4_ in _loc3_.teamInfos)
         {
            var _loc10_:int = 0;
            var _loc11_:* = _loc4_.playerInfos;
            loop1:
            while(true)
            {
               for each(_loc5_ in _loc11_)
               {
                  for each(_loc6_ in _loc5_.fighterInfos)
                  {
                     _loc7_ = _loc2_.getEmbedEffectDefines(_loc6_.raceId);
                     if(_loc7_ != null && _loc7_.length > 0)
                     {
                        break loop1;
                     }
                  }
               }
               continue loop0;
            }
            return false;
         }
         return true;
      }
      
      public function play(param1:Object, param2:Function, param3:String = "", param4:Function = null, param5:Object = null) : Boolean
      {
         var bridgeClass:Class = null;
         var json:String = null;
         var self:BattleBridgeANE = null;
         var accepted:Boolean = false;
         var br:Object = param1;
         var closedCallback:Function = param2;
         var resultMessage:String = param3;
         var readyCallback:Function = param4;
         var infoObj:Object = param5;
         if(this._context != null || closedCallback == null)
         {
            return false;
         }
         try
         {
            bridgeClass = getDefinitionByName("com.bt100.aoqi.nativebridge.RuffleBattle") as Class;
            this._context = new bridgeClass();
            if(this._context == null || this._context.isSupported() !== true)
            {
               this.dispose();
               return false;
            }
            if("setReturnStage" in this._context)
            {
               this._context.setReturnStage(LayerManager.stage);
            }
            json = JSON.stringify({
               "br":br,
               "battleResultMessage":resultMessage,
               "battleUserInfo":infoObj
            });
            this._closedCallback = closedCallback;
            this._readyCallback = readyCallback;
            this._pending = true;
            self = this;
            this._statusListener = function(param1:StatusEvent):void
            {
               self.onStatus(param1);
            };
            this._context.addEventListener(StatusEvent.STATUS,this._statusListener);
            accepted = this._context.playBattleOuter(json,false) === true;
            if(accepted)
            {
               return true;
            }
         }
         catch(error:Error)
         {
         }
         this.dispose();
         return false;
      }
      
      private function onStatus(param1:StatusEvent) : void
      {
         var reason:String;
         var message:String;
         var snapshot:BitmapData;
         var callback:Function;
         var ready:Function = null;
         var result:Object = null;
         var evt:StatusEvent = param1;
         if(this._pending && evt.code == BattleBridgeANE.READY)
         {
            ready = this._readyCallback;
            this._readyCallback = null;
            if(ready != null)
            {
               ready();
            }
            return;
         }
         if(!this._pending || evt.code != BattleBridgeANE.CLOSED)
         {
            return;
         }
         reason = "unavailable";
         message = "外部战斗返回了无效的关闭信息";
         try
         {
            result = JSON.parse(evt.level);
            if(result != null && result.reason is String && result.reason.length > 0)
            {
               reason = result.reason;
               message = result.message is String ? result.message : "";
            }
         }
         catch(error:Error)
         {
            message = "外部战斗关闭信息解析失败：" + error.message;
         }
         snapshot = null;
         if(reason == "finished" && this._context != null && "takeSnapshotBitmapData" in this._context)
         {
            snapshot = this._context.takeSnapshotBitmapData() as BitmapData;
         }
         callback = this._closedCallback;
         this.dispose();
         callback(reason,message,snapshot);
      }
      
      public function dispose() : void
      {
         this._pending = false;
         this._closedCallback = null;
         this._readyCallback = null;
         if(this._context != null)
         {
            if(this._statusListener != null)
            {
               this._context.removeEventListener(StatusEvent.STATUS,this._statusListener);
            }
            try
            {
               this._context.dispose();
            }
            catch(error:Error)
            {
            }
            this._context = null;
         }
         this._statusListener = null;
      }
   }
}

