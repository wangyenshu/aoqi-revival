// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.process
{
   import mmo.common.aoqi.reward.ActReward;
   import mmo.common.object.ObjectCommon;
   
   public class ActRewardProcessFusion extends ActRewardProcessBase
   {
      
      protected var _selection:int;
      
      public function ActRewardProcessFusion(param1:ActReward, param2:int)
      {
         super(param1);
         this._selection = param2;
      }
      
      override public function afterClaim(param1:Function, param2:Object = null) : void
      {
         var doNext:Function = param1;
         var params:Object = param2;
         (_reward.possessedRewards[this._selection] as ActReward).claimReward(function(param1:Object, param2:Function):void
         {
            showBonus(param2);
         },doNext);
      }
      
      override public function getReturningParams() : Object
      {
         return ObjectCommon.combine(_extParams,{
            "ci":_changeSetId,
            "bi":_reward.serverIndex,
            "ch":this._selection
         });
      }
   }
}

