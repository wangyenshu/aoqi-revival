// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the battles have the 2014 backgrounds (battlebg/), not the chosen backgrounds of later years; a scene's own background only when the 2014 manifest has it (the live list names scenes that got one later).
package mmo.battle.command.playbattle
{
   import mmo.battle.userinfo.BattleUserInfoCarrier;
   import mmo.loader.scheduler.VersManager;
   import mmo.battle.util.BattleContentUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.data.BackgroundResult;
   import mmo.interfaces.battle.data.BattleInfo;
   import mmo.interfaces.battle.data.PlayerInfo;
   import mmo.interfaces.battle.data.TeamInfo;
   import mmo.interfaces.battle.data.UseItemResult;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.material.MaterialCommonData;
   import mmo.interfaces.material.battlebackground.IBattleBackgroundService;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class DownloadBackgroundCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      public static const BACKGROUND_FILE_PREFIX:String = "battlebg/";
      
      public static const DEFAULT_BACKGROUND_POSTFIX:String = "default";
      
      public static const DEFAULT_BACKGROUND_FILE:String = BACKGROUND_FILE_PREFIX + DEFAULT_BACKGROUND_POSTFIX;
      
      public static const NEW_BACKGROUND_FILE_PREFIX:String = "battlebackground/bg";
      
      public static const NEW_DEFAULT_ID:int = 1;
      
      private var _backgroundSvc:IBattleBackgroundService = ServiceContainer.getService(IBattleBackgroundService);
      
      public function DownloadBackgroundCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc2_:IBattleConfig = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_BATTLE_CONFIG);
         var _loc3_:Array = BattleContentUtil.getPreDownloadList(param1);
         var _loc4_:BattleInfo = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_BATTLE_INFO);
         var _loc5_:UseItemResult = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_ITEM_RESULT);
         // REVIVAL: the battle backgrounds a player chooses (battlebackground/bg_<n>) are later;
         // the 2014 battles have the 2014 background of the scene (battlebg/), or the default one.
         BattleContentUtil.setContentProperty(param1,BattleContentUtil.BACKGROUND,0);
         var _loc7_:String = _loc4_.sceneName;
         if(_loc2_.backgroundScenes.indexOf(_loc7_) != -1 && VersManager.versionMap[BACKGROUND_FILE_PREFIX + _loc7_] != null)
         {
            _loc3_.push(BACKGROUND_FILE_PREFIX + _loc7_);
         }
         else
         {
            _loc3_.push(DEFAULT_BACKGROUND_FILE);
         }
         var _loc8_:MaterialCommonData = BattleContentUtil.getContentProperty(param1,BattleContentUtil.PN_GAIN_COOLPETSTONE_DATA);
         if(_loc8_ != null)
         {
            _loc3_.push(BACKGROUND_FILE_PREFIX + _loc2_.coolPetStoneBGInfo[_loc8_.id]);
         }
         this.succeed(param1);
      }
      
      private function selectBackground(param1:BattleInfo, param2:UseItemResult) : int
      {
         var _loc6_:BackgroundResult = null;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:TeamInfo = null;
         var _loc11_:PlayerInfo = null;
         var _loc12_:Array = null;
         if(param2 == null)
         {
            return NEW_DEFAULT_ID;
         }
         var _loc3_:Array = [];
         var _loc4_:Array = [];
         var _loc5_:int = BattleUserInfoCarrier.i.userId;
         for each(_loc6_ in param2.backgroundResults)
         {
            _loc8_ = int(_loc6_.serverId);
            if(!(_loc8_ == NEW_DEFAULT_ID || !this._backgroundSvc.hasBackgroundData(String(_loc8_))))
            {
               _loc9_ = _loc6_.teamId ^ (param1.exchangedTeamId ? 1 : 0);
               _loc10_ = param1.getTeamInfoById(_loc9_);
               _loc11_ = _loc10_.playerInfos[0];
               _loc12_ = _loc11_.playerId == _loc5_ ? _loc3_ : _loc4_;
               _loc12_.push(_loc8_);
            }
         }
         _loc7_ = _loc3_.length > 0 ? _loc3_ : _loc4_;
         return _loc7_.length > 0 ? int(_loc7_[int(Math.random() * _loc7_.length)]) : NEW_DEFAULT_ID;
      }
   }
}

