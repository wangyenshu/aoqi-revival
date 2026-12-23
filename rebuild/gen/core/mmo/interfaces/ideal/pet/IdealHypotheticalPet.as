// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.ideal.pet
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.ideal.pet.terms.HypoPetTermAstrolabe;
   import mmo.interfaces.ideal.pet.terms.HypoPetTermBadge;
   import mmo.interfaces.ideal.pet.terms.HypoPetTermEquipment;
   import mmo.interfaces.ideal.pet.terms.HypoPetTermGifted;
   import mmo.interfaces.ideal.pet.terms.HypoPetTermLegendStone;
   import mmo.interfaces.ideal.pet.terms.HypoPetTermLevel;
   import mmo.interfaces.ideal.pet.terms.HypoPetTermProficient;
   import mmo.interfaces.ideal.pet.terms.HypoPetTermSacredEquipment;
   import mmo.interfaces.ideal.pet.terms.HypoPetTermStargod;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBuild;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   
   public class IdealHypotheticalPet
   {
      
      private var _raceId:int;
      
      private var _level:HypoPetTermLevel = new HypoPetTermLevel();
      
      private var _gifted:HypoPetTermGifted = new HypoPetTermGifted();
      
      private var _stargod:HypoPetTermStargod = new HypoPetTermStargod();
      
      private var _equipment:HypoPetTermEquipment = new HypoPetTermEquipment();
      
      private var _legendStone:HypoPetTermLegendStone = new HypoPetTermLegendStone();
      
      private var _badge:HypoPetTermBadge = new HypoPetTermBadge();
      
      private var _astrolabe:HypoPetTermAstrolabe = new HypoPetTermAstrolabe();
      
      private var _sacredEquipment:HypoPetTermSacredEquipment = new HypoPetTermSacredEquipment();
      
      private var _allTerms:Array = [];
      
      private var _dictData:PetDictionaryDataItem = null;
      
      private var _petBuild:PetBuild;
      
      public function IdealHypotheticalPet(param1:int)
      {
         super();
         this._raceId = param1;
         this.fillOutdated();
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get level() : HypoPetTermLevel
      {
         return this._level;
      }
      
      public function get gifted() : HypoPetTermGifted
      {
         return this._gifted;
      }
      
      public function get stargod() : HypoPetTermStargod
      {
         return this._stargod;
      }
      
      public function get equipment() : HypoPetTermEquipment
      {
         return this._equipment;
      }
      
      public function get legendStone() : HypoPetTermLegendStone
      {
         return this._legendStone;
      }
      
      public function get badge() : HypoPetTermBadge
      {
         return this._badge;
      }
      
      public function get astrolabe() : HypoPetTermAstrolabe
      {
         return this._astrolabe;
      }
      
      public function get sacredEquipment() : HypoPetTermSacredEquipment
      {
         return this._sacredEquipment;
      }
      
      public function get petBuild() : PetBuild
      {
         this.checkBd();
         return this._petBuild;
      }
      
      public function addTerm(param1:IdealPetEraTemplate, param2:String) : void
      {
         switch(param1.era)
         {
            case IdealPetEraDefine.LEVEL:
               this.checkAndPush(this._level.init(param1,param2));
               break;
            case IdealPetEraDefine.GIFTED:
               this.checkAndPush(this._gifted.init(param1,param2));
               break;
            case IdealPetEraDefine.STARGOD:
               this.checkAndPush(this._stargod.init(param1,param2));
               this._stargod.setMaxLevel(this.dictData.stargodSlotMaxLevel);
               this._stargod.setChangeable(this.dictData.isQiYuan());
               break;
            case IdealPetEraDefine.STARGOD_CHANGEABLE:
               this.checkAndPush(this._stargod.termChangeable.init(param1,param2));
               break;
            case IdealPetEraDefine.EQUIPMENT:
               this.checkAndPush(this._equipment.init(param1,param2));
               break;
            case IdealPetEraDefine.LEGEND_STONE:
               this.checkAndPush(this._legendStone.init(param1,param2));
               break;
            case IdealPetEraDefine.BADGE:
               this.checkAndPush(this._badge.init(param1,param2));
               break;
            case IdealPetEraDefine.ASTROLABE:
               this.checkAndPush(this._astrolabe.init(param1,param2));
               break;
            case IdealPetEraDefine.SACRED_EQUIPMENT:
               this.checkAndPush(this._sacredEquipment.init(param1,param2));
         }
      }
      
      public function fixDefault(param1:String, param2:String) : void
      {
         if(this._allTerms.indexOf(this._level) == -1)
         {
            this.checkAndPush(this._level.init(IdealPetEraTemplate.LEVEL,param1));
         }
         if(this._allTerms.indexOf(this._gifted) == -1)
         {
            this.checkAndPush(this._gifted.init(IdealPetEraTemplate.GIFTED_CHAOFANRUSHENG,param2));
         }
      }
      
      private function checkAndPush(param1:IIdealPetTerm) : void
      {
         if(param1.effective && this._allTerms.indexOf(param1) == -1)
         {
            this._allTerms.push(param1);
         }
      }
      
      private function fillOutdated() : void
      {
         if(!this.dictData.isLegend())
         {
            this._allTerms.push(new HypoPetTermProficient());
         }
      }
      
      public function get dictData() : PetDictionaryDataItem
      {
         if(this._dictData == null)
         {
            this._dictData = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(this._raceId);
         }
         return this._dictData;
      }
      
      private function get allEffectiveTerms() : Array
      {
         return this._allTerms;
      }
      
      private function checkBd() : void
      {
         if(this._petBuild == null)
         {
            this._petBuild = PetBuild.parseInfo(this.toCommonObject());
         }
      }
      
      private function toCommonObject() : Object
      {
         var obj:Object = null;
         obj = {};
         this.allEffectiveTerms.forEach(function(param1:IIdealPetTerm, ... rest):void
         {
            param1.fillObject(obj);
         });
         obj["r"] = this._raceId;
         obj["fr"] = this._raceId;
         obj["n"] = this.dictData.orgName;
         obj["g"] = this.dictData.sex + 1;
         return obj;
      }
      
      public function toFormationPetInfoObject() : Object
      {
         var _loc1_:Object = this.toCommonObject();
         _loc1_["gender"] = this.dictData.sex + 1;
         _loc1_["build"] = true;
         return _loc1_;
      }
   }
}

