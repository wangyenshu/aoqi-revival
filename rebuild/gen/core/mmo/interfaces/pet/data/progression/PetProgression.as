// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import mmo.interfaces.pet.battle.BattlePropertySource;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   
   public class PetProgression implements IPetProgression
   {
      
      private var _raceId:int;
      
      protected var _battleProperty_C:IBattlePropertySource = null;
      
      protected var _battlePower_C:int = -1;
      
      protected var _battlePowerMax_S:int = -1;
      
      public function PetProgression(param1:int)
      {
         super();
         this._raceId = param1;
      }
      
      public function setRace(param1:int) : void
      {
         if(param1 != this._raceId)
         {
            this._raceId = param1;
            this._battleProperty_C = null;
            this._battlePower_C = -1;
            this._battlePowerMax_S = -1;
         }
      }
      
      protected function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get effective() : Boolean
      {
         return true;
      }
      
      public function getBattleProperty() : IBattlePropertySource
      {
         if(this._battleProperty_C == null)
         {
            this._battleProperty_C = this.effective ? this.runBattleProperty() : new BattlePropertySource();
         }
         return this._battleProperty_C;
      }
      
      public function getBattlePower() : int
      {
         if(this._battlePower_C < 0)
         {
            this._battlePower_C = this.effective ? this.runBattlePower() : 0;
         }
         return this._battlePower_C;
      }
      
      public function getBattlePowerMax() : int
      {
         if(this._battlePowerMax_S < 0)
         {
            this._battlePowerMax_S = this.effective ? this.runBattlePowerMax() : 0;
         }
         return this._battlePowerMax_S;
      }
      
      protected function runEffective() : Boolean
      {
         return true;
      }
      
      protected function runBattleProperty() : IBattlePropertySource
      {
         return new BattlePropertySource();
      }
      
      protected function runBattlePower() : int
      {
         return 0;
      }
      
      protected function runBattlePowerMax() : int
      {
         return 0;
      }
      
      protected function dirt() : void
      {
         this._battleProperty_C = null;
         this._battlePower_C = -1;
      }
   }
}

