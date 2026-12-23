// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data
{
   import com.adobe.utils.StringUtil;
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import mmo.common.DateUtil;
   import mmo.common.HanziToPinyinUtil;
   import mmo.interfaces.formation.FormationGridType;
   import mmo.region.Translator;
   
   public class PetDictionaryDataItem
   {
      
      public static const attributeMap:Array = ["全部","普","草","水","火","风","电","土","暗","龙","冰","光","飞行","机械","武","美食","超能","幻化","恶魔","萌","战神","神草","神水","神火","神暗","神光","神灵","神无极","神幻"];
      
      public static const attributePriority:Array = [0,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,2,2,2,2,2,2,2,2];
      
      private static const STAR_GOD_SLOT_OPEN_LEVEL_DEFINES:Array = [{
         "type":"巨人",
         "levels":[1,20,50,70,90,100]
      },{
         "type":"七星神",
         "levels":[1,1,1,1,1,1,1]
      },{
         "type":"六星神",
         "levels":[1,20,50,70,90,100]
      },{
         "type":"星级3",
         "levels":[1,20,50,110,125,130]
      },{
         "type":"星级2",
         "levels":[1,20,50,110,125]
      },{
         "type":"星级1",
         "levels":[1,20,50,110]
      },{
         "type":"超神不清空",
         "levels":[1,20,50]
      },{
         "type":"超神",
         "levels":[1,20,50,110]
      },{
         "type":"神职",
         "levels":[1,20,50,110]
      },{
         "type":"其他",
         "levels":[1,20,50]
      }];
      
      private static const DEFAULT_MAX_POWER:int = 100;
      
      private static const SUPER_JOB_BUFF:int = 10005;
      
      private var _raceId:int;
      
      private var _orgName:String;
      
      private var _desc:String;
      
      private var _job:int;
      
      private var _job2:int;
      
      private var _secondaryJob:int;
      
      private var _jobs:Array;
      
      private var _height:String;
      
      private var _weight:String;
      
      private var _attribute1:int;
      
      private var _attribute2:int;
      
      private var _dictionaryId:int;
      
      private var _favour:String;
      
      private var _birthPlace:String;
      
      private var _rare:int;
      
      private var _canSeeinBook:int;
      
      private var _sendPlace:String;
      
      private var _evolutionInfo:String;
      
      private var _norSkillNo:int;
      
      private var _ultSkillNo:int;
      
      private var _ultSuperSkillNo:int;
      
      private var _heroSkillNo:int;
      
      private var _largeSkillNo:int;
      
      private var _evolutionTool:String;
      
      private var _starGodSkillName:String;
      
      private var _starGodSkillDesc:String;
      
      private var _reLearnPower:String;
      
      private var _reStarGod:String;
      
      private var _recYuanSou:String;
      
      private var _defYuanSou:String;
      
      private var _matchWords:String;
      
      private var _sign:String;
      
      private var _recProficient:int;
      
      private var _suitProficient:String;
      
      private var _rentType:int;
      
      private var _reGiftStarEnergy:String;
      
      private var _suitGuardStone:int;
      
      private var _maxLevel:int;
      
      private var _gridType:int;
      
      private var _isExtPointAttack:Boolean;
      
      private var _dragonJobSkillNo:int;
      
      private var _yuanLiSkillNo:int;
      
      private var _psychicsSkillNo:int;
      
      private var _strategyTip:String;
      
      private var _positionDesc:String;
      
      private var _evoableType:PetEvoableType;
      
      private var _evoableRaceId:int;
      
      private var _groupRaceId:int;
      
      private var _beforeGodAttrRaceId:int;
      
      private var _sex:Number;
      
      private var _skinFusion:String;
      
      private var _legendSkillNo:int;
      
      private var _recLegendStoneGroupIds:String;
      
      private var _recLegendStoneDefineIds:String;
      
      private var _transformSkillNo:int;
      
      private var _petPackageBgType:int;
      
      private var _psychicsPartners:String;
      
      private var _quality:String;
      
      private var _birthPlace2:String;
      
      private var _sendPlace2:String;
      
      private var _astrolabeDefine:String;
      
      private var _recAstrolabeTraces:String;
      
      private var _alterableName:Boolean;
      
      private var _qiYunType:int;
      
      private var _sacredEquipmentInfo:String;
      
      private var _astrolabeBreakCosts:String;
      
      private var _stargodSlotMaxLevel:int;
      
      private var _iconInfo:String;
      
      private var _skillEntries:String;
      
      private var _onlineDate:Number;
      
      private var _onlineTips:String;
      
      private var _recStarRed:Array;
      
      private var _recBadgeIdStr:String;
      
      private var _psychicsPartnersArr:Array = null;
      
      public function PetDictionaryDataItem()
      {
         super();
      }
      
      public static function create(param1:int, param2:String, param3:String, param4:String, param5:String, param6:String, param7:String, param8:int, param9:String, param10:String, param11:int, param12:int, param13:String, param14:String, param15:int, param16:int, param17:int, param18:int, param19:String, param20:String, param21:String, param22:int, param23:String, param24:String, param25:String, param26:String, param27:int, param28:String, param29:String, param30:int, param31:int, param32:int, param33:int, param34:int, param35:String, param36:int, param37:int, param38:int, param39:String, param40:String, param41:PetEvoableType, param42:int, param43:int, param44:int, param45:Number, param46:String, param47:int, param48:String, param49:String, param50:int, param51:int, param52:String, param53:String, param54:String, param55:String, param56:String, param57:String, param58:String, param59:int, param60:int, param61:String, param62:String, param63:String, param64:int, param65:String, param66:String, param67:String) : PetDictionaryDataItem
      {
         var _loc68_:Array = null;
         var _loc69_:PetDictionaryDataItem = new PetDictionaryDataItem();
         _loc69_._raceId = param1;
         _loc69_._orgName = param2;
         _loc69_._height = param3;
         _loc69_._weight = param4;
         _loc69_._desc = param7;
         _loc69_._secondaryJob = parseInt((_loc68_ = param10.split("-"))[1]);
         _loc69_._job = parseInt((_loc68_ = _loc68_[0].split(","))[0]);
         _loc69_._job2 = _loc68_.length > 1 ? int(parseInt(_loc68_[1])) : -1;
         _loc69_._jobs = param10.split(/[-,]/);
         var _loc70_:int = 0;
         while(_loc70_ < _loc69_._jobs.length)
         {
            _loc69_._jobs[_loc70_] = parseInt(_loc69_._jobs[_loc70_]);
            _loc70_++;
         }
         _loc69_._attribute1 = parseInt((_loc68_ = param9.split(","))[0]);
         _loc69_._attribute2 = _loc68_.length > 1 ? int(parseInt(_loc68_[1])) : -1;
         _loc69_._dictionaryId = param8;
         _loc69_._favour = param5;
         _loc69_._birthPlace = param6;
         _loc69_._rare = param11;
         _loc69_._canSeeinBook = param12;
         _loc69_._sendPlace = param13;
         _loc69_._evolutionInfo = param14;
         _loc69_._norSkillNo = param15;
         _loc69_._ultSkillNo = param16;
         _loc69_._ultSuperSkillNo = param17;
         _loc69_._heroSkillNo = param18;
         _loc69_._evolutionTool = param19;
         _loc69_._starGodSkillName = param20;
         _loc69_._starGodSkillDesc = param21;
         _loc69_._suitGuardStone = param22;
         _loc69_._reLearnPower = param23;
         _loc69_._reStarGod = param24;
         _loc69_._recYuanSou = param25;
         _loc69_._defYuanSou = param26;
         _loc69_._recProficient = param27;
         _loc69_._suitProficient = param28;
         _loc69_._sign = param29;
         _loc69_._rentType = param30;
         _loc69_._maxLevel = param31;
         _loc69_._largeSkillNo = param32;
         _loc69_._gridType = param33;
         _loc69_._isExtPointAttack = param34 != 0;
         _loc69_._reGiftStarEnergy = param35;
         _loc69_._dragonJobSkillNo = param36;
         _loc69_._yuanLiSkillNo = param37;
         _loc69_._psychicsSkillNo = param38;
         _loc69_._strategyTip = param39;
         _loc69_._positionDesc = param40;
         _loc69_._evoableType = param41;
         _loc69_._evoableRaceId = param42;
         _loc69_._groupRaceId = param43;
         _loc69_._beforeGodAttrRaceId = param44;
         _loc69_._sex = param45;
         _loc69_._skinFusion = param46;
         _loc69_._legendSkillNo = param47;
         _loc69_._recLegendStoneGroupIds = param48;
         _loc69_._recLegendStoneDefineIds = param49;
         _loc69_._transformSkillNo = param50;
         _loc69_._petPackageBgType = param51;
         _loc69_._matchWords = param67;
         _loc69_._recBadgeIdStr = param52;
         _loc69_._psychicsPartners = param53;
         _loc69_._quality = param54;
         _loc69_._birthPlace2 = param55;
         _loc69_._sendPlace2 = param56;
         _loc69_._astrolabeDefine = param57;
         _loc69_._recAstrolabeTraces = param58;
         _loc69_._alterableName = param59 > 0;
         _loc69_._qiYunType = param60;
         _loc69_._sacredEquipmentInfo = param61;
         _loc69_.parseOnlineDate(param62);
         _loc69_._astrolabeBreakCosts = param63;
         _loc69_._stargodSlotMaxLevel = param64;
         _loc69_._iconInfo = param65;
         _loc69_._skillEntries = param66;
         return _loc69_;
      }
      
      public static function createAC(param1:int, param2:String, param3:String, param4:String, param5:int, param6:int, param7:int, param8:int, param9:Number) : PetDictionaryDataItem
      {
         return create(param1,param2,"","","","","",0,param3,param4,1,0,"","",param5,param6,param7,0,"","","",1,"","","","",1,"","",1,param8,0,0,0,"",0,0,0,"","",null,0,0,0,param9,"",0,"","",0,0,"","","","","","","",0,0,"","","",0,"","","");
      }
      
      public static function getMainAttribute(param1:Array) : int
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            if(param1[_loc3_] != -1 && attributePriority[param1[_loc3_]] > attributePriority[_loc2_])
            {
               _loc2_ = int(param1[_loc3_]);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public static function handleMcRaceType(param1:MovieClip, param2:Array, param3:Boolean = false) : void
      {
         var otherAtt:int = 0;
         var mc:MovieClip = param1;
         var atts:Array = param2;
         var isHideBase:Boolean = param3;
         var godAtts:Array = [21,22,23,24,25,26,27,28];
         var mainAtt:int = getMainAttribute(atts);
         if(godAtts.indexOf(mainAtt) != -1)
         {
            otherAtt = mainAtt != atts[0] ? int(atts[0]) : int(atts[1]);
            mc.addFrameScript(mainAtt - 1,function():*
            {
               var _loc1_:MovieClip = mc.getChildByName("base") as MovieClip;
               if(_loc1_ != null)
               {
                  _loc1_.gotoAndStop(otherAtt);
                  if(isHideBase)
                  {
                     _loc1_.visible = false;
                  }
                  else
                  {
                     _loc1_.visible = true;
                  }
               }
            });
            mc.gotoAndStop(mainAtt);
         }
         else
         {
            mc.gotoAndStop(mainAtt);
         }
      }
      
      public static function handleMcJobTypeByDataItem(param1:MovieClip, param2:PetDictionaryDataItem) : void
      {
         var mc:MovieClip = param1;
         var petItem:PetDictionaryDataItem = param2;
         var frame:int = findMcJobFrame(petItem.jobs,mc);
         frame = frame <= 0 ? petItem.job : frame;
         mc.gotoAndStop(frame);
         mc.addFrameScript(frame - 1,function():void
         {
            var _loc1_:MovieClip = mc.getChildByName("base") as MovieClip;
            if(_loc1_ != null)
            {
               _loc1_.gotoAndStop(petItem.secondaryJob);
               _loc1_.visible = petItem.secondaryJob > 0;
            }
         });
      }
      
      private static function findMcJobFrame(param1:Array, param2:MovieClip) : int
      {
         var _loc4_:int = 0;
         var _loc7_:FrameLabel = null;
         var _loc8_:String = null;
         var _loc9_:Array = null;
         var _loc10_:Boolean = false;
         var _loc11_:String = null;
         var _loc3_:Array = param2.currentLabels;
         var _loc5_:Array = [];
         var _loc6_:int = 0;
         while(_loc6_ < param1.length)
         {
            if(param1[_loc6_] > 0)
            {
               _loc5_.push(PetJob.valueOfId(param1[_loc6_]).nameS);
            }
            _loc6_++;
         }
         _loc4_ = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc7_ = _loc3_[_loc4_];
            if(_loc7_.name.indexOf("j") == 0)
            {
               _loc8_ = _loc7_.name.substr(1);
               _loc9_ = _loc8_.split("_");
               if(_loc9_.length == _loc5_.length)
               {
                  _loc10_ = true;
                  for each(_loc11_ in _loc5_)
                  {
                     if(_loc9_.indexOf(_loc11_) < 0)
                     {
                        _loc10_ = false;
                        break;
                     }
                  }
                  if(_loc10_)
                  {
                     return _loc7_.frame;
                  }
               }
            }
            _loc4_++;
         }
         return 0;
      }
      
      public static function getAttDescById(param1:int) : String
      {
         return attributeMap[param1];
      }
      
      public static function getJobDescById(param1:int) : String
      {
         return PetJob.valueOfId(param1).nameS;
      }
      
      public function get att1Desc() : String
      {
         return attributeMap[this.attribute1];
      }
      
      public function get att2Desc() : String
      {
         return attributeMap[this.attribute2];
      }
      
      public function get jobDesc() : String
      {
         return PetJob.getJobName(this.jobs);
      }
      
      public function hasJob(param1:int) : Boolean
      {
         return this._jobs.indexOf(param1) != -1;
      }
      
      public function get raceId() : int
      {
         return this._raceId;
      }
      
      public function get orgName() : String
      {
         return Translator.translate(this._orgName);
      }
      
      public function get desc() : String
      {
         return Translator.translate(this._desc);
      }
      
      public function get job() : int
      {
         return this._job;
      }
      
      public function get jobE() : PetJob
      {
         return PetJob.valueOfId(this._job);
      }
      
      public function get job2() : int
      {
         return this._job2;
      }
      
      public function get jobE2() : PetJob
      {
         return PetJob.valueOfId(this._job2);
      }
      
      public function get jobs() : Array
      {
         return [this._job,this._job2];
      }
      
      public function get secondaryJob() : int
      {
         return this._secondaryJob;
      }
      
      public function get JobESecondary() : PetJob
      {
         return PetJob.valueOfId(this._secondaryJob);
      }
      
      public function get height() : String
      {
         return this._height;
      }
      
      public function get weight() : String
      {
         return this._weight;
      }
      
      public function hasAttribute(param1:int) : Boolean
      {
         return this._attribute1 == param1 || this._attribute2 == param1;
      }
      
      public function get attribute1() : int
      {
         return this._attribute1;
      }
      
      public function get attr1() : PetAttr
      {
         return PetAttr.valueOfId(this._attribute1);
      }
      
      public function get attribute2() : int
      {
         return this._attribute2;
      }
      
      public function get attr2() : PetAttr
      {
         return PetAttr.valueOfId(this._attribute2);
      }
      
      public function get dictionaryId() : int
      {
         return this._dictionaryId;
      }
      
      public function get favour() : String
      {
         return Translator.translate(this._favour);
      }
      
      public function get birthPlace() : String
      {
         return Translator.translate(this._birthPlace);
      }
      
      public function get rare() : int
      {
         return this._rare;
      }
      
      public function get canSeeinBook() : Boolean
      {
         return this._canSeeinBook == 1;
      }
      
      public function get sendPlace() : String
      {
         if(this._birthPlace.indexOf("已绝版") != -1)
         {
            return "";
         }
         return this._sendPlace;
      }
      
      public function get evolutionInfo() : String
      {
         return this._evolutionInfo;
      }
      
      public function getNextEvolveLevel(param1:int) : int
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         if(!StringUtil.isNullOrEmpty(this._evolutionInfo))
         {
            _loc2_ = this._evolutionInfo.split("#");
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               _loc4_ = String(_loc2_[_loc3_]).split("-");
               _loc5_ = int(_loc4_[0]);
               if(param1 < _loc5_)
               {
                  return _loc5_;
               }
               _loc3_++;
            }
         }
         return -1;
      }
      
      public function getNextEvolveRaceId(param1:int) : int
      {
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         if(!StringUtil.isNullOrEmpty(this._evolutionInfo))
         {
            _loc2_ = this._evolutionInfo.split("#");
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               _loc4_ = String(_loc2_[_loc3_]).split("-");
               _loc5_ = int(_loc4_[0]);
               _loc6_ = int(_loc4_[1]);
               if(param1 < _loc5_ && this._raceId != _loc6_)
               {
                  return _loc6_;
               }
               _loc3_++;
            }
         }
         return -1;
      }
      
      public function get norSkillNo() : int
      {
         return this._norSkillNo;
      }
      
      public function get ultSkillNo() : int
      {
         return this._ultSkillNo;
      }
      
      public function get ultSuperSkillNo() : int
      {
         return this._ultSuperSkillNo;
      }
      
      public function get heroSkillNo() : int
      {
         return this._heroSkillNo;
      }
      
      public function get psychicsSkillNo() : int
      {
         return this._psychicsSkillNo;
      }
      
      public function get strategyTip() : String
      {
         return Translator.translate(this._strategyTip);
      }
      
      public function get positionDesc() : String
      {
         return this._positionDesc;
      }
      
      public function get evolutionToolDes() : String
      {
         return this._evolutionTool;
      }
      
      public function get starGodSkillName() : String
      {
         return this._starGodSkillName;
      }
      
      public function get starGodSkillDesc() : String
      {
         return this._starGodSkillDesc;
      }
      
      public function get reLearnPower() : String
      {
         return this._reLearnPower;
      }
      
      public function get reStarGod() : String
      {
         return this._reStarGod;
      }
      
      public function get recYuanSou() : String
      {
         return this._recYuanSou;
      }
      
      public function get defYuanSou() : String
      {
         return this._defYuanSou;
      }
      
      public function get matchWords() : String
      {
         if(StringUtil.isNullOrEmpty(this._matchWords))
         {
            this._matchWords = HanziToPinyinUtil.toPinyin(this._orgName) + " " + HanziToPinyinUtil.convertString(this._orgName);
         }
         return this._matchWords;
      }
      
      public function get sign() : String
      {
         return this._sign;
      }
      
      public function isBossPet() : Boolean
      {
         return Boolean(this.sign != null && this.sign.indexOf("BOSS宠") != -1);
      }
      
      public function isDoubleFormPet() : Boolean
      {
         return Boolean(this.sign != null && this.sign.indexOf("双形态") != -1);
      }
      
      public function isBoss() : Boolean
      {
         return Boolean(this.sign != null && this.sign.match(/\bBOSS\b/) != null);
      }
      
      public function isSkin() : Boolean
      {
         return this.findSign("皮肤");
      }
      
      public function isSuperGodPet() : Boolean
      {
         return this.findSign("超神");
      }
      
      public function isSuperGodAttrPet() : Boolean
      {
         return false;
      }
      
      public function isGodJob() : Boolean
      {
         return this.findSign("神职");
      }
      
      public function isLegend() : Boolean
      {
         return this.findSign("传说");
      }
      
      public function isTianQi() : Boolean
      {
         return this.findSign("天启");
      }
      
      public function isQiYuan() : Boolean
      {
         return this.findSign("启元");
      }
      
      public function isHuan() : Boolean
      {
         return this.findSign("寰力量");
      }
      
      public function isYiXingZu() : Boolean
      {
         return this.findSign("异形族");
      }
      
      public function isAlmighty() : Boolean
      {
         return this.findSign("天觉者");
      }
      
      public function isXingJi() : Boolean
      {
         return this.findSign("星迹");
      }
      
      public function isShenYun() : Boolean
      {
         return this.findSign("神运");
      }
      
      public function isLingChu() : Boolean
      {
         return this.findSign("灵初");
      }
      
      public function isSwallower() : Boolean
      {
         return this.findSign("吞噬技");
      }
      
      public function needMarkCarryPetType(param1:Boolean = true) : Boolean
      {
         if(this.isAlmighty() || this.isSwallower())
         {
            return true;
         }
         if(param1)
         {
            return this.isCarrier();
         }
         return false;
      }
      
      public function get recPetBadge() : PetBadge
      {
         if(!StringUtil.isNullOrEmpty(this._recBadgeIdStr))
         {
            return PetBadge.parseDefineStr(this._recBadgeIdStr);
         }
         return null;
      }
      
      public function isDoubleHeroSkill() : Boolean
      {
         return this.findSign("双英雄技");
      }
      
      public function isSixStarGod() : Boolean
      {
         return this.findSign("六星神");
      }
      
      public function isTransformer() : Boolean
      {
         return this._transformSkillNo > 0;
      }
      
      public function isPsychicser() : Boolean
      {
         return this._psychicsSkillNo > 0;
      }
      
      public function isMultipleForm() : Boolean
      {
         return this.findSign("双形态");
      }
      
      public function isAncientPet() : Boolean
      {
         return this.findSign("远古");
      }
      
      public function isGodAttr() : Boolean
      {
         return this.findSign("神属");
      }
      
      public function findSign(param1:String) : Boolean
      {
         var _loc2_:Array = null;
         var _loc3_:String = null;
         if(this.sign != null && this.sign != "")
         {
            _loc2_ = this.sign.split(",");
            for each(_loc3_ in _loc2_)
            {
               if(_loc3_ == param1)
               {
                  return true;
               }
            }
         }
         return false;
      }
      
      public function isDragonJob() : Boolean
      {
         return this._job == 14 || this._job == 15;
      }
      
      public function isSummonerPet() : Boolean
      {
         return this.hasJob(PetJob.SUMMONER_MAGIC.id) || this.hasJob(PetJob.SUMMONER_PHYSICS.id) || this.hasJob(PetJob.GOD_MAGIC_SUMMONER.id) || this.hasJob(PetJob.GOD_PHYSICS_SUMMONER.id);
      }
      
      public function isLargePet() : Boolean
      {
         return this.gridType != 0;
      }
      
      public function get recProficient() : int
      {
         return this._recProficient;
      }
      
      public function get suitProficient() : String
      {
         return this._suitProficient;
      }
      
      public function get rentType() : int
      {
         return this._rentType;
      }
      
      public function get reGiftStarEnergy() : String
      {
         return this._reGiftStarEnergy;
      }
      
      public function get reGiftStarEneryPropertyIds() : Array
      {
         var _loc6_:int = 0;
         var _loc1_:Array = StringUtil.split2IntegerArray(this._reGiftStarEnergy,"#");
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         while(_loc3_ < _loc1_.length)
         {
            _loc6_ = int(_loc1_[_loc3_]);
            if(_loc6_ > _loc2_)
            {
               _loc2_ = _loc6_;
            }
            _loc3_++;
         }
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         while(_loc5_ < _loc1_.length)
         {
            if(_loc1_[_loc5_] >= _loc2_)
            {
               _loc4_.push(_loc5_);
            }
            _loc5_++;
         }
         return _loc4_;
      }
      
      public function get suitGuardStone() : int
      {
         return this._suitGuardStone;
      }
      
      public function get maxLevel() : int
      {
         return this._maxLevel;
      }
      
      public function get extPosition() : Array
      {
         return FormationGridType.getExtPoint(this.gridType);
      }
      
      public function get gridType() : int
      {
         return this._gridType;
      }
      
      public function get largeSkillNo() : int
      {
         return this._largeSkillNo;
      }
      
      public function get isExtPointAttack() : Boolean
      {
         return this._isExtPointAttack;
      }
      
      public function get dragonJobSkillNo() : int
      {
         return this._dragonJobSkillNo;
      }
      
      public function get yuanLiSkillNo() : int
      {
         if(this.isHuan() || this.isYiXingZu())
         {
            return 0;
         }
         return this._yuanLiSkillNo;
      }
      
      public function get huanSkillNo() : int
      {
         if(!(this.isHuan() || this.isYiXingZu()))
         {
            return 0;
         }
         return this._yuanLiSkillNo;
      }
      
      public function get isHideGuardStone() : Boolean
      {
         return this.isSuperGodPet() || this.isLargePet() || this.isSuperGodAttrPet() || this.isGodJob();
      }
      
      public function get starGodType() : int
      {
         var _loc1_:int = this.maxStarGod;
         if(this.isQiYuan())
         {
            _loc1_--;
         }
         switch(_loc1_)
         {
            case 3:
               return 0;
            case 4:
               return 1;
            case 5:
               return 3;
            case 6:
               return 2;
            default:
               throw new Error("Not support star god num: " + _loc1_);
         }
      }
      
      public function get starGodTypeC() : int
      {
         var _loc1_:int = this.maxStarGod;
         switch(_loc1_)
         {
            case 3:
               return 0;
            case 4:
               return 1;
            case 5:
               return 3;
            case 6:
               return 2;
            case 7:
               return 4;
            default:
               throw new Error("Not support star god num: " + _loc1_);
         }
      }
      
      private function get starGodSlotOpenLevelsP() : Array
      {
         var _loc1_:Array = STAR_GOD_SLOT_OPEN_LEVEL_DEFINES;
         if(this.isLargePet())
         {
            return _loc1_[0]["levels"] as Array;
         }
         var _loc2_:int = _loc1_.length - 1;
         if(this._sign == null)
         {
            return _loc1_[_loc2_]["levels"] as Array;
         }
         var _loc3_:int = 1;
         while(_loc3_ < _loc2_)
         {
            if(this._sign.indexOf(_loc1_[_loc3_]["type"]) != -1)
            {
               return _loc1_[_loc3_]["levels"] as Array;
            }
            _loc3_++;
         }
         return _loc1_[_loc2_]["levels"] as Array;
      }
      
      public function get starGodSlotOpenLevels() : Array
      {
         var _loc1_:Array = this.starGodSlotOpenLevelsP.concat();
         if(this.isQiYuan())
         {
            _loc1_.push(1);
         }
         return _loc1_;
      }
      
      public function get maxStarGod() : int
      {
         var _loc1_:int = int(this.starGodSlotOpenLevelsP.length);
         if(this.isQiYuan())
         {
            _loc1_++;
         }
         return _loc1_;
      }
      
      public function get maxPower() : int
      {
         var _loc1_:int = DEFAULT_MAX_POWER;
         if(this._ultSuperSkillNo > 0)
         {
            _loc1_ = 150;
         }
         return _loc1_;
      }
      
      public function get fullPowerBuffId() : int
      {
         if(this._ultSuperSkillNo > 0)
         {
            return SUPER_JOB_BUFF;
         }
         return -1;
      }
      
      public function get evoableType() : PetEvoableType
      {
         return this._evoableType;
      }
      
      public function get evoableRaceId() : int
      {
         return this._evoableRaceId;
      }
      
      public function get groupRaceId() : int
      {
         return this._groupRaceId;
      }
      
      public function get beforeGodAttrRaceId() : int
      {
         return this._beforeGodAttrRaceId;
      }
      
      public function get sex() : Number
      {
         return this._sex;
      }
      
      public function get skinFusion() : String
      {
         return this._skinFusion;
      }
      
      public function get legendSkillNo() : int
      {
         return this._legendSkillNo;
      }
      
      public function get shenYunSkillNo() : int
      {
         return this._legendSkillNo;
      }
      
      public function get qiYunType() : int
      {
         return this._qiYunType;
      }
      
      public function get transformSkillNo() : int
      {
         return this._transformSkillNo;
      }
      
      public function get recLegendStoneGroupIds() : String
      {
         return this._recLegendStoneGroupIds;
      }
      
      public function get recLegendStoneDefineIds() : String
      {
         return this._recLegendStoneDefineIds;
      }
      
      public function get petPackageBgType() : int
      {
         return this._petPackageBgType;
      }
      
      public function get isSpine() : Boolean
      {
         return false;
      }
      
      public function get starLevel() : int
      {
         var _loc1_:Array = this._sign.match(/星级([0-9]+)\/([0-9]+)/);
         if(_loc1_ == null)
         {
            return -1;
         }
         return int(_loc1_[1]);
      }
      
      public function get starLevelMax() : int
      {
         var _loc1_:Array = this._sign.match(/星级([0-9]+)\/([0-9]+)/);
         if(_loc1_ == null)
         {
            return -1;
         }
         return int(_loc1_[2]);
      }
      
      public function get recStarRed() : Array
      {
         if(this._recStarRed == null)
         {
            return [];
         }
         return this._recStarRed;
      }
      
      public function isRecStarRedInited() : Boolean
      {
         return this._recStarRed != null;
      }
      
      public function setRecStarRedValue(param1:Array) : void
      {
         this._recStarRed = param1;
      }
      
      public function isCarrier() : Boolean
      {
         return this.findSign("携同技");
      }
      
      public function get psychicsPartners() : String
      {
         return this._psychicsPartners;
      }
      
      public function get psychicsPartnersArr() : Array
      {
         var _loc1_:Array = null;
         var _loc2_:int = 0;
         if(StringUtil.isNullOrEmpty(this._psychicsPartners))
         {
            return null;
         }
         if(this._psychicsPartnersArr == null)
         {
            _loc1_ = this._psychicsPartners.split(",");
            this._psychicsPartnersArr = new Array(_loc1_.length);
            _loc2_ = 0;
            while(_loc2_ < this._psychicsPartnersArr.length)
            {
               this._psychicsPartnersArr[_loc2_] = parseInt(_loc1_[_loc2_]);
               _loc2_++;
            }
         }
         return this._psychicsPartnersArr.concat();
      }
      
      public function get quality() : String
      {
         return this._quality;
      }
      
      public function get birthPlace2() : String
      {
         return this._birthPlace2;
      }
      
      public function get sendPlace2() : String
      {
         return this._sendPlace2;
      }
      
      public function get birthPlaceA() : String
      {
         var _loc1_:Boolean = !StringUtil.isNullOrEmpty(this.sendPlace);
         var _loc2_:Boolean = !StringUtil.isNullOrEmpty(this.sendPlace2);
         if(_loc2_)
         {
            return this.birthPlace2;
         }
         return this.birthPlace;
      }
      
      public function get sendPlaceA() : String
      {
         var _loc1_:Boolean = !StringUtil.isNullOrEmpty(this.sendPlace);
         var _loc2_:Boolean = !StringUtil.isNullOrEmpty(this.sendPlace2);
         if(_loc2_)
         {
            return this.sendPlace2;
         }
         return this.sendPlace;
      }
      
      public function get astrolabeDefine() : String
      {
         return this._astrolabeDefine;
      }
      
      public function get recAstrolabeTracesArr() : Array
      {
         if(StringUtil.isNullOrEmpty(this._recAstrolabeTraces))
         {
            return [];
         }
         return this._recAstrolabeTraces.split("#").map(function(param1:String, ... rest):int
         {
            return parseInt(param1);
         });
      }
      
      public function get astrolabeTwinkleCounts() : int
      {
         return this.recAstrolabeTracesArr.length;
      }
      
      public function get astrolabeBreakCosts() : Array
      {
         if(StringUtil.isNullOrEmpty(this._astrolabeBreakCosts))
         {
            return [];
         }
         return this._astrolabeBreakCosts.split("#");
      }
      
      public function get isTesting() : Boolean
      {
         return this.desc == "内测";
      }
      
      public function get headIconId() : int
      {
         return this.isTesting ? 9999 : this._raceId;
      }
      
      public function isAlterableName() : Boolean
      {
         return this._alterableName;
      }
      
      public function get sacredEquipmentInfo() : String
      {
         return this._sacredEquipmentInfo;
      }
      
      public function parseOnlineDate(param1:String) : void
      {
         var _loc2_:Date = null;
         if(StringUtil.isNullOrEmpty(param1))
         {
            this._onlineDate = 0;
            this._onlineTips = "";
            return;
         }
         if(param1.indexOf("/") != -1)
         {
            _loc2_ = new Date(param1);
         }
         else
         {
            _loc2_ = DateUtil.parseDate(param1);
         }
         this._onlineDate = _loc2_.getTime();
         this._onlineTips = _loc2_.getFullYear() + "年" + (_loc2_.getMonth() + 1) + "月" + _loc2_.getDate() + "日";
         if(_loc2_.getHours() > 0)
         {
            this._onlineTips += _loc2_.getHours() + "时";
            if(_loc2_.getMinutes() > 0)
            {
               this._onlineTips += _loc2_.getMinutes() + "分";
            }
         }
         else
         {
            this._onlineTips += "6时";
         }
      }
      
      public function isOnline() : Boolean
      {
         if(this._onlineDate <= 0)
         {
            return true;
         }
         return DateUtil.getServerTimeInMS() > this._onlineDate;
      }
      
      public function getOnlineDateTips() : String
      {
         return this._onlineTips;
      }
      
      public function get stargodSlotMaxLevel() : int
      {
         return this._stargodSlotMaxLevel <= 0 ? 6 : this._stargodSlotMaxLevel;
      }
      
      public function iconInfo() : String
      {
         return this._iconInfo;
      }
      
      public function findSkillEntry(param1:String) : Boolean
      {
         var _loc3_:String = null;
         if(!this._skillEntries)
         {
            return false;
         }
         var _loc2_:Array = this._skillEntries.split("#");
         for each(_loc3_ in _loc2_)
         {
            if(param1 == _loc3_)
            {
               return true;
            }
         }
         return false;
      }
      
      public function isElite() : Boolean
      {
         return this.findSign("精英");
      }
   }
}

