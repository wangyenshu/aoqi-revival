// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.battle.ComputableBattleProperty;
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   import mmo.interfaces.pet.data.progression.PetProgression;
   import mmo.interfaces.pet.data.progression.PetProgressionAstrolabe;
   import mmo.interfaces.pet.data.progression.PetProgressionBadge;
   import mmo.interfaces.pet.data.progression.PetProgressionEquipment;
   import mmo.interfaces.pet.data.progression.PetProgressionGifted;
   import mmo.interfaces.pet.data.progression.PetProgressionLevel;
   import mmo.interfaces.pet.data.progression.PetProgressionProficient;
   import mmo.interfaces.pet.data.progression.PetProgressionSacredEquipment;
   import mmo.interfaces.pet.data.progression.PetProgressionStargod;
   import mmo.interfaces.pet.data.progression.PetProgressionStone;
   
   public class PetBuild
   {
      
      private var _id:int;
      
      private var _name:String;
      
      private var _raceId:int;
      
      private var _faceId:int;
      
      private var _gender:int;
      
      private var _pro_level:PetProgressionLevel;
      
      private var _pro_gifted:PetProgressionGifted;
      
      private var _pro_stargod:PetProgressionStargod;
      
      private var _pro_proficient:PetProgressionProficient;
      
      private var _pro_equipment:PetProgressionEquipment;
      
      private var _pro_stone:PetProgressionStone;
      
      private var _pro_badge:PetProgressionBadge;
      
      private var _pro_astrolabe:PetProgressionAstrolabe;
      
      private var _pro_sacredEquipment:PetProgressionSacredEquipment;
      
      private var _allProgression:Array = [];
      
      private var _battleProp:ComputableBattleProperty = null;
      
      private var _battlePower:int = 0;
      
      private var _extremeBattlePower:int = 0;
      
      private var _petData:PetDataItem = null;
      
      private var _dictData:PetDictionaryDataItem = null;
      
      public function PetBuild()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : PetBuild
      {
         var _loc2_:PetBuild = new PetBuild();
         _loc2_._id = param1.id;
         _loc2_._name = param1.n;
         _loc2_._raceId = param1.r;
         _loc2_._faceId = param1.fr;
         _loc2_._gender = param1.g;
         _loc2_._pro_level = new PetProgressionLevel(_loc2_._raceId);
         _loc2_._pro_level.setLevel(param1.lv);
         _loc2_._pro_gifted = new PetProgressionGifted(_loc2_._raceId);
         _loc2_._pro_gifted.setSeq(param1.ip,param1.gps);
         _loc2_._pro_gifted.setLevel(param1.gt);
         _loc2_._pro_gifted.setPetLevel(param1.lv);
         _loc2_._pro_stargod = new PetProgressionStargod(_loc2_._raceId);
         _loc2_._pro_stargod.setSeq(param1.sgs);
         _loc2_._pro_proficient = new PetProgressionProficient(_loc2_._raceId);
         _loc2_._pro_proficient.setSeq(param1.cps);
         _loc2_._pro_proficient.setLevel(param1.lv);
         _loc2_._pro_equipment = new PetProgressionEquipment(_loc2_._raceId);
         _loc2_._pro_equipment.setSeq(param1.eps);
         _loc2_._pro_stone = new PetProgressionStone(_loc2_._raceId);
         _loc2_._pro_stone.setSeq(param1.lss);
         _loc2_._pro_badge = new PetProgressionBadge(_loc2_._raceId);
         _loc2_._pro_badge.setSeq(param1.badge);
         _loc2_._pro_astrolabe = new PetProgressionAstrolabe(_loc2_._raceId);
         _loc2_._pro_astrolabe.setSeq(param1.astrolabe);
         _loc2_._pro_sacredEquipment = new PetProgressionSacredEquipment(_loc2_._raceId);
         _loc2_._pro_sacredEquipment.setSeq(param1.shenjue);
         return _loc2_;
      }
      
      private static function select(param1:Object, param2:String, param3:*) : *
      {
         return param1.hasOwnProperty(param2) ? param1[param2] : param3;
      }
      
      public function clone() : PetBuild
      {
         var _loc1_:PetBuild = new PetBuild();
         _loc1_._id = this._id;
         _loc1_._name = this._name;
         _loc1_._raceId = this._raceId;
         _loc1_._faceId = this._faceId;
         _loc1_._gender = this._gender;
         _loc1_._pro_level = this._pro_level.clone();
         _loc1_._pro_gifted = this._pro_gifted.clone();
         _loc1_._pro_stargod = this._pro_stargod.clone();
         _loc1_._pro_proficient = this._pro_proficient.clone();
         _loc1_._pro_equipment = this._pro_equipment.clone();
         _loc1_._pro_stone = this._pro_stone.clone();
         _loc1_._pro_badge = this._pro_badge.clone();
         _loc1_._pro_astrolabe = this._pro_astrolabe.clone();
         _loc1_._pro_sacredEquipment = this._pro_sacredEquipment.clone();
         return _loc1_;
      }
      
      public function update(param1:Object) : PetBuild
      {
         var pet:Object = param1;
         var formerRace:int = this._raceId;
         this._id = select(pet,"id",this._id);
         this._name = select(pet,"n",this._name);
         this._raceId = select(pet,"r",this._raceId);
         this._faceId = select(pet,"fr",this._faceId);
         this._gender = select(pet,"g",this._gender);
         this.progressions.forEach(function(param1:PetProgression, ... rest):void
         {
            param1.setRace(_raceId);
         });
         if(this._raceId != formerRace)
         {
            this.raceChanged();
            this.anyChanged();
         }
         if(pet.hasOwnProperty("lv"))
         {
            this._pro_level.setLevel(pet.lv) && this.anyChanged();
            this._pro_gifted.setPetLevel(pet.lv) && this.anyChanged();
            this._pro_proficient.setLevel(pet.lv) && this.anyChanged();
         }
         this._pro_gifted.setSeq(pet.ip,pet.gps) && this.anyChanged();
         pet.hasOwnProperty("gt") && this._pro_gifted.setLevel(pet.gt) && this.anyChanged();
         this._pro_stargod.setSeq(pet.sgs) && this.anyChanged();
         this._pro_proficient.setSeq(pet.cps) && this.anyChanged();
         this._pro_equipment.setSeq(pet.eps) && this.anyChanged();
         this._pro_stone.setSeq(pet.lss) && this.anyChanged();
         this._pro_badge.setSeq(pet.badge) && this.anyChanged();
         this._pro_astrolabe.setSeq(pet.astrolabe) && this.anyChanged();
         this._pro_sacredEquipment.setSeq(pet.shenjue) && this.anyChanged();
         return this;
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function set id(param1:int) : void
      {
         this._id = param1;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get faceId() : int
      {
         return this._faceId;
      }
      
      public function get gender() : int
      {
         return this._gender;
      }
      
      public function get pro_level() : PetProgressionLevel
      {
         return this._pro_level;
      }
      
      public function get pro_gifted() : PetProgressionGifted
      {
         return this._pro_gifted;
      }
      
      public function get pro_stargod() : PetProgressionStargod
      {
         return this._pro_stargod;
      }
      
      public function get pro_proficient() : PetProgressionProficient
      {
         return this._pro_proficient;
      }
      
      public function get pro_equipment() : PetProgressionEquipment
      {
         return this._pro_equipment;
      }
      
      public function get pro_stone() : PetProgressionStone
      {
         return this._pro_stone;
      }
      
      public function get pro_badge() : PetProgressionBadge
      {
         return this._pro_badge;
      }
      
      public function get pro_astrolabe() : PetProgressionAstrolabe
      {
         return this._pro_astrolabe;
      }
      
      public function get pro_sacredEquipment() : PetProgressionSacredEquipment
      {
         return this._pro_sacredEquipment;
      }
      
      public function get progressions() : Array
      {
         return [this._pro_level,this._pro_gifted,this._pro_stargod,this._pro_proficient,this._pro_equipment,this._pro_stone,this._pro_badge,this._pro_astrolabe,this._pro_sacredEquipment].filter(function(param1:PetProgression, ... rest):Boolean
         {
            return Boolean(param1) && param1.effective;
         });
      }
      
      private function anyChanged() : void
      {
         this._battleProp = null;
         this._battlePower = 0;
      }
      
      private function raceChanged() : void
      {
         this._extremeBattlePower = 0;
         this._petData = null;
      }
      
      public function get battleProperty() : ComputableBattleProperty
      {
         var propSources:Array = null;
         if(this._battleProp == null)
         {
            this._battleProp = new ComputableBattleProperty();
            propSources = this.progressions.map(function(param1:PetProgression, ... rest):IBattlePropertySource
            {
               return param1.getBattleProperty();
            });
            propSources.push(this.petData.baseStatus.getBattleProperty());
            this._battleProp.reset(propSources,this._pro_level.level,this.petData.growthValue);
         }
         return this._battleProp;
      }
      
      public function get battlePower() : int
      {
         var coupleRelated:int = 0;
         if(this._battlePower == 0)
         {
            this.progressions.forEach(function(param1:PetProgression, ... rest):void
            {
               _battlePower += param1.getBattlePower();
            });
            this._battlePower -= this._pro_level.getBattlePower();
            this._battlePower -= this._pro_gifted.getBattlePower();
            coupleRelated = this._pro_level.level * (this.petData.basicZhanDouLi + this._pro_gifted.getUsefulValueSum() * 3) / 200;
            this._battlePower += coupleRelated;
         }
         return this._battlePower;
      }
      
      public function get extremeBattlePower() : int
      {
         if(this._extremeBattlePower == 0)
         {
            this.progressions.forEach(function(param1:PetProgression, ... rest):void
            {
               _extremeBattlePower += param1.getBattlePowerMax();
            });
         }
         return this._extremeBattlePower;
      }
      
      public function get petData() : PetDataItem
      {
         if(this._petData == null)
         {
            this._petData = IPetDataService(ServiceContainer.getService(IPetDataService)).getPetDataItemByRaceId(this._raceId);
         }
         return this._petData;
      }
      
      public function get dictData() : PetDictionaryDataItem
      {
         if(this._dictData == null)
         {
            this._dictData = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(this._raceId);
         }
         return this._dictData;
      }
      
      public function toObject() : Object
      {
         var _loc1_:Object = {};
         _loc1_.id = this.id;
         _loc1_.n = this.name;
         _loc1_.r = this.raceId;
         _loc1_.fr = this.faceId;
         _loc1_.g = this.gender;
         _loc1_.lv = this._pro_level.level;
         _loc1_.ip = this._pro_gifted.sequence;
         _loc1_.ss = this._pro_gifted.starsSequence;
         _loc1_.gt = this._pro_gifted.level;
         _loc1_.sgs = this._pro_stargod.sequence;
         _loc1_.cps = this._pro_proficient.sequence;
         _loc1_.eps = this._pro_equipment.sequence;
         _loc1_.lss = this._pro_stone.sequence;
         _loc1_.badge = this._pro_badge.sequence;
         _loc1_.astrolabe = this._pro_astrolabe.sequence;
         _loc1_.shenjue = this._pro_sacredEquipment.sequence;
         return _loc1_;
      }
   }
}

