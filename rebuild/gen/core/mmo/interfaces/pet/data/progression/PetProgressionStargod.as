// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetStarGod;
   import mmo.interfaces.stargod.IStarGodService;
   
   public class PetProgressionStargod extends PetProgression
   {
      
      private var _sequence:String = "";
      
      private var _petStargod:PetStarGod = null;
      
      public function PetProgressionStargod(param1:int)
      {
         super(param1);
      }
      
      public function clone() : PetProgressionStargod
      {
         var _loc1_:PetProgressionStargod = new PetProgressionStargod(raceId);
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
      
      public function get stargod() : PetStarGod
      {
         if(this._petStargod == null)
         {
            this._petStargod = new PetStarGod(this._sequence);
         }
         return this._petStargod;
      }
      
      override protected function runBattleProperty() : IBattlePropertySource
      {
         var _loc1_:IStarGodService = ServiceContainer.getService(IStarGodService);
         return _loc1_.getBattleProperty(this.stargod);
      }
      
      override protected function runBattlePower() : int
      {
         var _loc1_:IStarGodService = ServiceContainer.getService(IStarGodService);
         return _loc1_.getBattlePower(this.stargod);
      }
      
      override protected function runBattlePowerMax() : int
      {
         if(!this.effective)
         {
            return 0;
         }
         var _loc1_:IStarGodService = ServiceContainer.getService(IStarGodService);
         var _loc2_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc3_:int = _loc2_.getDataItemByRaceId(raceId).stargodSlotMaxLevel;
         var _loc4_:PetStarGod = new PetStarGod("51:" + _loc3_);
         var _loc5_:int = _loc1_.getBattlePower(_loc4_);
         return this.stargod.slots.length * _loc5_;
      }
      
      override protected function dirt() : void
      {
         super.dirt();
         this._petStargod = null;
      }
   }
}

