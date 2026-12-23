// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDataItem;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class PetProgressionLevel extends PetProgression
   {
      
      private var _level:int;
      
      public function PetProgressionLevel(param1:int)
      {
         super(param1);
      }
      
      public function clone() : PetProgressionLevel
      {
         var _loc1_:PetProgressionLevel = new PetProgressionLevel(raceId);
         _loc1_._level = this._level;
         return _loc1_;
      }
      
      public function setLevel(param1:int) : Boolean
      {
         if(this._level != param1)
         {
            this._level = param1;
            dirt();
            return true;
         }
         return false;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      override protected function runBattlePower() : int
      {
         var _loc1_:PetDataItem = IPetDataService(ServiceContainer.getService(IPetDataService)).getPetDataItemByRaceId(raceId);
         return this.level * _loc1_.basicZhanDouLi / 200;
      }
      
      override protected function runBattlePowerMax() : int
      {
         var _loc1_:PetDataItem = IPetDataService(ServiceContainer.getService(IPetDataService)).getPetDataItemByRaceId(raceId);
         var _loc2_:PetDictionaryDataItem = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(raceId);
         return _loc2_.maxLevel * _loc1_.basicZhanDouLi / 200;
      }
   }
}

