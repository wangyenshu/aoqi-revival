// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class PetProgressionProficient extends PetProgression
   {
      
      private var _sequence:String = "";
      
      private var _petLevel:int = 0;
      
      public function PetProgressionProficient(param1:int)
      {
         super(param1);
      }
      
      public function clone() : PetProgressionProficient
      {
         var _loc1_:PetProgressionProficient = new PetProgressionProficient(raceId);
         _loc1_._sequence = this._sequence;
         _loc1_._petLevel = this._petLevel;
         return _loc1_;
      }
      
      public function setSeq(param1:String) : Boolean
      {
         if(Boolean(param1) && this._sequence != param1)
         {
            this._sequence = param1;
            dirt();
            return true;
         }
         return false;
      }
      
      public function setLevel(param1:int) : Boolean
      {
         if(this._petLevel != param1)
         {
            this._petLevel = param1;
            dirt();
            return true;
         }
         return false;
      }
      
      public function get sequence() : String
      {
         return this._sequence;
      }
      
      public function get id() : int
      {
         return this._sequence == "" ? 0 : int(parseInt(this._sequence.split(":")[0]));
      }
      
      public function get level() : int
      {
         return this._sequence == "" ? 0 : int(parseInt(this._sequence.split(":")[1]));
      }
      
      override protected function runBattleProperty() : IBattlePropertySource
      {
         return super.runBattleProperty();
      }
      
      override protected function runBattlePower() : int
      {
         var _loc1_:PetDictionaryDataItem = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(raceId);
         return this._petLevel / _loc1_.maxLevel * 40 * this.level;
      }
      
      override protected function runBattlePowerMax() : int
      {
         var _loc1_:PetDictionaryDataItem = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(raceId);
         return _loc1_.isLegend() ? 0 : 400;
      }
   }
}

