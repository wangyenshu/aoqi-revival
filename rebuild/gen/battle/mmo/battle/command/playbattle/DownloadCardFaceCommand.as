// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.command.playbattle
{
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.battle.userinfo.BattleUserInfoCarrier;
   import mmo.battle.util.BattleContentUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.data.BattleInfo;
   import mmo.interfaces.battle.data.CardFaceResult;
   import mmo.interfaces.battle.data.PlayerInfo;
   import mmo.interfaces.battle.data.UseItemResult;
   import mmo.interfaces.material.battlecardface.IBattleCardFaceService;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.util.command.SceneSimpleCommand;
   
   public class DownloadCardFaceCommand extends SceneSimpleCommand
   {
      
      private static const DEFAULT_CARD_FACE:int = 1;
      
      private var _content:Object;
      
      private var _counter:int = 0;
      
      private var _cardFaceSvc:IBattleCardFaceService = ServiceContainer.getService(IBattleCardFaceService);
      
      public function DownloadCardFaceCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         var _loc2_:Boolean = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_IS_MULTIPLAYER);
         if(_loc2_)
         {
            this.succeed(this._content);
         }
         else
         {
            this.loadCardFaces();
         }
      }
      
      private function loadCardFaces() : void
      {
         var _loc3_:CardFaceResult = null;
         var _loc4_:int = 0;
         var _loc5_:PlayerInfo = null;
         var _loc1_:BattleInfo = BattleContentUtil.getContentProperty(this._content,BattleContentUtil.PN_BATTLE_INFO);
         var _loc2_:UseItemResult = BattleContentUtil.getContentProperty(this._content,BattleContentUtil.PN_ITEM_RESULT);
         if(_loc2_ != null)
         {
            this._counter = _loc2_.cardFaceResults.length;
            if(this._counter == 0)
            {
               this.tryFinishCommand();
            }
            else
            {
               for each(_loc3_ in _loc2_.cardFaceResults)
               {
                  _loc4_ = _loc3_.teamId ^ (_loc1_.exchangedTeamId ? 1 : 0);
                  _loc5_ = _loc1_.getTeamInfoById(_loc4_).playerInfos[0];
                  this.loadCardFace(_loc5_,_loc3_,_loc4_ == 0);
               }
            }
         }
         else
         {
            this.tryFinishCommand();
         }
      }
      
      private function loadCardFace(param1:PlayerInfo, param2:CardFaceResult, param3:Boolean) : void
      {
         var extData:Object = null;
         var self:DownloadCardFaceCommand = null;
         var playerInfo:PlayerInfo = param1;
         var cardFaceR:CardFaceResult = param2;
         var isLeft:Boolean = param3;
         extData = {
            "v":cardFaceR.extData,
            "isLeft":isLeft,
            "playerName":playerInfo.playerName,
            "avatarInfo":null
         };
         if(BattleUserInfoCarrier.isDefault() || cardFaceR.serverId != DownloadCardFaceCommand.DEFAULT_CARD_FACE)
         {
            this.loadCardFaceView(cardFaceR,extData,isLeft);
            return;
         }
         self = this;
         BattleUserInfoCarrier.i.getAvatarInfo(playerInfo.playerName,function(param1:AvatarInfo):void
         {
            extData.avatarInfo = param1 == null ? new AvatarInfo() : param1;
            self.loadCardFaceView(cardFaceR,extData,isLeft);
         });
      }
      
      private function loadCardFaceView(param1:CardFaceResult, param2:Object, param3:Boolean) : void
      {
         var self:DownloadCardFaceCommand = null;
         var cardFaceR:CardFaceResult = param1;
         var extData:Object = param2;
         var isLeft:Boolean = param3;
         self = this;
         this._cardFaceSvc.loadCardFaceRes(cardFaceR.serverId,extData,function(param1:int, param2:Sprite, param3:ApplicationDomain):void
         {
            var _loc4_:String = isLeft ? BattleContentUtil.PN_PLAYER_AVATAR_L : BattleContentUtil.PN_PLAYER_AVATAR_R;
            BattleContentUtil.setContentProperty(self._content,_loc4_,param2);
            self.tryFinishCommand();
         },BattleContentUtil.getContentProperty(this._content,BattleContentUtil.PN_DOMAIN));
      }
      
      private function tryFinishCommand() : void
      {
         --this._counter;
         if(this._counter <= 0)
         {
            this.succeed(this._content);
         }
      }
   }
}

