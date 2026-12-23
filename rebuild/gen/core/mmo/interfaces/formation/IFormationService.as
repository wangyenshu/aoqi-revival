// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.ride.IRideV2PetCardInfo;
   import mmo.interfaces.rentpet.SystemRentPetType;
   
   public interface IFormationService extends IInitService
   {
      
      function showMainPanel(param1:Boolean, param2:Boolean = true, param3:Array = null, param4:int = 0, param5:SystemRentPetType = null) : void;
      
      function showMainPanelFlexibly(param1:Boolean = false) : void;
      
      function showMainPanelFlexiblyPVP() : void;
      
      function showBattleItemPanel(param1:int = 0) : void;
      
      function showBossFormation(param1:Boolean = true, param2:Array = null, param3:int = 0, param4:SystemRentPetType = null) : void;
      
      function closeMainPanel() : void;
      
      function showStudyPanel() : void;
      
      function showUpgradePanel(param1:int = 0) : void;
      
      function isCurrentFormationEmpty() : Boolean;
      
      function isFormationEmpty(param1:Formation) : Boolean;
      
      function isCurrentFormationPetHasHp() : Boolean;
      
      function isFormationPetHasHp(param1:Formation) : Boolean;
      
      function getMyFormationDefineByType(param1:int) : FormationDefine;
      
      function getFormationDefine(param1:int, param2:int = 0) : FormationDefine;
      
      function getCurrentFormationId(param1:int = -1) : int;
      
      function getCurrentFormationPlanId() : int;
      
      function getCurrentFormation() : Formation;
      
      function getMyFormationImageByFormationId(param1:Sprite, param2:int, param3:Boolean = false, param4:Boolean = false, param5:Boolean = true, param6:Boolean = true) : void;
      
      function getMyFormationImageByFormationIdWithTips(param1:Sprite, param2:int, param3:Boolean = false, param4:Boolean = false, param5:Boolean = true, param6:Boolean = true) : void;
      
      function getFormationImageByInfo(param1:Sprite, param2:FormationImageInfo, param3:Sprite = null, param4:int = 0, param5:Boolean = false, param6:Boolean = false, param7:Boolean = false, param8:int = 0) : void;
      
      function getOtherFormationImage(param1:Sprite, param2:int, param3:int, param4:String, param5:Array, param6:int = 0, param7:Boolean = false, param8:Boolean = false, param9:Boolean = false, param10:int = 0) : void;
      
      function getOtherFormationImageByBriefInfo(param1:Sprite, param2:int, param3:int, param4:String, param5:Array, param6:int = 0, param7:Boolean = false, param8:Boolean = false, param9:Boolean = false, param10:int = 0) : void;
      
      function setOtherFormationImage(param1:Sprite, param2:int, param3:int, param4:String, param5:Array, param6:int = 0, param7:Boolean = false, param8:Boolean = false, param9:Boolean = false, param10:int = 0, param11:Object = null) : void;
      
      function getFormationImageByParam(param1:FormationImageParams) : void;
      
      function setFormationImageByParam(param1:FormationImageParams) : void;
      
      function getCurrentFormationPet() : Array;
      
      function setFormPosition(param1:Array, param2:Array, param3:Array, param4:int = 0, param5:Array = null, param6:Array = null) : void;
      
      function setFormPositionWithPlans(param1:Array, param2:Array, param3:Array, param4:Array, param5:Array, param6:Array = null, param7:Array = null) : void;
      
      function getFormationImage(param1:Sprite, param2:int, param3:int) : void;
      
      function getMyStudyedFormations(param1:int = 0) : Array;
      
      function getFormationsAvailable() : Array;
      
      function showTacticalZoneMov() : void;
      
      function hasTacticalZoneMovLoaded() : Boolean;
      
      function showStudyAndChallengePanel(param1:int) : void;
      
      function get currentFormationType() : int;
      
      function setFormationType(param1:int) : void;
      
      function get formationBattlePower() : int;
      
      function get formationTotalSpeed() : int;
      
      function getFormationBattlePower(param1:FormationBase, param2:Array) : int;
      
      function getFormationBattlePowerRiding(param1:FormationBase, param2:Array, param3:IRideV2PetCardInfo) : int;
      
      function getCurrentBattleItem() : Array;
      
      function getMyFormationById(param1:int, param2:int = -1) : Formation;
      
      function getMyFormation(param1:int, param2:int = -1) : Formation;
      
      function isSetTeamPets() : Boolean;
      
      function isInTeamPets(param1:int) : Boolean;
      
      function get teamPetsNum() : int;
      
      function getFormationTeamBuffs() : Object;
      
      function get userTeamPets() : String;
      
      function set userTeamPets(param1:String) : void;
      
      function addFormationTips(param1:Sprite, param2:FormationPetInfo = null, param3:Boolean = false, param4:Object = null) : void;
      
      function addV2FormationTips(param1:Sprite, param2:FormationPetInfo = null, param3:Object = null) : void;
      
      function getHeroSkillDefinesById(param1:int) : Array;
      
      function getShowHeroSkillDefinesById(param1:int) : Array;
      
      function petBriefInfo2formationPetInfo(param1:PetBriefInfo) : FormationPetInfo;
      
      function isHeroSkillEffect(param1:int, param2:int, param3:Array, param4:Function = null) : Boolean;
      
      function isHeroSkillShow(param1:int, param2:int, param3:Array, param4:Function = null) : Boolean;
      
      function isHeroSkillDefineEffect(param1:int, param2:HeroSkillDefine, param3:Array, param4:Function = null) : Boolean;
      
      function isHeroSkillDefineEffectForm(param1:HeroSkillDefine, param2:Array, param3:Function = null) : Boolean;
      
      function getHeroSkillTips(param1:int, param2:IBattleConfig, param3:Array = null, param4:Function = null, param5:Boolean = true) : String;
      
      function changeFormation(param1:int, param2:int = 0) : void;
      
      function isPetOnCurrentFormation(param1:int) : Boolean;
      
      function openRecordDefendPanel(param1:String) : void;
      
      function getPetBriefInfoOnFormation(param1:int) : PetBriefInfo;
      
      function covertMyFormationToConf() : Object;
      
      function removeRentPetFromPs(param1:Formation, param2:Array = null) : void;
      
      function adjustFormation(param1:Formation, param2:Array) : void;
      
      function generateSystemDefaultFormationList(param1:Array = null) : Array;
      
      function calAutoFormation(param1:Array, param2:Formation) : Formation;
      
      function getPsychicsSkillDefinesById(param1:int) : Array;
      
      function getLegendSkillDefinesById(param1:int) : Array;
      
      function getQiYunEffectDefineById(param1:int) : QiYunEffectDefine;
      
      function getSuLingEffectDefineById(param1:int) : SulingEffectDefine;
      
      function getSuLingDesc() : Array;
      
      function getLegendSkillDefineAvailible(param1:int, param2:Object) : LegendSkillDefine;
      
      function getLegendSkillDefineAvailable(param1:int, param2:Object) : LegendSkillDefine;
      
      function setTransformEffect(param1:Object) : FormationBase;
      
      function resetTransformEffect(param1:Object) : FormationBase;
      
      function getTransformSkillDefineById(param1:int) : ITransformSkillDefine;
      
      function isTransformTarget(param1:int, param2:int, ... rest) : Boolean;
      
      function getDefaultTransformSkillId(param1:FormationBase, param2:Array = null) : int;
      
      function setTransformAutoEffectIcon(param1:Sprite, param2:FormationBase) : void;
      
      function petIsAutoEffect(param1:int, param2:FormationBase, param3:int = 0) : Boolean;
      
      function setTransformSkillIcon(param1:InteractiveObject, param2:int, param3:int, param4:FormationBase, param5:int = -1, param6:Boolean = true) : Boolean;
      
      function attrEqual(param1:int, param2:int) : Boolean;
      
      function getDefaultHeroSkillId(param1:String, param2:Array) : int;
      
      function getDefaultPsychicsSkillId(param1:String, param2:Array) : int;
      
      function autoSetFormation(param1:Array, param2:Formation, param3:Array = null, param4:Function = null) : Formation;
      
      function getSpeed(param1:FormationBase, param2:Array = null) : int;
      
      function updateServerData(param1:int = 0) : void;
      
      function getPetList(param1:Boolean = true) : Array;
      
      function getLeagueRentPets() : Array;
      
      function linkPetRelations(param1:Array) : void;
      
      function updateFormationSkills(param1:Array, param2:Array, param3:Array) : void;
      
      function isFormationHasRentPet(param1:Formation = null) : Boolean;
      
      function getAffixAttribute(param1:int) : IFormationAffixAttribute;
      
      function getAllAffixAttributes() : Array;
   }
}

