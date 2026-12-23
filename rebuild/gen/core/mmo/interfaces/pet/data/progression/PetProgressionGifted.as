// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.data.PetGift;
   
   public class PetProgressionGifted extends PetProgression
   {
      
      private var _sequence:String = "";
      
      private var _starsSeq:String = "";
      
      private var _level:int = 0;
      
      private var _petLevel:int = 0;
      
      private var _gift:PetGift = null;
      
      public function PetProgressionGifted(param1:int)
      {
         super(param1);
      }
      
      public function clone() : PetProgressionGifted
      {
         var _loc1_:PetProgressionGifted = new PetProgressionGifted(raceId);
         _loc1_._sequence = this._sequence;
         _loc1_._starsSeq = this._starsSeq;
         _loc1_._level = this._level;
         _loc1_._petLevel = this._petLevel;
         return _loc1_;
      }
      
      public function setSeq(param1:String, param2:String = "") : Boolean
      {
         var _loc3_:Boolean = false;
         if(Boolean(param1) && this._sequence != param1)
         {
            this._sequence = param1;
            _loc3_ ||= true;
         }
         if(Boolean(param2) && this._starsSeq != param2)
         {
            this._starsSeq = param2;
            _loc3_ ||= true;
         }
         _loc3_ && this.dirt();
         return _loc3_;
      }
      
      public function setLevel(param1:int) : Boolean
      {
         if(this._level != param1)
         {
            this._level = param1;
            this.dirt();
            return true;
         }
         return false;
      }
      
      public function setPetLevel(param1:int) : Boolean
      {
         if(this._petLevel != param1)
         {
            this._petLevel = param1;
            this.dirt();
            return true;
         }
         return false;
      }
      
      public function get sequence() : String
      {
         return this._sequence;
      }
      
      public function get starsSequence() : String
      {
         return this._starsSeq;
      }
      
      public function get level() : int
      {
         return this._level;
      }
      
      public function get gift() : PetGift
      {
         if(this._gift == null)
         {
            this._gift = new PetGift();
            if(!StringUtil.isNullOrEmpty(this._sequence))
            {
               this._gift.setStars(this._starsSeq).setByFinal(this._sequence).setLevel(this._level);
            }
         }
         return this._gift;
      }
      
      public function getUsefulValueSum() : int
      {
         var _loc1_:PetDictionaryDataItem = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(raceId);
         return this.gift.getCountingValues(_loc1_.jobE.attackType);
      }
      
      override protected function runBattleProperty() : IBattlePropertySource
      {
         return this.gift.battleProperty;
      }
      
      override protected function runBattlePower() : int
      {
         return this._petLevel * this.getUsefulValueSum() * 3 / 200;
      }
      
      override protected function runBattlePowerMax() : int
      {
         var _loc1_:PetDictionaryDataItem = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(raceId);
         var _loc2_:int = _loc1_.maxLevel;
         var _loc3_:int = _loc1_.isGodJob() ? 540 : 700;
         return _loc2_ * _loc3_ * 3 / 200;
      }
      
      override protected function dirt() : void
      {
         super.dirt();
         this._gift = null;
      }
   }
}

