// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.process
{
   import mmo.common.aoqi.reward.ActReward;
   
   public class ActRewardProcessCompensate extends ActRewardProcessBase
   {
      
      private var _compensation:Boolean;
      
      public function ActRewardProcessCompensate(param1:ActReward, param2:Boolean)
      {
         super(param1);
         this._compensation = param2;
      }
      
      override public function afterClaim(param1:Function, param2:Object = null) : void
      {
         var doNext:Function = param1;
         var params:Object = param2;
         var indeed:ActReward = _reward.possessedRewards[this._compensation ? 1 : 0];
         indeed.claimReward(function(param1:Object, param2:Function):void
         {
            showBonus(param2);
         },doNext);
      }
   }
}

