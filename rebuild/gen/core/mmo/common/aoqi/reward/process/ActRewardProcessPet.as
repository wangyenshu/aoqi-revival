// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.reward.process
{
   import mmo.common.aoqi.reward.ActReward;
   import mmo.common.aoqi.reward.pet.ActPetPrize;
   
   public class ActRewardProcessPet extends ActRewardProcessBase
   {
      
      protected var _petPrize:ActPetPrize;
      
      public function ActRewardProcessPet(param1:ActReward, param2:ActPetPrize)
      {
         super(param1);
         this._petPrize = param2;
      }
      
      override public function afterClaim(param1:Function, param2:Object = null) : void
      {
         if(this._petPrize.isSkin)
         {
            this._petPrize.applyOpen(param1);
         }
         else
         {
            showBonus(param1);
         }
      }
   }
}

