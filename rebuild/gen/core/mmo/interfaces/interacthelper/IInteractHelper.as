// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.interacthelper
{
   import flash.display.BitmapData;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.IInitService;
   import mmo.interfaces.battle.data.GainExpInfo;
   import mmo.interfaces.battle.service.BattleParams;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.exchange.ExchangeConfig;
   import mmo.interfaces.exchange.IExchangePacker;
   import mmo.interfaces.interacthelper.update.PetUpdateInfo;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.loader.common.datastructures.HashMap;
   
   public interface IInteractHelper extends IInitService
   {
      
      function isTired() : Boolean;
      
      function isVeryTired() : Boolean;
      
      function isVeryTiredWithTips(param1:String = null) : Boolean;
      
      function showBattleResultWithCallback(param1:Object, param2:Function = null, param3:Function = null, param4:BattleParams = null) : void;
      
      function showBonus(param1:int, param2:Function = null, param3:Boolean = true) : void;
      
      function getNewChangeSetId() : int;
      
      function addHUDIcon(param1:String, param2:String, param3:InteractiveObject, param4:int, param5:String, param6:int = 0, param7:Function = null, param8:int = -1) : void;
      
      function regHUDTimingTips(param1:MovieClip, param2:Object, param3:String = "interact/hudtips_res", param4:String = "mmo.interacthelper.hud.HudTips_Res") : void;
      
      function checkAddSceneOpener(param1:*, param2:Function = null, param3:Function = null) : Sprite;
      
      function playMovie(param1:MovieClip, param2:Function = null, param3:Boolean = true, param4:Number = Infinity, param5:Number = Infinity, param6:Boolean = true, param7:Array = null, param8:* = null) : void;
      
      function loadPlayMovie(param1:String, param2:String, param3:Function = null, param4:int = 0, param5:int = 0, param6:Boolean = true) : *;
      
      function everySecCountDown(param1:Number, param2:Function = null, param3:Function = null) : void;
      
      function getLoadingPanelContainer(param1:String, param2:String, param3:Function = null) : Sprite;
      
      function getCDPrice(param1:int, param2:Number, param3:int = 1) : int;
      
      function doSthTheFirstTime(param1:String, param2:Function) : Boolean;
      
      function openDoubleExpPanel() : void;
      
      function showPetGainExpPanel(param1:GainExpInfo, param2:Function = null) : void;
      
      function getDateTodayWithhhmmss(param1:String) : Date;
      
      function enabelHUD(param1:Boolean) : void;
      
      function checkArmItem(param1:Function, param2:String = "") : void;
      
      function addGuideArrow(param1:String, param2:Point, param3:Number = 0, param4:String = "foreground", param5:String = "interact/arrow_res", param6:* = "mmo.interacthelper.arrow.Arrow_res") : void;
      
      function addGuideArrowByKey(param1:String, param2:Boolean = false) : XML;
      
      function removeGuideArrow() : void;
      
      function addDelayFrameFun(param1:int, param2:Function = null, param3:int = 1, param4:Function = null, param5:Array = null, param6:Array = null, param7:int = 25, param8:* = null, param9:* = null) : void;
      
      function addDelayTimeFun(param1:Number, param2:Function = null, param3:int = 1, param4:Function = null, param5:Array = null, param6:Array = null, param7:* = null, param8:* = null) : void;
      
      function showBuyBallPanel() : void;
      
      function exchangePack(param1:Sprite, param2:ExchangeConfig) : IExchangePacker;
      
      function showPetDetailPanel(param1:String, param2:String, param3:int, param4:int = 4, param5:MovieClip = null, param6:Boolean = true) : void;
      
      function addPetDetails(param1:*, param2:int, param3:Boolean = false, param4:Boolean = true) : void;
      
      function addPetDetailsByAttrAndJod(param1:Sprite, param2:int, param3:int, param4:int = 1, param5:int = 1) : void;
      
      function addTabPetDetails(param1:Sprite, param2:Array, param3:Array = null, param4:int = 1) : void;
      
      function addAttribute(param1:Sprite, param2:int, param3:Number = 15, param4:Number = 15, param5:ApplicationDomain = null, param6:Boolean = true, param7:Boolean = true) : void;
      
      function setAttributeView(param1:Sprite, param2:int, param3:Number = 60, param4:ApplicationDomain = null, param5:Boolean = true, param6:Boolean = true, param7:Function = null) : void;
      
      function addJob(param1:*, param2:Array, param3:Array, param4:Number = 1, param5:ApplicationDomain = null, param6:Boolean = true, param7:Function = null) : void;
      
      function setEraView(param1:Sprite, param2:int, param3:Number = 20, param4:ApplicationDomain = null, param5:Boolean = true, param6:Function = null) : void;
      
      function showTabPetDetailPanel(param1:String, param2:String, param3:Array, param4:Array = null, param5:int = 1) : void;
      
      function challengeInterfacePack(param1:*) : IChallengeInterface;
      
      function showStrangeBuyPanel(param1:Sprite, param2:int, param3:int, param4:Function, param5:int = -1, param6:int = 8, param7:int = 2, param8:Object = null) : void;
      
      function onGetExchangeInfo(param1:Array, param2:Function) : void;
      
      function onFormulaExchange(param1:int, param2:int, param3:Function, param4:int = 1, param5:String = "兑换", param6:Object = null) : void;
      
      function newAct(param1:Function, param2:int, param3:int, param4:int = 0, param5:Object = null, param6:Boolean = true, param7:HashMap = null, param8:Function = null, param9:Boolean = true) : void;
      
      function handleErrCode(param1:int, param2:HashMap = null, param3:Object = null, param4:String = null, param5:Function = null, param6:Boolean = true) : Boolean;
      
      function handleExtErrCode(param1:Object, param2:Function = null) : Boolean;
      
      function addSkillTips(param1:Sprite, param2:int) : void;
      
      function addSkillIcon(param1:Sprite, param2:int, param3:Boolean = true, param4:Number = 0, param5:int = 0, param6:Number = 60, param7:Boolean = true) : void;
      
      function addGroupSkillIcon(param1:Sprite, param2:int, param3:Array, param4:Array, param5:Number = 0, param6:int = 0, param7:Number = 60, param8:Boolean = true) : void;
      
      function clearFiltersWithTips(param1:*, param2:String = null) : void;
      
      function applyGrayWithTips(param1:*, param2:String = null) : void;
      
      function isInTimePeriod(param1:*, param2:*, param3:* = null) : Boolean;
      
      function setPlayerState(param1:Boolean) : void;
      
      function addHeroSkillById(param1:Sprite, param2:int, param3:Number = 0, param4:int = 0, param5:Boolean = true, param6:Sprite = null, param7:Boolean = true, param8:Array = null, param9:Function = null) : void;
      
      function setHeroSkillById(param1:Sprite, param2:int, param3:Array = null, param4:Function = null) : void;
      
      function getDefaultHeroSkillId(param1:String, param2:Array) : int;
      
      function petUpdatePacker(param1:MovieClip, param2:PetUpdateInfo) : void;
      
      function regRankRecordExtItem(param1:Sprite, param2:Object, param3:Boolean = false) : void;
      
      function addNewSkillIcon(param1:Sprite, param2:int, param3:Boolean = false, param4:int = -1, param5:int = -1, param6:IBattleConfig = null, param7:Sprite = null, param8:NewSkillIconInfo = null, param9:Boolean = true, param10:PetBriefInfo = null, param11:Boolean = true, param12:Boolean = false, param13:Boolean = false, param14:Boolean = false, param15:int = -1, param16:Boolean = false) : void;
      
      function setRaceAndJob(param1:int, param2:MovieClip, param3:MovieClip) : void;
      
      function addUserAvatar(param1:Sprite, param2:String = "6;7", param3:Array = null) : void;
      
      function sendXtMsgWithCallback(param1:String, param2:String, param3:Function, param4:Object = null, param5:Boolean = true, param6:HashMap = null, param7:Function = null, param8:Boolean = true) : void;
      
      function insertMessageBox(param1:int, param2:Number = 0, param3:Boolean = true) : void;
      
      function buyClothesPacker(param1:MovieClip, param2:Boolean = false, param3:int = 3) : IBuyClothesPacker;
      
      function getAvatarTipsPanel(param1:String = "6;7", param2:Number = 0.7, param3:String = "interact/avatar_res", param4:String = "mmo.interacthelper.avatar.AvatarTipsPanel_res", param5:Array = null) : Sprite;
      
      function addLastWeekLabel(param1:*, param2:Number = 0, param3:Number = 0, param4:int = 1, param5:Number = 1, param6:int = -1) : void;
      
      function traceMsg(param1:String) : void;
      
      function checkSuperGod(param1:PetBriefInfo, param2:int, param3:Array, param4:Function, param5:Function = null, param6:Function = null, param7:Function = null) : void;
      
      function openStrategy(param1:int) : void;
      
      function openConfigStrategy(param1:int, param2:Object = null, param3:Boolean = false) : void;
      
      function addBuddyBubble(param1:int, param2:Object = null) : void;
      
      function removeBuddyBubble(param1:int) : void;
      
      function showTypeFilterWithClose(param1:Function, param2:Function = null, param3:Function = null) : BaseFilter;
      
      function showTypeFilterWithoutClose(param1:Function, param2:Sprite = null, param3:int = 0, param4:Boolean = false, param5:Number = 0, param6:Number = 0, param7:Function = null, param8:Function = null) : BaseFilter;
      
      function showAttrFilterWithClose(param1:Function, param2:Function = null, param3:Function = null) : BaseFilter;
      
      function showAttrFilterWithoutClose(param1:Function, param2:Sprite = null, param3:int = 0, param4:Boolean = false, param5:Number = 0, param6:Number = 0, param7:Function = null, param8:Function = null) : BaseFilter;
      
      function showJobFilterWithClose(param1:Function, param2:Function = null, param3:Function = null) : BaseFilter;
      
      function showJobFilterWithoutClose(param1:Function, param2:Sprite = null, param3:int = 0, param4:Boolean = false, param5:Number = 0, param6:Number = 0, param7:Function = null, param8:Function = null) : BaseFilter;
      
      function handlePetSign(param1:int, param2:*, param3:Number = 0, param4:Number = 0, param5:Number = 1) : void;
      
      function getQRCodeImg(param1:String, param2:int, param3:uint = 0, param4:uint = 16777215) : BitmapData;
      
      function setGetPetPanel(param1:Sprite, param2:int, param3:int, param4:int = 5000, param5:Number = 1, param6:Number = 0.9) : void;
      
      function showGetPetPanel(param1:Sprite, param2:int, param3:int, param4:Function, param5:int = 5000, param6:int = 0, param7:Number = 1, param8:Number = 0.9, param9:Function = null) : void;
      
      function getDefaultPsychicsSkillId(param1:String, param2:Array) : int;
      
      function regMyDiamondRes(param1:*, param2:Function = null) : void;
      
      function talk(param1:XML, param2:Object, param3:Function = null) : void;
   }
}

