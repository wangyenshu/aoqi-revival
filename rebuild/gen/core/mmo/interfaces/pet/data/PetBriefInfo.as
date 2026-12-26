// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
// REVIVAL: patched (tools/data/core-patches.json): the hp of a 精灵 at full health: the revival's server keeps 精灵 at full health and sends an hp above any 精灵's (its battle numbers are its own, not the client's), which is shown as the client's own maximum.
package mmo.interfaces.pet.data
{
   import com.adobe.utils.StringUtil;
   import flash.utils.Dictionary;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.equipment4pet.E4PSlotParser;
   import mmo.interfaces.pet.battle.ComputableBattleProperty;
   import mmo.interfaces.relation.IRelationEffect;
   
   public class PetBriefInfo
   {
      
      private var _petBuild:PetBuild;
      
      private var _customName:String;
      
      private var _isRentPet:Boolean;
      
      private var _ownership:int = 0;
      
      private var _relationEffect:IRelationEffect;
      
      private var _cultivateCnt:int;
      
      private var _place:int;
      
      private var _isElite:Boolean;
      
      private var _petCountItemString:String;
      
      private var _ultSkill:int;
      
      private var _curExp:int;
      
      private var _nextLevelExp:int;
      
      private var _curAccumulateExp:int;
      
      private var _curHp:Number;
      
      private var _hadOpenHigherGift:Boolean;
      
      private var _starGodPower:int;
      
      private var _starGodUnLockPack:int;
      
      private var _starGodUniquePack:Array;
      
      private var _hasAstrolabeBreakthrough:Boolean;
      
      private var _summonedPetBriefInfo:PetBriefInfo;
      
      private var _summonedId:int = -1;
      
      private var _summonedPetList:Array;
      
      private var _summonerId:int = -1;
      
      private var _summonerRaceId:int = -1;
      
      private var _carriedId:int = -1;
      
      private var _carriedPetBriefInfo:PetBriefInfo;
      
      private var _carriedPetList:Array;
      
      private var _carrierIdList:Array = [];
      
      private var _dictData:PetDictionaryDataItem = null;
      
      public function PetBriefInfo()
      {
         super();
      }
      
      public static function parseInfo(param1:Object) : PetBriefInfo
      {
         var info:Object = param1;
         var petBriefInfo:PetBriefInfo = new PetBriefInfo();
         petBriefInfo._petBuild = PetBuild.parseInfo(info);
         petBriefInfo._customName = StringUtil.isNullOrEmpty(info.customName) ? null : info.customName;
         petBriefInfo._curExp = info.ce;
         petBriefInfo._curAccumulateExp = info.cte;
         petBriefInfo._nextLevelExp = info.ne;
         petBriefInfo._curHp = info.chp;
         petBriefInfo._ultSkill = info.us;
         petBriefInfo._cultivateCnt = info.cc;
         petBriefInfo._starGodUnLockPack = info.sguln;
         petBriefInfo._starGodUniquePack = info.sgsp;
         petBriefInfo._starGodPower = info.sgp;
         petBriefInfo._isElite = info.pr == 2;
         petBriefInfo._place = info.p;
         petBriefInfo._petCountItemString = info.dec;
         petBriefInfo._summonedPetBriefInfo = info.sppl != null ? parseInfo(info.sppl) : null;
         petBriefInfo._summonedPetList = info.asps != null ? info.asps.map(function(param1:Object, ... rest):SummonedPetBriefInfo
         {
            return SummonedPetBriefInfo.parse(param1);
         }) : [];
         if(info.hasOwnProperty("sepi") && info.sepi != null)
         {
            petBriefInfo._summonedId = info.sepi;
         }
         else
         {
            petBriefInfo._summonedId = petBriefInfo._summonedPetBriefInfo != null ? petBriefInfo._summonedPetBriefInfo.id : -1;
         }
         petBriefInfo._summonerId = info.hasOwnProperty("srpi") ? int(info.srpi) : -1;
         petBriefInfo._summonerRaceId = info.hasOwnProperty("srri") ? int(info.srri) : -1;
         petBriefInfo._hadOpenHigherGift = info.hogp;
         petBriefInfo._isRentPet = Boolean(info.isRentPet) ? Boolean(info.isRentPet) : false;
         petBriefInfo._carriedPetBriefInfo = info.cppl != null ? parseInfo(info.cppl) : null;
         petBriefInfo._carriedPetList = info.acps != null ? info.acps.map(function(param1:Object, ... rest):CarriedPetBriefInfo
         {
            return CarriedPetBriefInfo.parse(param1);
         }) : [];
         if(info.hasOwnProperty("cepi") && info.cepi != null)
         {
            petBriefInfo._carriedId = info.cepi;
         }
         else
         {
            petBriefInfo._carriedId = petBriefInfo._carriedPetBriefInfo != null ? petBriefInfo._carriedPetBriefInfo.id : -1;
         }
         petBriefInfo._carrierIdList = info.hasOwnProperty("crpis") ? info.crpis : [];
         if(info.hasOwnProperty("astrolabebr") && !StringUtil.isNullOrEmpty(info.astrolabebr))
         {
            petBriefInfo._hasAstrolabeBreakthrough = info.astrolabebr;
         }
         petBriefInfo._ownership = info.hasOwnProperty("ownership") ? int(info.ownership) : 0;
         petBriefInfo._relationEffect = info.hasOwnProperty("relationEffect") ? info.relationEffect : null;
         return petBriefInfo;
      }
      
      public function parse(param1:Object) : void
      {
         var info:Object = param1;
         this._petBuild.update(info);
         this._customName = StringUtil.isNullOrEmpty(info.customName) ? null : info.customName;
         this._curExp = info.ce != null ? int(info.ce) : this._curExp;
         this._nextLevelExp = info.ne != null ? int(info.ne) : this._nextLevelExp;
         this._curAccumulateExp = info.cte != null ? int(info.cte) : this._curAccumulateExp;
         this._curHp = info.chp != null ? Number(info.chp) : this._curHp;
         this._ultSkill = info.us != null ? int(info.us) : this._ultSkill;
         this._cultivateCnt = info.cc != null ? int(info.cc) : this._cultivateCnt;
         this._starGodUnLockPack = info.sguln != null ? int(info.sguln) : this._starGodUnLockPack;
         this._starGodUniquePack = info.sgsp != null ? info.sgsp : this._starGodUniquePack;
         this._starGodPower = info.sgp != null ? int(info.sgp) : this._starGodPower;
         this._isElite = info.pr != null ? info.pr == 2 : this._isElite;
         this._place = info.p != null ? int(info.p) : this._place;
         this._petCountItemString = info.dec != null ? info.dec : this._petCountItemString;
         this._summonedPetBriefInfo = info.sppl != null ? (info.sppl is PetBriefInfo ? info.sppl : parseInfo(info.sppl)) : null;
         if(info.asps != null)
         {
            this._summonedPetList = info.asps.map(function(param1:Object, ... rest):SummonedPetBriefInfo
            {
               return SummonedPetBriefInfo.parse(param1);
            });
         }
         this._summonedId = this._summonedPetBriefInfo == null ? -1 : this._summonedPetBriefInfo.id;
         this._summonerId = info.srpi != null ? int(info.srpi) : this._summonerId;
         this._summonerRaceId = info.srri != null ? int(info.srri) : this._summonerRaceId;
         this._hadOpenHigherGift = info.hogp == null ? this._hadOpenHigherGift : Boolean(info.hogp);
         this._dictData = null;
         if(info.cppl != null)
         {
            if(info.cppl is PetBriefInfo)
            {
               this._carriedPetBriefInfo = info.cppl;
            }
            else if(this._carriedPetBriefInfo == null)
            {
               this._carriedPetBriefInfo = parseInfo(info.cppl);
            }
            else if(info.cppl.id == this._carriedPetBriefInfo.id)
            {
               this._carriedPetBriefInfo.parse(info.cppl);
            }
            else
            {
               this._carriedPetBriefInfo = parseInfo(info.cppl);
            }
         }
         else
         {
            this._carriedPetBriefInfo = null;
         }
         if(info.acps != null)
         {
            this._carriedPetList = info.acps.map(function(param1:Object, ... rest):CarriedPetBriefInfo
            {
               return CarriedPetBriefInfo.parse(param1);
            });
         }
         this._carriedId = this._carriedPetBriefInfo == null ? -1 : this._carriedPetBriefInfo.id;
         this._carrierIdList = info.crpis != null ? info.crpis : this._carrierIdList;
         if(info.hasOwnProperty("astrolabebr") && !StringUtil.isNullOrEmpty(info.astrolabebr))
         {
            this._hasAstrolabeBreakthrough = info.astrolabebr;
         }
         this._ownership = info.hasOwnProperty("ownership") ? int(info.ownership) : 0;
         this._relationEffect = info.hasOwnProperty("relationEffect") ? info._relationEffect : null;
         this._starGodUniquePack = info.sgsp;
      }
      
      public function toString() : String
      {
         return "";
      }
      
      public function get petBuild() : PetBuild
      {
         return this._petBuild;
      }
      
      public function get battleProperty() : ComputableBattleProperty
      {
         return this._petBuild.battleProperty;
      }
      
      public function get id() : int
      {
         return this._petBuild.id;
      }
      
      public function get faceId() : int
      {
         return this._petBuild.faceId;
      }
      
      public function get name() : String
      {
         return this._petBuild.name;
      }
      
      public function get nameAuto() : String
      {
         if(this._customName != null)
         {
            return this._customName;
         }
         return this.name;
      }
      
      public function get customName() : String
      {
         return this._customName;
      }
      
      public function get raceId() : int
      {
         return this._petBuild.raceId;
      }
      
      public function get gender() : int
      {
         return this._petBuild.gender;
      }
      
      public function get level() : int
      {
         return this._petBuild.pro_level.level;
      }
      
      public function get curExp() : int
      {
         return this._curExp;
      }
      
      public function get nextLevelExp() : int
      {
         return this._nextLevelExp;
      }
      
      public function get curAccumulateExp() : int
      {
         return this._curAccumulateExp;
      }
      
      public function get curHp() : Number
      {
         // REVIVAL: the server keeps every 精灵 at full health and says so with an hp above any
         // 精灵's (its own numbers are not the client's): shown as the client's own full hp.
         var _max:Number = this.maxHp;
         return _max > 0 && this._curHp > _max ? _max : this._curHp;
      }
      
      public function get maxHp() : Number
      {
         return this.battleProperty.maxHP;
      }
      
      public function get speed() : int
      {
         return this._petBuild.battleProperty.speed;
      }
      
      public function get dictData() : PetDictionaryDataItem
      {
         if(this._dictData == null)
         {
            this._dictData = IPetDictionaryDataService(ServiceContainer.getService(IPetDictionaryDataService)).getDataItemByRaceId(this.raceId);
         }
         return this._dictData;
      }
      
      public function get ultSkill() : int
      {
         return this._ultSkill;
      }
      
      public function get norSkill() : int
      {
         return this.dictData.norSkillNo;
      }
      
      public function get heroSkill() : int
      {
         return this.dictData.heroSkillNo;
      }
      
      public function get psychicsSkill() : int
      {
         return this.dictData.psychicsSkillNo;
      }
      
      public function get transformSkill() : int
      {
         return this.dictData.transformSkillNo;
      }
      
      public function get appMaxHp() : int
      {
         return 0;
      }
      
      public function get appPhysicalAttack() : int
      {
         return 0;
      }
      
      public function get appPhysicalDefence() : int
      {
         return 0;
      }
      
      public function get appMagicAttack() : int
      {
         return 0;
      }
      
      public function get appMagicDefence() : int
      {
         return 0;
      }
      
      public function get appUltimateAttack() : int
      {
         return 0;
      }
      
      public function get appUltimateDefence() : int
      {
         return 0;
      }
      
      public function get appSpeed() : int
      {
         return 0;
      }
      
      public function getAppPropertyByKey(param1:int) : int
      {
         return 0;
      }
      
      public function get curAppPower() : int
      {
         return 0;
      }
      
      public function get maxAppPower() : int
      {
         return 0;
      }
      
      public function get battlePower() : int
      {
         return this._petBuild.battlePower;
      }
      
      public function get petExtremePower() : int
      {
         return this._petBuild.extremeBattlePower;
      }
      
      public function get curGiftPower() : int
      {
         return this._petBuild.pro_gifted.getBattlePower();
      }
      
      public function get maxGiftPower() : int
      {
         return this._petBuild.pro_gifted.getBattlePowerMax();
      }
      
      public function get curStarGodPower() : int
      {
         return this._petBuild.pro_stargod.getBattlePower();
      }
      
      public function get maxStarGodPower() : int
      {
         return this._petBuild.pro_stargod.getBattlePowerMax();
      }
      
      public function get curGuardStonePower() : int
      {
         return 0;
      }
      
      public function get curLevelPower() : int
      {
         return this._petBuild.pro_level.getBattlePower();
      }
      
      public function get maxLevelPower() : int
      {
         return this._petBuild.pro_level.getBattlePowerMax();
      }
      
      public function get proficientPower() : int
      {
         return this._petBuild.pro_proficient.getBattlePower();
      }
      
      public function get gift() : int
      {
         return this._petBuild.pro_gifted.level;
      }
      
      public function get giftDesc() : String
      {
         return this._petBuild.pro_gifted.gift.desc;
      }
      
      public function get giftMaxHp() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(0));
      }
      
      public function get giftPhysicalAttack() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(1));
      }
      
      public function get giftPhysicalDefence() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(2));
      }
      
      public function get giftMagicAttack() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(3));
      }
      
      public function get giftMagicDefence() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(4));
      }
      
      public function get giftUltimateAttack() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(5));
      }
      
      public function get giftUltimateDefence() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(6));
      }
      
      public function get giftSpeed() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(7));
      }
      
      public function get giftSuperPhysicalAttack() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(8));
      }
      
      public function get giftSuperPhysicalDefence() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(9));
      }
      
      public function get giftSuperMagicAttack() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(10));
      }
      
      public function get giftSuperMagicDefence() : int
      {
         return PetGift.getStarCountsByValue(this.getBaseGiftValuePropertyByKey(11));
      }
      
      public function get iMaxHp() : int
      {
         return this.getIPropertyByKey(0);
      }
      
      public function get iPhysicalAttack() : int
      {
         return this.getIPropertyByKey(1);
      }
      
      public function get iPhysicalDefence() : int
      {
         return this.getIPropertyByKey(2);
      }
      
      public function get iMagicAttack() : int
      {
         return this.getIPropertyByKey(3);
      }
      
      public function get iMagicDefence() : int
      {
         return this.getIPropertyByKey(4);
      }
      
      public function get iUltimateAttack() : int
      {
         return this.getIPropertyByKey(5);
      }
      
      public function get iUltimateDefence() : int
      {
         return this.getIPropertyByKey(6);
      }
      
      public function get iSpeed() : int
      {
         return this.getIPropertyByKey(7);
      }
      
      public function get iSuperPhysicalAttack() : int
      {
         return this.getIPropertyByKey(8);
      }
      
      public function get iSuperPhysicalDefence() : int
      {
         return this.getIPropertyByKey(9);
      }
      
      public function get iSuperMagicAttack() : int
      {
         return this.getIPropertyByKey(10);
      }
      
      public function get iSuperMagicDefence() : int
      {
         return this.getIPropertyByKey(11);
      }
      
      public function get isGiftMaxLevel() : Boolean
      {
         return this._petBuild.pro_gifted.gift.isLevelMax();
      }
      
      public function get cultivateCnt() : int
      {
         return this._cultivateCnt;
      }
      
      public function getPropertyByKey(param1:int) : Number
      {
         return this._petBuild.battleProperty.getPropertyValueByOrderKey(param1);
      }
      
      public function getIPropertyByKey(param1:int) : int
      {
         return this._petBuild.pro_gifted.gift.getFinalValue(param1);
      }
      
      public function getBaseGiftValuePropertyByKey(param1:int) : int
      {
         return this._petBuild.pro_gifted.gift.getRawValue(param1);
      }
      
      public function getGiftEnergyStarLevelByKey(param1:int) : int
      {
         return this._petBuild.pro_gifted.gift.getStars(param1);
      }
      
      public function get hadOpenHigherGift() : Boolean
      {
         return this._hadOpenHigherGift;
      }
      
      public function get isGiftPerfect() : Boolean
      {
         return this._petBuild.pro_gifted.gift.isAllValueMax(this.dictData.jobE.attackType);
      }
      
      public function get isGiftMaxMatch() : Boolean
      {
         return this._petBuild.pro_gifted.gift.isAllValueMatch(this.dictData.jobE.attackType);
      }
      
      public function get starGodSlotSequence() : String
      {
         return this._petBuild.pro_stargod.sequence;
      }
      
      public function get starGod() : PetStarGod
      {
         return this._petBuild.pro_stargod.stargod;
      }
      
      public function get legendStone() : PetLegendStone
      {
         return this.petBuild.pro_stone.stone;
      }
      
      public function get petBadge() : PetBadge
      {
         return this.petBuild.pro_badge.badge;
      }
      
      public function get petBadgeStr() : String
      {
         return this.petBuild.pro_badge.sequence;
      }
      
      public function get petSacredEquipment() : PetSacredEquipment
      {
         return this.petBuild.pro_sacredEquipment.sacredEquipment;
      }
      
      public function get petSacredEquipmentStr() : String
      {
         return this.petBuild.pro_sacredEquipment.sequence;
      }
      
      public function get petAstrolabe() : PetAstrolabe
      {
         return this.petBuild.pro_astrolabe.astrolabe;
      }
      
      public function get petAstrolabeStr() : String
      {
         return this.petBuild.pro_astrolabe.sequence;
      }
      
      public function get astrolabeMaxTwinkleCounts() : int
      {
         return this.dictData.astrolabeTwinkleCounts + (this.dictData.isLingChu() && this._hasAstrolabeBreakthrough ? 1 : 0);
      }
      
      public function get isCanAstrolabeBreakthrough() : Boolean
      {
         return this.dictData.isLingChu() && this.dictData.astrolabeBreakCosts.length > 0 && !this._hasAstrolabeBreakthrough;
      }
      
      public function get hasAstrolabeBreakthrough() : Boolean
      {
         return this._hasAstrolabeBreakthrough;
      }
      
      public function get ownership() : int
      {
         return this._ownership;
      }
      
      public function get relationEffect() : IRelationEffect
      {
         return this._relationEffect;
      }
      
      public function set relationEffect(param1:IRelationEffect) : void
      {
         this._relationEffect = param1;
      }
      
      public function get summonerRaceId() : int
      {
         return this._summonerRaceId;
      }
      
      public function setSummonerRaceId(param1:int) : void
      {
         this._summonerRaceId = param1;
      }
      
      public function get equipmentSlotSequence() : String
      {
         return this.petBuild.pro_equipment.sequence;
      }
      
      public function get equipmentSlotVec() : Vector.<E4PSlotParser>
      {
         var _loc1_:Array = this.equipmentSlotSequence.split(",");
         var _loc2_:Vector.<E4PSlotParser> = new Vector.<E4PSlotParser>();
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_.length)
         {
            _loc2_.push(E4PSlotParser.parseFromStr(_loc1_[_loc3_]));
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function get starGodPower() : int
      {
         return this._starGodPower;
      }
      
      public function get isElite() : Boolean
      {
         return this._isElite;
      }
      
      public function set isElite(param1:Boolean) : void
      {
         this._isElite = param1;
      }
      
      public function get place() : int
      {
         return this._place;
      }
      
      public function set place(param1:int) : void
      {
         this._place = param1;
      }
      
      public function get guardStoneId() : int
      {
         return 0;
      }
      
      public function get summonedId() : int
      {
         return this._summonedId;
      }
      
      public function get summonedPetBriefInfo() : PetBriefInfo
      {
         return this._summonedPetBriefInfo;
      }
      
      public function setSummonedPetBriefInfo(param1:PetBriefInfo) : void
      {
         this._summonedPetBriefInfo = param1;
         this._summonedId = this._summonedPetBriefInfo.id;
      }
      
      public function get summonedPetList() : Array
      {
         if(this._summonedPetList == null)
         {
            return [];
         }
         return this._summonedPetList.concat();
      }
      
      public function addSummonedPet(param1:SummonedPetBriefInfo) : void
      {
         if(this._summonedPetList == null)
         {
            this._summonedPetList = [];
         }
         this._summonedPetList.push(param1);
      }
      
      public function get summonerId() : int
      {
         return this._summonerId;
      }
      
      public function setSummonerId(param1:int) : void
      {
         this._summonerId = param1;
      }
      
      public function get proficientId() : int
      {
         return this.petBuild.pro_proficient.id;
      }
      
      public function get proficientLevel() : int
      {
         return this.petBuild.pro_proficient.level;
      }
      
      public function get petCountItemString() : String
      {
         return this._petCountItemString;
      }
      
      public function get battlePower_summonedPet() : int
      {
         var _loc2_:IPetDataService = null;
         var _loc3_:Number = NaN;
         var _loc1_:Number = this.battlePower;
         if(this._summonedPetBriefInfo != null)
         {
            _loc2_ = ServiceContainer.getService(IPetDataService);
            _loc3_ = _loc2_.getSummonedPetPowerCoeff(this.raceId,this._summonedPetBriefInfo.raceId);
            _loc1_ = this.battlePower + this._summonedPetBriefInfo.battlePower * _loc3_;
         }
         return int(_loc1_);
      }
      
      public function isLevelMax() : Boolean
      {
         return this.level >= this.dictData.maxLevel;
      }
      
      public function get equipmentPower() : int
      {
         return this._petBuild.pro_equipment.getBattlePower();
      }
      
      public function get equipmentMaxPower() : int
      {
         return this._petBuild.pro_equipment.getBattlePowerMax();
      }
      
      public function get legendStonePower() : int
      {
         return this._petBuild.pro_stone.getBattlePower();
      }
      
      public function get legendStoneMaxPower() : int
      {
         return this._petBuild.pro_stone.getBattlePowerMax();
      }
      
      public function get isRentPet() : Boolean
      {
         return this._isRentPet;
      }
      
      public function isSummonedPet() : Boolean
      {
         return this._summonerId > 0;
      }
      
      public function isCarriedPet() : Boolean
      {
         return this._carriedId > 0;
      }
      
      public function get carriedId() : int
      {
         return this._carriedId;
      }
      
      public function get carriedPetBriefInfo() : PetBriefInfo
      {
         return this._carriedPetBriefInfo;
      }
      
      public function set carriedPetBriefInfo(param1:PetBriefInfo) : void
      {
         this._carriedPetBriefInfo = param1;
         if(this._carriedPetBriefInfo != null)
         {
            this._carriedId = this._carriedPetBriefInfo.id;
         }
      }
      
      public function get carriedPetList() : Array
      {
         if(this._carriedPetList == null)
         {
            return [];
         }
         return this._carriedPetList.concat();
      }
      
      public function addCarriedPet(param1:CarriedPetBriefInfo) : void
      {
         this._carriedPetList.push(param1);
      }
      
      public function removeCarriedPet(param1:int) : void
      {
         var _loc3_:CarriedPetBriefInfo = null;
         if(this._carriedPetList == null)
         {
            this._carriedPetList = [];
         }
         var _loc2_:int = this._carriedPetList.length - 1;
         while(_loc2_ >= 0)
         {
            _loc3_ = this._carriedPetList[_loc2_];
            if(_loc3_.id == param1)
            {
               this._carriedPetList.splice(_loc2_,1);
            }
            _loc2_--;
         }
      }
      
      public function get carrierIdList() : Array
      {
         return this._carrierIdList.concat();
      }
      
      public function get starGodUnLockPack() : int
      {
         return this._starGodUnLockPack;
      }
      
      public function get starGodUniquePack() : Array
      {
         return this._starGodUniquePack;
      }
      
      public function clone() : PetBriefInfo
      {
         var _loc1_:PetBriefInfo = new PetBriefInfo();
         _loc1_._petBuild = this._petBuild.clone();
         _loc1_._customName = this._customName;
         _loc1_._curExp = this._curExp;
         _loc1_._nextLevelExp = this._nextLevelExp;
         _loc1_._curAccumulateExp = this._curAccumulateExp;
         _loc1_._curHp = this._curHp;
         _loc1_._ultSkill = this._ultSkill;
         _loc1_._cultivateCnt = this._cultivateCnt;
         _loc1_._starGodUnLockPack = this._starGodUnLockPack;
         _loc1_._starGodUniquePack = this._starGodUniquePack;
         _loc1_._starGodPower = this._starGodPower;
         _loc1_._isElite = this._isElite;
         _loc1_._place = this._place;
         _loc1_._petCountItemString = this._petCountItemString;
         _loc1_._summonedId = this._summonedId;
         _loc1_._summonedPetBriefInfo = this._summonedPetBriefInfo;
         _loc1_._summonerId = this._summonerId;
         _loc1_._summonerRaceId = this._summonerRaceId;
         _loc1_._hadOpenHigherGift = this._hadOpenHigherGift;
         _loc1_._summonedPetList = this._summonedPetList.concat();
         _loc1_._carrierIdList = this._carrierIdList.concat();
         _loc1_._carriedId = this._carriedId;
         _loc1_._carriedPetBriefInfo = this._carriedPetBriefInfo;
         _loc1_._carriedPetList = this._carriedPetList.concat();
         _loc1_._hasAstrolabeBreakthrough = this._hasAstrolabeBreakthrough;
         _loc1_._ownership = this._ownership;
         _loc1_._relationEffect = this._relationEffect;
         return _loc1_;
      }
      
      public function cloneDetached() : PetBriefInfo
      {
         return this.cloneDetachedWith(new Dictionary(true));
      }
      
      private function cloneDetachedWith(param1:Dictionary) : PetBriefInfo
      {
         if(param1[this] != null)
         {
            return param1[this];
         }
         var _loc2_:PetBriefInfo = this.clone();
         param1[this] = _loc2_;
         _loc2_._isRentPet = this._isRentPet;
         _loc2_._starGodUniquePack = this._starGodUniquePack == null ? null : this._starGodUniquePack.concat();
         _loc2_._summonedPetBriefInfo = this._summonedPetBriefInfo == null ? null : this._summonedPetBriefInfo.cloneDetachedWith(param1);
         _loc2_._carriedPetBriefInfo = this._carriedPetBriefInfo == null ? null : this._carriedPetBriefInfo.cloneDetachedWith(param1);
         return _loc2_;
      }
      
      public function toCacheObj() : Object
      {
         var _loc1_:Object = this._petBuild.toObject();
         _loc1_.customName = this._customName;
         _loc1_.chp = this._curHp;
         _loc1_.sgp = this._starGodPower;
         _loc1_.sguln = this._starGodUnLockPack;
         _loc1_.sgsp = this._starGodUniquePack;
         _loc1_.us = this._ultSkill;
         _loc1_.sepi = this._summonedId;
         _loc1_.sppl = null;
         _loc1_.srpi = this._summonerId;
         _loc1_.srri = -1;
         _loc1_.cppl = null;
         _loc1_.cepi = this._carriedId;
         _loc1_.crpis = this._carrierIdList;
         _loc1_.astrolabebr = this._hasAstrolabeBreakthrough;
         _loc1_.ownership = this._ownership;
         _loc1_.relationEffect = this._relationEffect;
         return _loc1_;
      }
   }
}

