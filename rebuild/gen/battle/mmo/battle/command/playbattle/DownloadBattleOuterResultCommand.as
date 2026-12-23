// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.command.playbattle
{
   import flash.system.ApplicationDomain;
   import mmo.battle.util.BattleContentUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.interfaces.battle.data.CatchPetResult;
   import mmo.loader.CustomLoader;
   import mmo.loader.CustomLoaderEvent;
   import mmo.loader.LoadingSpriteType;
   import mmo.loader.scheduler.ResPriority;
   import mmo.util.command.SceneSimpleCommand;
   
   public class DownloadBattleOuterResultCommand extends SceneSimpleCommand
   {
      
      private static const RESULT_RESOURCES:Array = ["battle/common_res","battle/gainexp_res","battle/battle_pk"];
      
      private var _content:Object;
      
      private var _loader:CustomLoader;
      
      private var _completeListener:Function;
      
      private var _errorListener:Function;
      
      public function DownloadBattleOuterResultCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var list:Array;
         var domain:ApplicationDomain;
         var self:DownloadBattleOuterResultCommand = null;
         var catchResult:CatchPetResult = null;
         var content:Object = param1;
         this._content = content;
         list = [];
         if(content[BattleContentUtil.PN_OUTER_BATTLE_FLOW_ONLY] !== true)
         {
            list = DownloadBattleOuterResultCommand.RESULT_RESOURCES.concat();
            catchResult = content[BattleContentUtil.PN_CATCH_RESULT];
            if(catchResult != null && catchResult.catchPetInfos != null && catchResult.catchPetInfos.length > 0)
            {
               list.push("battle/catch_res");
            }
         }
         if(content[BattleContentUtil.PN_GAIN_COOLPETSTONE_DATA] != null)
         {
            list.push("battle/gaincoolpetstone_res");
         }
         if(list.length == 0)
         {
            this.finish();
            return;
         }
         domain = content[BattleContentUtil.PN_DOMAIN];
         this._loader = new CustomLoader(ResPriority.HIGHEST,true,domain);
         self = this;
         this._completeListener = function(param1:CustomLoaderEvent):void
         {
            self.finish();
         };
         this._errorListener = function(param1:CustomLoaderEvent):void
         {
            self.onError(param1.file);
         };
         this._loader.addEventListener(CustomLoaderEvent.onLoadCompleted,this._completeListener);
         this._loader.addEventListener(CustomLoaderEvent.onError,this._errorListener);
         this._loader.load(list,LoadingSpriteType.NONE);
      }
      
      private function finish() : void
      {
         var _loc1_:Object = this._content;
         this._content = null;
         this.clearLoader(false);
         ProgressFullSprite.close();
         this.succeed(_loc1_);
      }
      
      private function onError(param1:String) : void
      {
         var _loc2_:Object = this._content;
         this._content = null;
         this.clearLoader(true);
         _loc2_[BattleContentUtil.PN_OUTER_BATTLE_INTERRUPTED] = true;
         _loc2_[BattleContentUtil.PN_OUTER_BATTLE_REASON] = "unavailable";
         _loc2_[BattleContentUtil.PN_ERROR_MSG] = "战斗结算资源加载失败：" + param1;
         this.fail(_loc2_);
      }
      
      private function clearLoader(param1:Boolean) : void
      {
         if(this._loader != null)
         {
            this._loader.removeEventListener(CustomLoaderEvent.onLoadCompleted,this._completeListener);
            this._loader.removeEventListener(CustomLoaderEvent.onError,this._errorListener);
            if(param1)
            {
               this._loader.cancel();
            }
            this._loader = null;
         }
         this._completeListener = null;
         this._errorListener = null;
      }
      
      override public function cancel() : void
      {
         this.clearLoader(true);
         this._content = null;
         super.cancel();
      }
   }
}

