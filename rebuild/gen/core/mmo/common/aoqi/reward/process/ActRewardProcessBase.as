// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.process
{
   import mmo.common.aoqi.reward.ActReward;
   import mmo.common.object.ObjectCommon;
   import mmo.play.dialog.InteractUtil;
   
   public class ActRewardProcessBase
   {
      
      protected var _reward:ActReward;
      
      protected var _changeSetId:int;
      
      protected var _extParams:Object = {};
      
      public function ActRewardProcessBase(param1:ActReward)
      {
         super();
         this._reward = param1;
      }
      
      public function claimReward(param1:Function, param2:Function) : void
      {
         var func:Function = param1;
         var finFunc:Function = param2;
         this.beforeClaim(function():void
         {
            doClaim(func,function(param1:Object = null):void
            {
               afterClaim(finFunc,param1);
            });
         });
      }
      
      public function beforeClaim(param1:Function) : void
      {
         this._reward.confirmClaim(param1);
      }
      
      public function doClaim(param1:Function, param2:Function) : void
      {
         this.setNewChangeSetId();
         InteractUtil.applyCallback(param1,[this.getReturningParams(),param2]);
      }
      
      public function afterClaim(param1:Function, param2:Object = null) : void
      {
         this.showBonus(param1);
      }
      
      public function setNewChangeSetId() : void
      {
         this._changeSetId = InteractUtil.interactHelper.getNewChangeSetId();
      }
      
      public function getReturningParams() : Object
      {
         return ObjectCommon.combine(this._extParams,{
            "ci":this._changeSetId,
            "bi":this._reward.serverIndex
         });
      }
      
      public function setExtParams(param1:Object) : void
      {
         this._extParams = param1;
      }
      
      protected function showBonus(param1:Function) : void
      {
         InteractUtil.interactHelper.showBonus(this._changeSetId,param1);
      }
   }
}

