// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.entity
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.events.Event;
   import mmo.battle.command.playbattle.DownloadConfigCommand;
   import mmo.battle.userinfo.BattleUserInfoCarrier;
   import mmo.battle.util.BattleBridgeANE;
   import mmo.battle.util.BattleContentUtil;
   import mmo.battle.util.BattleUtil;
   import mmo.common.DateUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.panel.floatpanel.FloatPanelManager;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.battle.data.BattleInfo;
   import mmo.interfaces.battle.data.PlayerInfo;
   import mmo.interfaces.battle.data.TeamInfo;
   import mmo.interfaces.battle.events.BattleEvent;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.loader.layer.HangUpLevel;
   import mmo.loader.layer.LayerManager;
   import mmo.util.command.SceneCommandEvent;
   
   public class BattleOuterPlayer
   {
      
      private static const PROGRESS_KEY:String = "battleOuterPreparing";
      
      private var _progressShown:Boolean;
      
      private var _content:Object;
      
      private var _fallbackCallback:Function;
      
      private var _closedCallback:Function;
      
      private var _prepareListener:Function;
      
      private var _configCommand:DownloadConfigCommand;
      
      private var _configListener:Function;
      
      private var _bridge:BattleBridgeANE;
      
      public function BattleOuterPlayer()
      {
         super();
      }
      
      public function start(param1:Object, param2:Function, param3:Function) : void
      {
         var self:BattleOuterPlayer = null;
         var content:Object = param1;
         var fallbackCallback:Function = param2;
         var closedCallback:Function = param3;
         this._content = content;
         this._fallbackCallback = fallbackCallback;
         this._closedCallback = closedCallback;
         this._progressShown = true;
         ProgressFullSprite.show(false,BattleOuterPlayer.PROGRESS_KEY);
         self = this;
         this._prepareListener = function(param1:Event):void
         {
            self.clearPrepareListener();
            self.prepare();
         };
         LayerManager.stage.addEventListener(Event.EXIT_FRAME,this._prepareListener);
      }
      
      private function prepare() : void
      {
         var self:BattleOuterPlayer = null;
         if(!BattleBridgeANE.canTryPlay(this._content))
         {
            this.fallback();
            return;
         }
         self = this;
         this._configCommand = new DownloadConfigCommand();
         this._configListener = function(param1:SceneCommandEvent):void
         {
            self.onConfigReady();
         };
         this._configCommand.addEventListener(SceneCommandEvent.SUCCEED,this._configListener);
         this._configCommand.execute(this._content);
      }
      
      private function onConfigReady() : void
      {
         var self:BattleOuterPlayer = null;
         this.clearConfigCommand();
         if(!BattleBridgeANE.canPlay(this._content))
         {
            this.fallback();
            return;
         }
         self = this;
         this.prepareBattleUserInfo(function(param1:Object):void
         {
            if(self._content != null)
            {
               self.playPreparedBattle(param1);
            }
         });
      }
      
      private function prepareBattleUserInfo(param1:Function) : void
      {
         var collect:Function;
         var infoObj:Object = null;
         var team:TeamInfo = null;
         var pending:int = 0;
         var self:BattleOuterPlayer = null;
         var avatarPlayer:PlayerInfo = null;
         var player:PlayerInfo = null;
         var callback:Function = param1;
         infoObj = {
            "userId":BattleUserInfoCarrier.i.userId,
            "userName":BattleUserInfoCarrier.i.userName,
            "nickName":BattleUserInfoCarrier.i.nickName,
            "skipAppearWaitSecond":BattleUserInfoCarrier.i.getSkipAppearWaitSecond(),
            "serverTimeMs":DateUtil.getServerTimeInMS_SRC(),
            "avatars":{}
         };
         var info:BattleInfo = this._content[BattleContentUtil.PN_BATTLE_INFO];
         var players:Array = [];
         for each(team in info.teamInfos)
         {
            for each(player in team.playerInfos)
            {
               if(player.playerType != PlayerInfo.PLAYER_TYPE_AI)
               {
                  players.push(player);
               }
            }
         }
         pending = int(players.length);
         if(pending == 0)
         {
            callback(infoObj);
            return;
         }
         self = this;
         collect = function(param1:PlayerInfo):void
         {
            var player:PlayerInfo = param1;
            BattleUserInfoCarrier.i.getAvatarInfo(player.playerName,function(param1:AvatarInfo):void
            {
               if(self._content == null)
               {
                  return;
               }
               infoObj.avatars[player.playerName] = param1 == null ? "" : param1.toString();
               --pending;
               if(pending == 0)
               {
                  callback(infoObj);
               }
            });
         };
         for each(avatarPlayer in players)
         {
            collect(avatarPlayer);
         }
      }
      
      private function playPreparedBattle(param1:Object) : void
      {
         var resultMessage:String;
         var self:BattleOuterPlayer = null;
         var battle:BattleBase = null;
         var infoObj:Object = param1;
         this._bridge = new BattleBridgeANE();
         self = this;
         battle = this._content[BattleContentUtil.PN_BATTLE];
         resultMessage = this.getResultMessage(battle);
         if(!this._bridge.play(battle.battleResult.flashToH5Info.oriBrData,function(param1:String, param2:String, param3:BitmapData = null):void
         {
            var _loc5_:* = undefined;
            if(param3 != null)
            {
               _loc5_ = new Bitmap(param3);
               self._content["OuterBattleSnapshot"] = _loc5_;
               LayerManager.switchLayer(LayerManager.FIGHTING_LAYER,HangUpLevel.HIDE);
               LayerManager.getFightingScene().addChild(_loc5_);
            }
            var _loc4_:* = self._closedCallback;
            self.dispose();
            _loc4_(param1,param2);
         },resultMessage,function():void
         {
            self.closeProgress();
            ModalDialogManager.getInstance().clearAll();
            FloatPanelManager.getInstance().clearAll();
            ProgressFullSprite.close();
            if(self._content != null)
            {
               battle.dispatchEvent(new BattleEvent(BattleEvent.ON_BATTLE_INITING));
               if(self._content != null)
               {
                  battle.dispatchEvent(new BattleEvent(BattleEvent.ON_BATTLE_PLAY,{"external":true}));
               }
            }
         },infoObj))
         {
            this.fallback();
            return;
         }
         this._content[BattleContentUtil.PN_OUTER_BATTLE] = true;
         this._content[BattleContentUtil.PN_OUTER_RESULT_MESSAGE] = resultMessage;
      }
      
      private function getResultMessage(param1:BattleBase) : String
      {
         if(this._content[BattleContentUtil.PN_OUTER_BATTLE_FLOW_ONLY] === true || param1.hasEventListener(BattleEvent.RESULT_NOTIFICATION) || this._content[BattleContentUtil.PN_GAIN_COOLPETSTONE_DATA] != null)
         {
            return "";
         }
         var _loc2_:int = int(this._content[BattleContentUtil.PN_WINNER_TEAM_ID]);
         if(_loc2_ == -1)
         {
            return "战成平手";
         }
         var _loc3_:BattleInfo = this._content[BattleContentUtil.PN_BATTLE_INFO];
         var _loc4_:String = BattleUserInfoCarrier.i.nickName;
         if(BattleUtil.isCurUserInTeam(_loc3_,_loc2_,_loc4_) || BattleUtil.isCurUserInTeam(_loc3_,1 - _loc2_,_loc4_))
         {
            return "";
         }
         return "战斗结束";
      }
      
      private function fallback() : void
      {
         var _loc1_:Function = this._fallbackCallback;
         this.dispose();
         _loc1_();
      }
      
      private function clearPrepareListener() : void
      {
         if(this._prepareListener != null)
         {
            LayerManager.stage.removeEventListener(Event.EXIT_FRAME,this._prepareListener);
            this._prepareListener = null;
         }
      }
      
      private function clearConfigCommand() : void
      {
         if(this._configCommand != null)
         {
            this._configCommand.removeEventListener(SceneCommandEvent.SUCCEED,this._configListener);
            this._configCommand = null;
            this._configListener = null;
         }
      }
      
      private function closeProgress() : void
      {
         if(this._progressShown)
         {
            this._progressShown = false;
            ProgressFullSprite.close(BattleOuterPlayer.PROGRESS_KEY);
         }
      }
      
      public function dispose() : void
      {
         this.closeProgress();
         this.clearPrepareListener();
         this.clearConfigCommand();
         if(this._bridge != null)
         {
            this._bridge.dispose();
            this._bridge = null;
         }
         this._content = null;
         this._fallbackCallback = null;
         this._closedCallback = null;
      }
   }
}

