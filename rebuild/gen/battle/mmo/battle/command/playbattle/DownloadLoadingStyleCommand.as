// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the loading screen of the battle is the 2014 loader's (LoadingSpriteType.BATTLE); the chosen loading styles of later years and LoadingSpriteType.getBattleLoadingStyleSprite are later.
package mmo.battle.command.playbattle
{
   import flash.display.Sprite;
   import flash.events.IOErrorEvent;
   import flash.system.ApplicationDomain;
   import mmo.battle.userinfo.BattleUserInfoCarrier;
   import mmo.battle.util.BattleBridge;
   import mmo.battle.util.BattleContentUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.data.BattleInfo;
   import mmo.interfaces.battle.data.LoadingStyleResult;
   import mmo.interfaces.battle.data.PlayerInfo;
   import mmo.interfaces.battle.data.UseItemResult;
   import mmo.interfaces.material.battleloadingstyle.IBattleLoadingStyleService;
   import mmo.loader.LoadingSpriteType;
   import mmo.loader.loadingsprite.BattleLoadingStyleSpriteBySpecCtrl;
   import mmo.loader.loadingsprite.ILoadingSprite;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.util.command.SceneSimpleCommand;
   
   public class DownloadLoadingStyleCommand extends SceneSimpleCommand
   {
      
      private var _content:Object;
      
      private var _loadingStyleSvc:IBattleLoadingStyleService = ServiceContainer.getService(IBattleLoadingStyleService);
      
      public function DownloadLoadingStyleCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var self:DownloadLoadingStyleCommand = null;
         var content:Object = param1;
         this._content = content;
         self = this;
         this.loadMessageScrollControl(function():void
         {
            var _loc1_:Boolean = BattleContentUtil.getContentProperty(self._content,BattleContentUtil.PN_IS_MULTIPLAYER);
            if(_loc1_)
            {
               self.loadStyles([]);
            }
            else
            {
               self.loadLoadingStyle();
            }
         });
      }
      
      private function loadLoadingStyle() : void
      {
         var _loc4_:LoadingStyleResult = null;
         var _loc5_:int = 0;
         var _loc6_:PlayerInfo = null;
         var _loc1_:BattleInfo = BattleContentUtil.getContentProperty(this._content,BattleContentUtil.PN_BATTLE_INFO);
         var _loc2_:Array = [];
         var _loc3_:UseItemResult = BattleContentUtil.getContentProperty(this._content,BattleContentUtil.PN_ITEM_RESULT);
         if(_loc3_ != null)
         {
            for each(_loc4_ in _loc3_.loadingStyleResults)
            {
               _loc5_ = _loc4_.teamId ^ (_loc1_.exchangedTeamId ? 1 : 0);
               _loc6_ = _loc1_.getTeamInfoById(_loc5_).playerInfos[0];
               if(_loc6_.playerId == BattleUserInfoCarrier.i.userId)
               {
                  _loc2_.unshift(_loc4_.serverId);
               }
               else
               {
                  _loc2_.push(_loc4_.serverId);
               }
            }
         }
         this.loadStyles(_loc2_);
      }
      
      private function loadStyles(param1:Array) : void
      {
         var self:DownloadLoadingStyleCommand = null;
         var styleIds:Array = param1;
         self = this;
         var _loc2_:ILoadingSprite = LoadingSpriteType.getLoadingSprite(LoadingSpriteType.BATTLE,null);
         BattleContentUtil.setContentProperty(self._content,BattleContentUtil.PN_LOADING_STYLE,_loc2_);
         self.tryFinishCommand();
      }
      
      private function loadMessageScrollControl(param1:Function) : void
      {
         var self:DownloadLoadingStyleCommand = null;
         var callback:Function = param1;
         if(ApplicationDomain.currentDomain.hasDefinition("BattleMessage_ScrollArrowDown_downSkin"))
         {
            callback();
            return;
         }
         self = this;
         ResScheduler.getResource("battle/ui_res_msg_scroll_ctrl",function(param1:*):void
         {
            callback();
         },"",function(param1:IOErrorEvent):void
         {
            BattleContentUtil.setContentProperty(self._content,BattleContentUtil.PN_ERROR_MSG,param1.text);
            self.fail(self._content);
            self._content = null;
         });
      }
      
      private function tryFinishCommand() : void
      {
         this.succeed(this._content);
      }
   }
}

