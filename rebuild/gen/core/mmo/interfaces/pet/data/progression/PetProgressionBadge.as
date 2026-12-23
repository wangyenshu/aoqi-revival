// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetBadge;
   import mmo.interfaces.petbadge.IPetBadgeService;
   
   public class PetProgressionBadge extends PetProgression
   {
      
      private var _sequence:String = "";
      
      private var _badge:PetBadge = null;
      
      public function PetProgressionBadge(param1:int)
      {
         super(param1);
      }
      
      public function clone() : PetProgressionBadge
      {
         var _loc1_:PetProgressionBadge = new PetProgressionBadge(raceId);
         _loc1_._sequence = this._sequence;
         return _loc1_;
      }
      
      override public function get effective() : Boolean
      {
         return !StringUtil.isNullOrEmpty(this._sequence);
      }
      
      public function setSeq(param1:String) : Boolean
      {
         if(Boolean(param1) && this._sequence != param1)
         {
            this._sequence = param1;
            this.dirt();
            return true;
         }
         return false;
      }
      
      public function get sequence() : String
      {
         return this._sequence;
      }
      
      public function get badge() : PetBadge
      {
         if(this.effective && this._badge == null)
         {
            this._badge = PetBadge.parseDefineStr(this._sequence);
         }
         return this._badge;
      }
      
      override protected function runBattleProperty() : IBattlePropertySource
      {
         var _loc1_:IPetBadgeService = ServiceContainer.getService(IPetBadgeService);
         return _loc1_.getBattleProperty(this.badge);
      }
      
      override protected function runBattlePower() : int
      {
         var _loc1_:IPetBadgeService = ServiceContainer.getService(IPetBadgeService);
         return _loc1_.getBattlePower(this.badge);
      }
      
      override protected function runBattlePowerMax() : int
      {
         if(!this.effective)
         {
            return 0;
         }
         var _loc1_:IPetBadgeService = ServiceContainer.getService(IPetBadgeService);
         return _loc1_.getMaxBattlePower(this.badge);
      }
      
      override protected function dirt() : void
      {
         super.dirt();
         this._badge = null;
      }
   }
}

