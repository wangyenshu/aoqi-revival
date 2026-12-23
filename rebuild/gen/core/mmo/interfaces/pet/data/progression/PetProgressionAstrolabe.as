// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.astrolabe.IAstrolabeService;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.PetAstrolabe;
   
   public class PetProgressionAstrolabe extends PetProgression
   {
      
      private var _sequence:String = "";
      
      private var _astrolabe:PetAstrolabe = null;
      
      public function PetProgressionAstrolabe(param1:int)
      {
         super(param1);
      }
      
      public function clone() : PetProgressionAstrolabe
      {
         var _loc1_:PetProgressionAstrolabe = new PetProgressionAstrolabe(raceId);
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
      
      public function get astrolabe() : PetAstrolabe
      {
         if(this.effective && this._astrolabe == null)
         {
            this._astrolabe = new PetAstrolabe(this._sequence);
         }
         return this._astrolabe;
      }
      
      override protected function runBattleProperty() : IBattlePropertySource
      {
         var _loc1_:IAstrolabeService = ServiceContainer.getService(IAstrolabeService);
         return _loc1_.getBattleProperty(this.astrolabe);
      }
      
      override protected function runBattlePower() : int
      {
         return this.astrolabe.getCurrentBattlePower();
      }
      
      override protected function runBattlePowerMax() : int
      {
         if(!this.effective)
         {
            return 0;
         }
         return this.astrolabe.getMaxBattlePower();
      }
      
      override protected function dirt() : void
      {
         super.dirt();
         this._astrolabe = null;
      }
   }
}

