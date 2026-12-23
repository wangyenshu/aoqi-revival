// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import com.adobe.utils.StringUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.pet.data.CarriedPetBriefInfo;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetBuild;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.data.SummonedPetBriefInfo;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.interfaces.relation.IRelationEffect;
   import mmo.interfaces.relation.IRelationService;
   
   public class FormationPetInfo
   {
      
      public static const AUTO_FORMATION_DRAGON_POWER_LIMIT:int = 2;
      
      public var id:int;
      
      public var name:String;
      
      public var raceId:int;
      
      public var faceId:int;
      
      public var starGodPower:int;
      
      public var ultSkill:int;
      
      public var heroSkill:int;
      
      public var psychicsSkill:int;
      
      public var transformSkill:int;
      
      public var summonedPetId:int = -1;
      
      public var summonedPetFormationPetInfo:FormationPetInfo;
      
      private var _summonedPetList:Array;
      
      public var summonerId:int = -1;
      
      public var summonerRaceId:int = -1;
      
      private var _carriedId:int = -1;
      
      private var _carriedFormationPetInfo:FormationPetInfo;
      
      private var _carriedPetList:Array = [];
      
      private var _carrierIdList:Array = [];
      
      public var isBorrowedPet:Boolean = false;
      
      public var isRentPet:Boolean = false;
      
      public var gender:int;
      
      private var _petBuild:PetBuild = null;
      
      private var _petBuildDepends:Boolean = false;
      
      private var _battlePower:int;
      
      private var _curHp:Number = -1;
      
      private var _maxHp:Number = -1;
      
      private var _speed:int;
      
      private var _ownership:int = 0;
      
      private var _relationEffect:IRelationEffect;
      
      public var customName:String = "ABC";
      
      public function FormationPetInfo()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : FormationPetInfo
      {
         var _loc3_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc2_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         if(param1.r != null)
         {
            _loc3_ = int(param1.r);
         }
         if(param1.fr != null)
         {
            _loc3_ = int(param1.fr);
         }
         if(_loc3_ > 0)
         {
            _loc7_ = _loc2_.getDataItemByRaceId(_loc3_).heroSkillNo;
            if(param1.hs == null || param1.hs == 0)
            {
               param1.hs = _loc7_;
            }
            _loc8_ = _loc2_.getDataItemByRaceId(_loc3_).psychicsSkillNo;
            if(param1.pcs == null || param1.pcs == 0)
            {
               param1.pcs = _loc8_;
            }
            _loc9_ = _loc2_.getDataItemByRaceId(_loc3_).transformSkillNo;
            if(param1.ts == null || param1.ts == 0)
            {
               param1.ts = _loc9_;
            }
         }
         var _loc4_:FormationPetInfo = null;
         if(param1.sppl != null)
         {
            _loc4_ = parseInfo(param1.sppl);
         }
         var _loc5_:FormationPetInfo = new FormationPetInfo();
         _loc5_.id = param1.id;
         _loc5_.name = param1.n;
         _loc5_.raceId = param1.r;
         _loc5_.faceId = param1.fr;
         if(_loc5_.raceId <= 0)
         {
            _loc5_.raceId = _loc5_.faceId;
         }
         if(param1.chp != null)
         {
            _loc5_._curHp = param1.chp;
         }
         if(param1.mhp != null)
         {
            _loc5_._maxHp = param1.mhp;
         }
         _loc5_.starGodPower = param1.sgp;
         _loc5_.ultSkill = param1.us;
         _loc5_._battlePower = param1.zdl;
         _loc5_.heroSkill = param1.hs;
         _loc5_.summonedPetId = param1.sepi;
         _loc5_.summonedPetFormationPetInfo = _loc4_;
         _loc5_.summonerId = param1.srpi;
         _loc5_.summonerRaceId = -1;
         _loc5_.psychicsSkill = param1.pcs;
         _loc5_.transformSkill = param1.ts;
         _loc5_.gender = param1.gender;
         if(param1.speed != null)
         {
            _loc5_._speed = parseInt(param1.speed);
         }
         else if(param1.s != null)
         {
            _loc5_._speed = parseInt(param1.s);
         }
         var _loc6_:FormationPetInfo = null;
         if(param1.cppl != null)
         {
            if(param1.cppl is FormationPetInfo)
            {
               _loc6_ = param1.cppl;
            }
            else
            {
               _loc6_ = petBriefInfo2FormationPetInfo(PetBriefInfo.parseInfo(param1.cppl));
            }
         }
         _loc5_._carriedPetList = [];
         _loc5_._carriedFormationPetInfo = _loc6_;
         if(param1.hasOwnProperty("cepi"))
         {
            _loc5_._carriedId = param1.cepi;
         }
         else
         {
            _loc5_._carriedId = _loc6_ == null ? -1 : _loc6_.id;
         }
         _loc5_._carrierIdList = param1.crpis != null ? param1.crpis : [];
         _loc5_._ownership = param1.ownership != null ? int(param1.ownership) : 0;
         _loc5_._relationEffect = param1.relationEffect != null ? param1.relationEffect : null;
         _loc5_.customName = param1.customName != null ? param1.customName : null;
         _loc5_._petBuild = PetBuild.parseInfo(param1);
         if(param1.hasOwnProperty("build") && Boolean(param1["build"]))
         {
            _loc5_._petBuildDepends = true;
         }
         return _loc5_;
      }
      
      public static function petBriefInfo2FormationPetInfo(param1:PetBriefInfo) : FormationPetInfo
      {
         if(param1 == null)
         {
            return null;
         }
         var _loc2_:int = param1.summonedId;
         if(param1.summonedPetBriefInfo != null)
         {
            _loc2_ = param1.summonedPetBriefInfo.id;
         }
         var _loc3_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc4_:PetDictionaryDataItem = _loc3_.getDataItemByRaceId(param1.raceId);
         if(_loc4_ == null)
         {
            throw new Error("Can not find dictionary of race id: " + param1.raceId);
         }
         var _loc5_:FormationPetInfo = new FormationPetInfo();
         _loc5_._petBuild = param1.petBuild;
         _loc5_.id = param1.id;
         _loc5_.name = param1.name;
         _loc5_.raceId = param1.raceId;
         _loc5_.faceId = param1.faceId;
         _loc5_._curHp = param1.curHp;
         _loc5_._maxHp = -1;
         _loc5_.starGodPower = param1.starGodPower;
         _loc5_.ultSkill = param1.ultSkill;
         _loc5_._battlePower = param1.battlePower;
         _loc5_.heroSkill = _loc4_.heroSkillNo;
         _loc5_.summonedPetId = _loc2_;
         _loc5_.summonedPetFormationPetInfo = petBriefInfo2FormationPetInfo(param1.summonedPetBriefInfo);
         _loc5_.summonerId = param1.summonerId;
         _loc5_.summonerRaceId = param1.summonerRaceId;
         _loc5_.psychicsSkill = param1.psychicsSkill;
         _loc5_.transformSkill = _loc4_.transformSkillNo;
         _loc5_.gender = param1.gender;
         _loc5_.speed = param1.speed;
         _loc5_._summonedPetList = param1.summonedPetList;
         _loc5_.isRentPet = param1.isRentPet;
         _loc5_._carrierIdList = param1.carrierIdList;
         _loc5_._carriedId = param1.carriedId;
         if(Boolean(param1.carriedPetBriefInfo))
         {
            _loc5_._carriedId = param1.carriedPetBriefInfo.id;
            _loc5_._carriedFormationPetInfo = petBriefInfo2FormationPetInfo(param1.carriedPetBriefInfo);
         }
         _loc5_._carriedPetList = param1.carriedPetList;
         _loc5_._ownership = param1.ownership;
         _loc5_._relationEffect = param1.relationEffect;
         _loc5_.customName = param1.customName;
         return _loc5_;
      }
      
      public static function getFormationPetInfoDetailTip(param1:FormationPetInfo, param2:Boolean = true, param3:int = -1) : String
      {
         var _loc10_:IRelationService = null;
         var _loc4_:String = "";
         if(param1 == null)
         {
            return _loc4_;
         }
         var _loc5_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService;
         var _loc6_:IPetCollection = ServiceContainer.getService(IPetCollection) as IPetCollection;
         var _loc7_:PetDictionaryDataItem = _loc5_.getDataItemByRaceId(param1.raceId);
         var _loc8_:String = _loc7_.secondaryJob > 0 ? _loc7_.JobESecondary.nameS : "";
         _loc4_ = "职业：" + _loc7_.jobDesc + (StringUtil.isNullOrEmpty(_loc8_) ? "" : "[" + _loc8_ + "]") + "\n属性：" + _loc7_.att1Desc;
         if(param3 > 10000 || param3 > 0 && param3 != _loc7_.attribute1)
         {
            _loc4_ += "\n转换后属性：" + PetDictionaryDataItem.attributeMap[param3 % 10000];
         }
         if(param1._curHp < 0)
         {
            _loc4_ = _loc4_.concat("\n生命：" + param1.maxHp);
         }
         else if(param1.curHp >= 0 && param1.maxHp > 0)
         {
            _loc4_ = _loc4_.concat("\n生命：" + param1.curHp + "/" + param1.maxHp);
         }
         if(param1.speed > 0)
         {
            _loc4_ += "\n速度：" + param1.speed;
         }
         var _loc9_:Number = param1.battlePower;
         if(_loc9_ > 0)
         {
            _loc4_ = _loc4_.concat("\n战斗力：" + int(_loc9_));
         }
         _loc4_ = _loc4_.concat("\n极限战斗力：" + _loc6_.getMaxZDL(_loc7_));
         _loc4_ = _loc4_.concat("\n天赋：" + param1.petBuild.pro_gifted.gift.desc);
         if(param1._relationEffect != null)
         {
            _loc4_ += "\n羁绊加成：" + param1._relationEffect.clientInfo;
         }
         else if(param1._ownership == 1)
         {
            _loc10_ = ServiceContainer.getService(IRelationService);
            param1._relationEffect = _loc10_.getRelationEffect(param1.raceId);
            if(param1._relationEffect != null)
            {
               _loc4_ += "\n羁绊加成：" + param1._relationEffect.clientInfo;
            }
         }
         return _loc4_;
      }
      
      public function get petBuild() : PetBuild
      {
         return this._petBuild;
      }
      
      public function get summonedPetList() : Array
      {
         return this._summonedPetList == null ? [] : this._summonedPetList.concat();
      }
      
      public function isSummoner() : Boolean
      {
         return this.summonedPetFormationPetInfo != null;
      }
      
      public function get ownership() : int
      {
         return this._ownership;
      }
      
      public function isOwnedByPlayer() : Boolean
      {
         return this.ownership == 1;
      }
      
      public function toCacheObj() : Object
      {
         var _loc1_:Object = this._petBuild.toObject();
         _loc1_.id = this.id;
         _loc1_.n = this.name;
         _loc1_.r = this.raceId;
         _loc1_.fr = this.faceId;
         _loc1_.chp = this._curHp;
         _loc1_.mhp = this._maxHp;
         _loc1_.sgp = this.starGodPower;
         _loc1_.us = this.ultSkill;
         _loc1_.zdl = this.battlePower;
         _loc1_.hs = this.heroSkill;
         _loc1_.sepi = this.summonedPetId;
         _loc1_.sppl = null;
         _loc1_.srpi = this.summonerId;
         _loc1_.srri = -1;
         _loc1_.pcs = this.psychicsSkill;
         _loc1_.gender = this.gender;
         _loc1_.s = this.speed;
         _loc1_.cepi = this.carriedId;
         _loc1_.cppl = null;
         _loc1_.crpis = this.carrierIdList;
         _loc1_.acps = this.carriedPetList;
         _loc1_.ownership = this._ownership;
         _loc1_.relationEffect = this._relationEffect;
         _loc1_.build = this._petBuildDepends;
         return _loc1_;
      }
      
      public function isSummonedPet() : Boolean
      {
         return this.summonerId > 0;
      }
      
      public function hasDragonPower() : Boolean
      {
         var _loc1_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService);
         var _loc2_:PetDictionaryDataItem = _loc1_.getDataItemByRaceId(this.raceId);
         return _loc2_ != null && _loc2_.findSkillEntry("龙尊权能");
      }
      
      public function battlePower_summonedPet() : int
      {
         var _loc2_:IPetDataService = null;
         var _loc3_:Number = NaN;
         var _loc1_:Number = this.battlePower;
         if(this.summonedPetFormationPetInfo != null)
         {
            _loc2_ = ServiceContainer.getService(IPetDataService);
            _loc3_ = _loc2_.getSummonedPetPowerCoeff(this.raceId,this.summonedPetFormationPetInfo.raceId);
            _loc1_ += this.summonedPetFormationPetInfo.battlePower * _loc3_;
         }
         return int(_loc1_);
      }
      
      public function getSummonedPetBriefInfoByRaceId(param1:int) : SummonedPetBriefInfo
      {
         if(this._summonedPetList == null)
         {
            return null;
         }
         var _loc2_:int = 0;
         while(_loc2_ < this._summonedPetList.length)
         {
            if(this._summonedPetList[_loc2_].raceId == param1)
            {
               return this._summonedPetList[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getCarriedPetBriefInfoByRaceId(param1:int) : CarriedPetBriefInfo
      {
         var _loc2_:int = 0;
         while(_loc2_ < this._carriedPetList.length)
         {
            if(this._carriedPetList[_loc2_].raceId == param1)
            {
               return this._carriedPetList[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getCarriedPetBriefInfoById(param1:int) : CarriedPetBriefInfo
      {
         var _loc2_:int = 0;
         while(_loc2_ < this._carriedPetList.length)
         {
            if(this._carriedPetList[_loc2_].id == param1)
            {
               return this._carriedPetList[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function get carriedId() : int
      {
         return this._carriedId;
      }
      
      public function set carriedId(param1:int) : void
      {
         this._carriedId = param1;
      }
      
      public function get carriedFormationPetInfo() : FormationPetInfo
      {
         return this._carriedFormationPetInfo;
      }
      
      public function set carriedFormationPetInfo(param1:FormationPetInfo) : void
      {
         this._carriedFormationPetInfo = param1;
      }
      
      public function addCarriedPet(param1:CarriedPetBriefInfo) : void
      {
         this._carriedPetList.push(param1);
      }
      
      public function get carriedPetList() : Array
      {
         return this._carriedPetList.concat();
      }
      
      private function get carrierIdList() : Array
      {
         return this._carrierIdList.concat();
      }
      
      public function hasCarriedPet() : Boolean
      {
         return this.carriedFormationPetInfo != null;
      }
      
      public function get guardStoneId() : int
      {
         return 0;
      }
      
      public function get level() : int
      {
         return this._petBuild.pro_level.level;
      }
      
      public function dependsOnBuild() : FormationPetInfo
      {
         this._petBuildDepends = true;
         return this;
      }
      
      private function get petBuildDepends() : Boolean
      {
         return this._petBuildDepends;
      }
      
      public function set battlePower(param1:int) : void
      {
         this._battlePower = param1;
      }
      
      public function get battlePower() : int
      {
         return this.petBuildDepends ? this._petBuild.battlePower : this._battlePower;
      }
      
      public function set maxHp(param1:Number) : void
      {
         this._maxHp = param1;
      }
      
      public function get maxHp() : Number
      {
         return this._maxHp < 0 ? this._petBuild.battleProperty.maxHP : this._maxHp;
      }
      
      public function set curHp(param1:Number) : void
      {
         this._curHp = param1;
      }
      
      public function get curHp() : Number
      {
         return this._curHp < 0 ? this.maxHp : this._curHp;
      }
      
      public function set speed(param1:int) : void
      {
         this._speed = param1;
      }
      
      public function get speed() : int
      {
         return this.petBuildDepends ? this._petBuild.battleProperty.speed : this._speed;
      }
   }
}

