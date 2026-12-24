// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.helper
{
   import com.adobe.utils.StringUtil;
   import flash.utils.getDefinitionByName;
   import com.fairygui.GComponent;
   import com.fairygui.GMovieClip;
   import com.fairygui.GObject;
   import com.fairygui.Transition;
   import com.greensock.TweenLite;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.TextEvent;
   import flash.system.ApplicationDomain;
   import flash.system.System;
   import flash.text.TextField;
   import mmo.common.AlignType;
   import mmo.common.DateUtil;
   import mmo.common.DisplayUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.SplitUtil;
   import mmo.common.aoqi.helper.ClickEffectHelper;
   import mmo.common.aoqi.reward.ActReward;
   import mmo.common.component.ComplexMovie;
   import mmo.common.dialog.NewDialog;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.notification.NotifyQueue;
   import mmo.common.unifiedicon.UnifiedIconLoader;
   import mmo.common.utils.dt.ClientXT;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.petrace.PetRaceUtil;
   import mmo.config.ConfigReader;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.service.BattleParams;
   import mmo.interfaces.changepetskin.IChangePetSkinService;
   import mmo.interfaces.commonconstants.ICommonConstants;
   import mmo.interfaces.configureformation.ConfigureFormationParams;
   import mmo.interfaces.configureformation.IConfigureFormation;
   import mmo.interfaces.formation.Formation;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.itempush.IItemPushService;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.interfaces.material.petexppool.IPetExpPoolService;
   import mmo.interfaces.navigate.INavigateService;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.pet.data.IPetCV;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDataType;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.pet.peticon.PetIconContainer;
   import mmo.interfaces.petcollection.IPetCollection;
   import mmo.interfaces.petflaunt.IPetflauntService;
   import mmo.interfaces.questionbank.IQuestionBank;
   import mmo.interfaces.sequencehandle.ISequenceHandleService;
   import mmo.interfaces.strengthencombo.IStrengthenComboService;
   import mmo.interfaces.survey.ISurvey;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.vip.IVipService;
   import mmo.interfaces.vipgift.IVipGiftService;
   import mmo.loader.CompactDomain;
   import mmo.loader.LoaderContainer;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.globalfunctions.forSvc;
   import mmo.play.globalfunctions.isTypeOf;
   import mmo.region.RegionInfo;
   import mmo.region.Translator;
   
   public class ActUtil
   {
      
      private static var _curCv:IPetCV;
      
      public function ActUtil()
      {
         super();
      }
      
      public static function getCC() : ICommonConstants
      {
         return forSvc(ICommonConstants);
      }
      
      public static function isChinaTaiwan() : Boolean
      {
         return RegionInfo.isChinaTaiwan;
      }
      
      public static function isDebug() : Boolean
      {
         return InnerActPartOther.isDebug();
      }
      
      public static function isH5() : Boolean
      {
         return false;
      }
      
      public static function checkIsFullAge(param1:Function, param2:Boolean = true) : void
      {
         var callBack:Function = param1;
         var needShowTips:Boolean = param2;
         ClientXT.sendXtMessage("37_496_0",function(param1:Object):*
         {
            var _loc2_:Boolean = int(param1["isAdult"]) > 0;
            if(needShowTips && !_loc2_)
            {
               NewDialog.showSucceedMessage("亲爱的小奥奇，经系统验证，你还不符合参与该功能的指定年龄，请确认自己实名认证信息或参与其他功能看看吧！");
            }
            applyCallback(callBack,[_loc2_]);
         });
      }
      
      public static function strToIntArray(param1:String, param2:String = "#") : Array
      {
         return SplitUtil.splitToInt(param1,param2);
      }
      
      public static function fixNumberUnitString(param1:Number, param2:int = 1) : String
      {
         if(param1 < 0)
         {
            return "0";
         }
         var _loc3_:String = param1 + "";
         if(param1 >= 10000 * 10000)
         {
            _loc3_ = getNumberDeciPoint(param1 / (10000 * 10000),param2) + "亿";
         }
         else if(param1 >= 10000)
         {
            _loc3_ = getNumberDeciPoint(param1 / 10000,param2) + "万";
         }
         return _loc3_;
      }
      
      public static function getNumberDeciPoint(param1:Number, param2:int = 2) : Number
      {
         if(param2 < 0)
         {
            param2 = 0;
         }
         var _loc3_:int = Math.pow(10,param2);
         return Math.floor(param1 * _loc3_) / _loc3_;
      }
      
      public static function fixSecondString(param1:int) : String
      {
         var _loc2_:int = int(param1 / (60 * 60));
         var _loc3_:int = int(param1 / 60) % 60;
         var _loc4_:int = param1 % 60;
         if(_loc2_ > 0)
         {
            return fixTwoNumberString(_loc2_) + ":" + fixTwoNumberString(_loc3_) + ":" + fixTwoNumberString(_loc4_);
         }
         return fixTwoNumberString(_loc3_) + ":" + fixTwoNumberString(_loc4_);
      }
      
      public static function fixTwoNumberString(param1:int) : String
      {
         if(param1 > 9)
         {
            return param1 + "";
         }
         return "0" + param1;
      }
      
      public static function parseSealPetStrToArray(param1:String) : Array
      {
         return InnerActPartPet.parseSealPetStrToArray(param1);
      }
      
      public static function parseSealPetStrToInfoArray(param1:String) : Array
      {
         return InnerActPartPet.parseSealPetStrToInfoArray(param1);
      }
      
      public static function getNewChangeSetId() : int
      {
         return interactHelper.getNewChangeSetId();
      }
      
      public static function showBonus(param1:int, param2:Function = null, param3:Boolean = true) : void
      {
         interactHelper.showBonus(param1,param2,param3);
      }
      
      public static function setText(param1:TextField, param2:*) : void
      {
         var _loc3_:String = null;
         if(param1 == null)
         {
            return;
         }
         if(param2 == null)
         {
            _loc3_ = "";
         }
         else if(param2 is String)
         {
            _loc3_ = param2;
         }
         else
         {
            _loc3_ = param2.toString();
         }
         param1.text = Translator.translate(_loc3_);
      }
      
      public static function setVisible(param1:Sprite, param2:Boolean) : void
      {
         if(Boolean(param1))
         {
            param1.visible = param2;
         }
      }
      
      public static function showNpcTalkWithSkipAndEndCallback(param1:XML, param2:int = 0, param3:Function = null, param4:Boolean = false) : void
      {
         InnerActPartOther.showNpcTalkWithSkipAndEndCallback(param1,param2,param3,param4);
      }
      
      public static function showNpcFreeTalk(param1:XML, param2:int = 0, param3:String = "", param4:Function = null) : void
      {
         InnerActPartOther.showNpcFreeTalk(param1,param2,param3,param4);
      }
      
      public static function lockScreen(param1:Boolean, param2:Number = 0, param3:Boolean = false) : void
      {
         taskHelper.lockScreen(param1,param2,param3);
      }
      
      public static function applyCallback(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param3,param2);
         }
      }
      
      public static function isVeryTiredWithTips() : Boolean
      {
         return interactHelper.isVeryTiredWithTips();
      }
      
      public static function closeAll() : void
      {
         ModalDialogManager.getInstance().clearAll();
      }
      
      public static function setGrey(param1:*, param2:Boolean, param3:String = null, param4:String = null) : void
      {
         if(param2)
         {
            ih.applyGrayWithTips(param1,param3);
         }
         else
         {
            ih.clearFiltersWithTips(param1,param4);
         }
      }
      
      public static function handleAutoKey(param1:String) : void
      {
         ClickEffectHelper.doAuto(param1);
      }
      
      public static function toGetAct(param1:String, param2:Object = "showMainPanel") : void
      {
         toShowNewAct(param1,param2);
      }
      
      public static function toShowNewAct(param1:String, param2:Object = "showMainPanel") : void
      {
         InnerActPartOther.toShowNewAct(param1,param2);
      }
      
      public static function actIsOnline(param1:String) : Boolean
      {
         return InnerActPartOther.actIsOnline(param1);
      }
      
      public static function showPetInfoOrSkinEffect(param1:int, param2:Function = null) : void
      {
         var raceId:int = param1;
         var callBack:Function = param2;
         var pteItem:PetDictionaryDataItem = petDictionaryDataService.getDataItemByRaceId(raceId);
         if(pteItem == null)
         {
            return;
         }
         if(pteItem.isSkin())
         {
            ActUtil.closeAll();
            showSkinEffect(raceId,function():*
            {
               applyCallback(callBack);
            });
         }
         else
         {
            showPetInfoPanel(raceId);
         }
      }
      
      public static function addPetOrSkinTips(param1:*, param2:int) : void
      {
         InnerActPartPet.addPetOrSkinTips(param1,param2);
      }
      
      public static function showPetInfoPanel(param1:int) : void
      {
         petDataService.showPetInfoPanelByRaceId(param1);
      }
      
      public static function showPetStrengthenPanel(param1:*) : void
      {
         var raceId:* = param1;
         ActUtil.lockScreen(true);
         ServiceContainer.tryGetService(IStrengthenComboService,function(param1:IStrengthenComboService, param2:Object):void
         {
            lockScreen(false);
            param1.showPanelCombo(raceId + "");
         });
      }
      
      public static function showPetListPanel(param1:Array) : void
      {
         var arrayRaceIds:Array = param1;
         var i:int = arrayRaceIds.length - 1;
         while(i >= 0)
         {
            if(int(arrayRaceIds[i]) <= 0)
            {
               arrayRaceIds.splice(i,1);
            }
            i--;
         }
         ActUtil.lockScreen(true);
         ServiceContainer.tryGetService(IStrengthenComboService,function(param1:IStrengthenComboService, param2:Object):void
         {
            lockScreen(false);
            param1.showPetList(arrayRaceIds);
         });
      }
      
      public static function regSetPetLimitPrizeCommonActRes(param1:int, param2:*, param3:Function = null, param4:Boolean = false) : void
      {
         if(param2 == null)
         {
            toShowNewAct("petlimitprizecommonact",{
               "action":"getInfo",
               "raceId":param1
            });
            return;
         }
         toShowNewAct("petlimitprizecommonact",{
            "action":"setPanel",
            "raceId":param1,
            "res":param2,
            "callback":param3,
            "hide":param4
         });
      }
      
      public static function getFormation(param1:*, param2:int, param3:Boolean = false, param4:Boolean = false, param5:Number = 1, param6:Boolean = true) : void
      {
         InnerActPartFormation.getFormation(param1,param2,param3,param4,param5,param6);
      }
      
      public static function getFormationWithExtHandler(param1:*, param2:Object = null, param3:Boolean = false, param4:Boolean = true, param5:Function = null, param6:Function = null) : void
      {
         InnerActPartFormation.getFormationWithExtHandler(param1,param2,param3,param4,param5,param6);
      }
      
      public static function getFormationOnFGUI(param1:GComponent, param2:int, param3:Boolean = false, param4:Boolean = false, param5:Number = 1) : void
      {
         InnerActPartFormation.getFormationOnFGUI(param1,param2,param3,param4,param5);
      }
      
      public static function isFormationEmpty(param1:Formation) : Boolean
      {
         return InnerActPartFormation.isFormationEmpty(param1);
      }
      
      public static function checkRentPetOrLafgePetInFormation(param1:Formation = null, param2:Boolean = true) : Boolean
      {
         return InnerActPartFormation.checkRentPetOrLafgePetInFormation(param1,param2);
      }
      
      public static function checkGetSealPetInFormation(param1:Array, param2:Formation = null) : Array
      {
         return InnerActPartFormation.checkGetSealPetInFormation(param1,param2);
      }
      
      public static function showSkinShare(param1:int, param2:Function = null) : void
      {
         InnerActPartOther.showSkinShare(param1,param2);
      }
      
      public static function showSkinEffect(param1:int, param2:Function = null) : void
      {
         var _loc3_:IChangePetSkinService = ServiceContainer.getService(IChangePetSkinService);
         _loc3_.viewEffectByRaceId(param1,param2);
      }
      
      public static function showSkinDetail(param1:int, param2:Function = null) : void
      {
         var _loc3_:IChangePetSkinService = ServiceContainer.getService(IChangePetSkinService);
         _loc3_.showSkinDetailPanelNew(param1,param2);
      }
      
      public static function goToGetPet(param1:int) : void
      {
         var _loc2_:IPetCollection = ServiceContainer.getService(IPetCollection);
         _loc2_.goToGetPet(param1);
      }
      
      public static function addPetIcon(param1:int, param2:*, param3:int, param4:Number = 1, param5:Number = 1, param6:Number = 0, param7:Number = 0) : void
      {
         DisplayUtil.clearContainer(param2);
         var _loc8_:PetIconContainer = new PetIconContainer(param1,param3,0,0);
         _loc8_.scaleX = param4;
         _loc8_.scaleY = param5;
         if(param2 is GComponent)
         {
            param2.addChild(new GObject(_loc8_));
         }
         else
         {
            param2.addChild(_loc8_);
         }
         _loc8_.x = param6;
         _loc8_.y = param7;
      }
      
      public static function addPetIconByRaceId(param1:int, param2:*, param3:int, param4:Number = 0, param5:Number = 0) : void
      {
         DisplayUtil.clearContainer(param2);
         var _loc6_:PetIconContainer = new PetIconContainer(param1,param3,param4,param5);
         if(param2 is GComponent)
         {
            param2.addChild(new GObject(_loc6_));
         }
         else
         {
            param2.addChild(_loc6_);
         }
      }
      
      public static function addPetIconByRaceId_FairyGUI(param1:int, param2:GComponent, param3:int, param4:Number = 0, param5:Number = 0) : void
      {
         DisplayUtil.clearContainer(param2);
         var _loc6_:PetIconContainer = new PetIconContainer(param1,param3,param4,param5);
         param2.addChild(new GObject(_loc6_));
      }
      
      public static function addPetIconByRaceIdOnUnifiedIcon(param1:int, param2:*, param3:Number = 60) : void
      {
         DisplayUtil.clearContainer(param2);
         UnifiedIconLoader.setIcon(param2,"100:" + param1 + ":1",param3);
      }
      
      public static function isInBackpag(param1:int) : Boolean
      {
         var _loc4_:PetBriefInfo = null;
         var _loc2_:IPetDataService = ServiceContainer.getService(IPetDataService);
         var _loc3_:Array = _loc2_.getMyPets(PetDataType.TOTAL,false);
         var _loc5_:int = 0;
         while(_loc5_ < _loc3_.length)
         {
            _loc4_ = _loc3_[_loc5_];
            if(param1 == _loc4_.id)
            {
               return true;
            }
            _loc5_++;
         }
         return false;
      }
      
      public static function checkClothesConflict(param1:int) : Boolean
      {
         var _loc2_:IClothesService = ServiceContainer.getService(IClothesService) as IClothesService;
         if(_loc2_.hasMaterial(param1))
         {
            return true;
         }
         return false;
      }
      
      public static function setAvartarByClothes(param1:*, param2:String, param3:* = null, param4:Boolean = true, param5:Boolean = false) : void
      {
         InnerActPartOther.setAvartarByClothes(param1,param2,param4,param5);
      }
      
      public static function getMyMaterilaById(param1:int, param2:int) : Number
      {
         var _loc3_:IMaterialFactory = ServiceContainer.getService(IMaterialFactory);
         var _loc4_:IMaterialService = _loc3_.getService(param1);
         if(param1 == MaterialTypes.TYPE_EXP)
         {
            return IPetExpPoolService(_loc4_).getMyExp();
         }
         var _loc5_:UserMaterial = _loc4_.getMyMaterialById(param2);
         if(_loc5_ == null)
         {
            return 0;
         }
         return _loc5_.quantity;
      }
      
      public static function checkMaterialsAndPush(param1:*, param2:Function = null, param3:Function = null, param4:Function = null) : void
      {
         var materials:* = param1;
         var enoughCallback:Function = param2;
         var completeCallback:Function = param3;
         var unhandledCallback:Function = param4;
         forSvc(IItemPushService,function(param1:IItemPushService):void
         {
            if(param1 == null)
            {
               applyCallback(unhandledCallback,[null,[]]);
               return;
            }
            param1.checkMaterialsAndPush(materials,enoughCallback,completeCallback,unhandledCallback);
         });
      }
      
      public static function getMaterialNameById(param1:int, param2:int) : String
      {
         var _loc3_:IMaterialFactory = ServiceContainer.getService(IMaterialFactory);
         var _loc4_:IMaterialService = _loc3_.getService(param1);
         var _loc5_:Material = _loc4_.getMaterialById(param2);
         if(_loc5_ == null)
         {
            return "";
         }
         return _loc5_.name;
      }
      
      public static function getPetInfoByPetId(param1:int) : PetBriefInfo
      {
         return InnerActPartPet.getPetInfoByPetId(param1);
      }
      
      public static function showToBeVip(param1:Function = null) : void
      {
         var callBack:Function = param1;
         ActUtil.lockScreen(true);
         ServiceContainer.tryGetService(INavigateService,function(param1:INavigateService, param2:Object):void
         {
            lockScreen(false);
            param1.goToVip(false,callBack);
         });
      }
      
      public static function showMailPanel() : void
      {
         forSvc(IQuestionBank,function(param1:IQuestionBank):*
         {
            param1.showPanel();
         });
      }
      
      public static function get isNeverVip() : Boolean
      {
         return vipService.getMyVipEndDate() == null;
      }
      
      public static function get isVip() : Boolean
      {
         return vipService.myVipLevel > 0;
      }
      
      public static function get isVipOverdue() : Boolean
      {
         return vipService.getMyVipLeftDays() == -1;
      }
      
      public static function get isBaixingVip() : Boolean
      {
         return vipService.isBaixingHuiyuan;
      }
      
      public static function getMaterialIconView(param1:int, param2:int, param3:Number = 0, param4:Boolean = true) : Sprite
      {
         return InnerActPartMaterial.getMaterialIconView(param1,param2,param3,param4);
      }
      
      public static function loadMaterialView(param1:int, param2:int, param3:Sprite, param4:Number, param5:Boolean = false) : void
      {
         InnerActPartMaterial.loadMaterialView(param1,param2,param3,param4,param5);
      }
      
      public static function loadMaterialIcon(param1:int, param2:int, param3:Sprite, param4:Number, param5:Boolean = false) : void
      {
         InnerActPartMaterial.loadMaterialIcon(param1,param2,param3,param4,param5);
      }
      
      public static function isWeekEndThreeDay(param1:Boolean = true) : Boolean
      {
         var _loc2_:Date = DateUtil.getServerTime();
         var _loc3_:int = _loc2_.day;
         if(param1 && _loc2_.hours < 2)
         {
            _loc3_ -= 1;
            _loc3_ = (_loc3_ + 7) % 7;
         }
         return _loc3_ == 0 || _loc3_ == 5 || _loc3_ == 6;
      }
      
      public static function setBi(param1:int) : void
      {
         if(param1 <= 0)
         {
            return;
         }
         ISurvey(getService(ISurvey)).sendStatisticsInTwoMin(param1);
      }
      
      public static function getHpString(param1:Number) : String
      {
         return fixNumberUnitString(param1);
      }
      
      public static function getSecondString(param1:int) : String
      {
         return fixSecondString(param1);
      }
      
      public static function getNumberString(param1:int) : String
      {
         return fixTwoNumberString(param1);
      }
      
      public static function setFormation(param1:Sprite, param2:int, param3:Boolean = false) : void
      {
         InnerActPartFormation.setFormation(param1,param2,param3);
      }
      
      public static function setFormationByConfigTeamId(param1:Sprite, param2:int, param3:Boolean = false, param4:Number = 1, param5:Number = 1, param6:Number = 1, param7:Number = 1, param8:Boolean = false, param9:Boolean = false) : void
      {
         InnerActPartFormation.setFormationByConfigTeamId(param1,param2,param3,param4,param5,param6,param7,param8,param9);
      }
      
      public static function setFormationByTeamIdParams(param1:Sprite, param2:ConfigureFormationParams) : void
      {
         InnerActPartFormation.setFormationByTeamIdParams(param1,param2);
      }
      
      public static function getService(param1:*) : *
      {
         return ServiceContainer.getService(param1);
      }
      
      public static function tryGetService(param1:*, param2:Function, param3:Boolean = true) : void
      {
         var value:* = param1;
         var callBack:Function = param2;
         var lockScreen:Boolean = param3;
         if(lockScreen)
         {
            ActUtil.lockScreen(true);
         }
         ServiceContainer.instance.tryGetService(value,function(param1:IService, param2:Object = null):*
         {
            if(lockScreen)
            {
               getDefinitionByName("mmo.common.helper.ActUtil").lockScreen(false);
            }
            applyCallback(callBack,[param1,param2]);
         });
      }
      
      public static function get taskHelper() : ITaskHelper
      {
         return ServiceContainer.getService(ITaskHelper);
      }
      
      public static function get vipService() : IVipService
      {
         return ServiceContainer.getService(IVipService) as IVipService;
      }
      
      public static function get vipGiftService() : IVipGiftService
      {
         return ServiceContainer.getService(IVipGiftService) as IVipGiftService;
      }
      
      public static function get moneyService() : IMoneyService
      {
         return ServiceContainer.getService(IMoneyService);
      }
      
      public static function get taskService() : ITaskService
      {
         return ServiceContainer.getService(ITaskService) as ITaskService;
      }
      
      public static function get interactHelper() : IInteractHelper
      {
         return ServiceContainer.getService(IInteractHelper);
      }
      
      public static function get ih() : IInteractHelper
      {
         return ServiceContainer.getService(IInteractHelper);
      }
      
      public static function get newActivityService() : INewActivityService
      {
         return ServiceContainer.getService(INewActivityService);
      }
      
      public static function get petflauntService() : IPetflauntService
      {
         return ServiceContainer.getService(IPetflauntService);
      }
      
      public static function get petDataService() : IPetDataService
      {
         return ServiceContainer.getService(IPetDataService);
      }
      
      public static function get petDictionaryDataService() : IPetDictionaryDataService
      {
         return ServiceContainer.getService(IPetDictionaryDataService);
      }
      
      public static function get formationService() : IFormationService
      {
         return ServiceContainer.getService(IFormationService);
      }
      
      public static function get SequenceHandleSvc() : ISequenceHandleService
      {
         return ServiceContainer.getService(ISequenceHandleService);
      }
      
      public static function playSimpleTweenMovie(param1:Object, param2:Function = null, param3:Number = 0, param4:Number = 0, param5:Boolean = true, param6:Boolean = true) : void
      {
         new ActSimpleTweenMovie(param1,param2,param3,param4,param5,param6);
      }
      
      public static function playSimpleTweenMovie2(param1:Object, param2:Function = null, param3:Number = 0, param4:Number = 0, param5:Boolean = true, param6:Boolean = true) : void
      {
         playSimpleTweenMovie(param1,param2,param3,param4,param5,param6);
      }
      
      public static function preInitStrengthenComboSvc(param1:Function = null, param2:Boolean = false) : void
      {
         var callBack:Function = param1;
         var lockScreen:Boolean = param2;
         tryGetService(IStrengthenComboService,function(param1:IStrengthenComboService, param2:Object = null):*
         {
            applyCallback(callBack);
         },lockScreen);
      }
      
      public static function getStrengthenComboSvc() : IStrengthenComboService
      {
         return getService(IStrengthenComboService);
      }
      
      public static function preInitConfigureFormationSvc(param1:Function = null, param2:Boolean = true) : void
      {
         var callBack:Function = param1;
         var lockScreen:Boolean = param2;
         tryGetService(IConfigureFormation,function(param1:IConfigureFormation, param2:Object = null):*
         {
            applyCallback(callBack);
         },lockScreen);
      }
      
      public static function getConfigureFormationSvc() : IConfigureFormation
      {
         return getService(IConfigureFormation);
      }
      
      public static function getMyGold() : int
      {
         return moneyService.getMoneyByMoneytpye(MoneyType.NORMAL_JIN_BI);
      }
      
      public static function getMyDiamond() : int
      {
         return moneyService.getMoneyByMoneytpye(MoneyType.DIAMOND);
      }
      
      public static function checkEnoughtMoney(param1:int, param2:Boolean = false, param3:Boolean = true) : Boolean
      {
         if(param2)
         {
            if(getMyGold() < param1)
            {
               if(param3)
               {
                  NewDialog.showNotEnoughGoldDialog();
               }
               return false;
            }
            return true;
         }
         if(getMyDiamond() < param1)
         {
            if(param3)
            {
               NewDialog.showNotEnoughDiamondDialog();
            }
            return false;
         }
         return true;
      }
      
      public static function getFrameByLabel(param1:MovieClip, param2:String) : int
      {
         return InnerActPartOther.getFrameByLabel(param1,param2);
      }
      
      public static function getProgressBarFrameByConfig(param1:Number, param2:Array, param3:Array) : int
      {
         return InnerActPartOther.getProgressBarFrameByConfig(param1,param2,param3);
      }
      
      public static function getNumberNearIndexInArray(param1:Number, param2:Array) : int
      {
         return InnerActPartOther.getNumberNearIndexInArray(param1,param2);
      }
      
      public static function showPetEvoPanelByRaceId(param1:int, param2:Function = null, param3:Boolean = false, param4:Boolean = false, param5:Object = null) : void
      {
         InnerActPartOther.showPetEvoPanelByRaceId(param1,param2,param3,param4,param5);
      }
      
      public static function getSkinPetRealRaceId(param1:int) : int
      {
         return PetRaceUtil.getSkinPetRealRaceId(param1);
      }
      
      public static function getAllSkinAndPetRaceIds(param1:Array) : Array
      {
         return PetRaceUtil.getAllSkinAndPetRaceIds(param1);
      }
      
      public static function playBattle(param1:Object, param2:Function, ... rest) : void
      {
         var _loc4_:Array = rest;
         InnerActPartMovie.playBattle(param1,param2,_loc4_);
      }
      
      public static function playBattleWithParams(param1:Object, param2:Function, param3:BattleParams = null, param4:Object = null, param5:Boolean = false) : void
      {
         InnerActPartMovie.playBattleWithParams(param1,param2,param3,param4,param5);
      }
      
      public static function playSpineMovieOnContainer(param1:GComponent, param2:*, param3:String, param4:Function = null, param5:Boolean = false, param6:Boolean = true, param7:Number = 0, param8:Number = 0, param9:Number = 1, param10:Boolean = true, param11:Object = null) : void
      {
         InnerActPartMovie.playSpineMovieOnContainer(param1,param2,param3,param4,param5,param6,param7,param8,param9,param10,param11);
      }
      
      public static function playSpineMovie(param1:GComponent, param2:ComplexMovie, param3:String, param4:Function = null, param5:Boolean = false, param6:Boolean = true, param7:Number = 0, param8:Number = 0, param9:Number = 1, param10:Boolean = true, param11:Object = null) : void
      {
         InnerActPartMovie.playSpineMovie(param1,param2,param3,param4,param5,param6,param7,param8,param9,param10,param11);
      }
      
      public static function playSpineMovieCentrally(param1:GComponent, param2:*, param3:String, param4:Function = null, param5:Boolean = false, param6:Boolean = true, param7:Number = 0, param8:Number = 0, param9:Number = 1, param10:Boolean = true) : void
      {
         ActUtil.playSpineMovieOnContainer(param1,param2,param3,param4,param5,param6,960 / 2 + param7,560 / 2 + param8,param9,param10);
      }
      
      public static function playSpineMovieFullScreen(param1:GComponent, param2:*, param3:String, param4:Function = null, param5:Boolean = true) : void
      {
         var _loc6_:Number = 1136;
         var _loc7_:Number = 640;
         var _loc8_:Number = 960 / _loc6_;
         var _loc9_:Number = 560 / _loc7_;
         ActUtil.playSpineMovieOnContainer(param1,param2,param3,param4,false,true,960 / 2,560 / 2,Math.min(_loc8_,_loc9_),param5);
      }
      
      public static function addWindowMiddleCenter(param1:*, param2:Number = 0, param3:Number = 0) : Function
      {
         return InnerActPartMovie.addWindowMiddleCenter(param1,param2,param3);
      }
      
      public static function getBattlePower(param1:int) : int
      {
         var _loc2_:PetDictionaryDataItem = petDictionaryDataService.getDataItemByRaceId(param1);
         var _loc3_:IPetCollection = ServiceContainer.getService(IPetCollection);
         return _loc3_.getMaxZDL(_loc2_);
      }
      
      public static function playPetCV(param1:int) : void
      {
         if(_curCv != null)
         {
            _curCv.stop();
            _curCv = null;
         }
         _curCv = petDictionaryDataService.getPetCV(param1);
         if(Boolean(_curCv))
         {
            _curCv.play(-1);
         }
         else
         {
            NewDialog.showSucceedMessage("暂无相关配置:" + param1);
         }
      }
      
      public static function stopPlayPetCV() : void
      {
         if(_curCv != null)
         {
            _curCv.stop();
            _curCv = null;
         }
      }
      
      public static function showChallengeStrategiesPanel(param1:int) : void
      {
         toGetAct("linkcenter",{
            "action":"openChallengeStrategies",
            "raceId":param1
         });
      }
      
      public static function showNormalChallengeStrategiesPanelByTeamId(param1:int, param2:Function = null, param3:Boolean = true) : void
      {
         var teamId:int = param1;
         var reshowSelfCallBack:Function = param2;
         var needCloseAll:Boolean = param3;
         toGetAct("normalchallengestrategies",{
            "teamId":teamId,
            "callback":function():*
            {
               if(needCloseAll)
               {
                  closeAll();
               }
               applyCallback(reshowSelfCallBack);
            }
         });
      }
      
      public static function loadAndPlay(param1:Object, param2:Function = null, param3:Boolean = false) : void
      {
         InnerActPartMovie.loadAndPlay(param1,param2,param3);
      }
      
      public static function getChallengeTagHelper() : Sprite
      {
         var sp:Sprite = null;
         sp = new Sprite();
         var filePath:String = "aqcommonres/common_challenge";
         var className:String = "mmo.aqcommonres.ChallengeTagHelper";
         LoadResUtil.downloadTempResNoLockHelper(filePath,className,function(param1:MovieClip):void
         {
            sp.addChild(param1);
         });
         sp.mouseChildren = false;
         sp.mouseEnabled = false;
         return sp;
      }
      
      public static function playGMovieClip(param1:GMovieClip, param2:Function, param3:int = 1, param4:int = -1, param5:int = -1) : void
      {
         param1.visible = true;
         param1.setPlaySettings(param3,param4,1,param5,param2);
         param1.playing = true;
      }
      
      public static function getPetNameByRaceId(param1:int) : String
      {
         var _loc2_:IPetDictionaryDataService = forSvc(IPetDictionaryDataService);
         var _loc3_:PetDictionaryDataItem = _loc2_.getDataItemByRaceId(param1);
         return Boolean(_loc3_) ? _loc3_.orgName : param1.toString() + "名字";
      }
      
      public static function setProgressBar(param1:MovieClip, param2:Number, param3:Array, param4:Number = 0, param5:Number = -1, param6:String = "progress_") : void
      {
         InnerActPartOther.setProgressBar(param1,param2,param3,param4,param5,param6);
      }
      
      public static function getBattleItemOfMaterialInCbi(param1:Array) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            if(param1[_loc3_]["type"] < 4)
            {
               _loc2_.push(param1[_loc3_]);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public static function playCommonMov(param1:String, param2:String, param3:Function = null, param4:Number = 0, param5:Number = 0) : void
      {
         InnerActPartMovie.playCommonMov(param1,param2,param3,param4,param5);
      }
      
      public static function playMovieClip(param1:MovieClip, param2:Function = null, param3:int = -1, param4:Boolean = true) : void
      {
         InnerActPartMovie.playMovieClip(param1,param2,param3,param4);
      }
      
      public static function isInPeriod(param1:String) : Boolean
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc5_:Boolean = false;
         var _loc2_:Array = param1.split("-");
         if(_loc2_.length == 1)
         {
            return DateUtil.isAfterTimeWithDelayClose(_loc2_[0]);
         }
         if(_loc2_.length == 2)
         {
            _loc3_ = _loc2_[0];
            _loc4_ = _loc2_[1];
            _loc5_ = true;
            _loc5_ &&= Boolean(StringUtil.isNullOrEmpty(_loc3_)) || Boolean(DateUtil.isAfterTimeWithDelayClose(_loc3_));
            return _loc5_ && (Boolean(StringUtil.isNullOrEmpty(_loc4_)) || !DateUtil.isAfterTimeWithDelayClose(_loc4_));
         }
         throw new Error("字段格式有误,应该形如:yyyymmdd或者yyyymmdd-yyyymmdd,现在是:" + param1);
      }
      
      public static function date2Str(param1:String, param2:int = 0) : String
      {
         var _loc3_:Date = DateUtil.parse(param1);
         _loc3_.date += param2;
         return (_loc3_.getMonth() + 1).toString() + "月" + _loc3_.getDate() + "日";
      }
      
      public static function addSuitPartTipsFairy(param1:*, param2:int, param3:int) : void
      {
         InnerActPartOther.addSuitPartTipsFairy(param1,param2,param3);
      }
      
      public static function showGeneralRewardsNChoose1(param1:Array, param2:Boolean = false, param3:Function = null, param4:Function = null, param5:Function = null, param6:Array = null, param7:Function = null) : void
      {
         InnerActPartOther.showGeneralRewardsNChoose1(param1,param2,param3,param4,param5,param6,param7);
      }
      
      public static function createCounterCallback(param1:int, param2:Function) : Function
      {
         return InnerActPartMovie.createCounterCallback(param1,param2);
      }
      
      public static function playFlickerMovie(param1:GComponent, param2:int, param3:Function, param4:Object = null) : void
      {
         InnerActPartMovie.playFlickerMovie(param1,param2,param3,param4);
      }
      
      public static function invokeHudIcon(param1:String, param2:Function, param3:Boolean) : void
      {
         InnerActPartOther.invokeHudIcon(param1,param2,param3);
      }
      
      public static function playTransition(param1:Transition, param2:Function, param3:int = 1, param4:Number = 0, param5:Number = 0, param6:Number = -1) : void
      {
         param1.play(param2,null,param3,param4,param5,param6);
      }
      
      public static function playTransitionG(param1:GComponent, param2:*, param3:Function, param4:int = 1, param5:Number = 0, param6:Number = 0, param7:Number = -1) : void
      {
         var _loc8_:Transition = null;
         if(isTypeOf(param2,String))
         {
            _loc8_ = param1.getTransition(param2);
         }
         else
         {
            if(!isTypeOf(param2,Number))
            {
               throw new Error("Not support type of nameOrIndex: " + param2);
            }
            _loc8_ = param1.getTransitionAt(param2);
         }
         ActUtil.playTransition(_loc8_,param3,param4,param5,param6,param7);
      }
      
      public static function getFullUrl() : String
      {
         return LoaderContainer.instance.stage.loaderInfo.loaderURL;
      }
      
      public static function getBaseShareUrl() : String
      {
         var _loc1_:String = LoaderContainer.instance.stage.loaderInfo.url;
         var _loc2_:String = ConfigReader.instance.homePage;
         if(_loc1_.indexOf("file://") == 0 || _loc2_.indexOf("www.pjx.com") != -1)
         {
            return "http://www.pjx.com";
         }
         var _loc3_:int = _loc2_.indexOf("?");
         if(_loc3_ != -1)
         {
            _loc2_ = _loc2_.substring(0,_loc3_);
         }
         if(_loc2_.charAt(_loc2_.length - 1) == "/")
         {
            _loc2_ = _loc2_.substring(0,_loc2_.length - 1);
         }
         return _loc2_;
      }
      
      public static function copyToClipboard(param1:String, param2:Boolean = true) : void
      {
         var content:String = param1;
         var successNotification:Boolean = param2;
         try
         {
            System.setClipboard(content);
            if(successNotification)
            {
               NewDialog.showSucceedMessage("已复制到粘贴板");
            }
         }
         catch(e:Error)
         {
            NewDialog.showFailMessage("无法访问粘贴板");
         }
      }
      
      public static function getHyperLinkEvent(param1:*) : String
      {
         return (param1 as TextEvent).text;
      }
      
      public static function setPetIconRectSwiftly(param1:GComponent, param2:int) : void
      {
         InnerActPartPet.setPetIconRectSwiftly(param1,param2);
      }
      
      public static function getFormPetSystemStrength(param1:Formation = null, param2:int = 1) : Formation
      {
         return InnerActPartFormation.getFormPetSystemStrength(param1,param2);
      }
      
      public static function playPetAction(param1:int, param2:Function = null, param3:int = 4) : void
      {
         var raceId:int = param1;
         var callback:Function = param2;
         var action:int = param3;
         var domain:ApplicationDomain = ApplicationDomainGetter.getTempDomain();
         var names:Array = [];
         names.push("mmo.battle.action.Action_FullScreen_Background" + raceId + "_" + action);
         names.push("mmo.battle.action.Action_FullScreen_Foreground" + raceId + "_" + action);
         ProgressFullSprite.show();
         ResScheduler.getResourceList("battleaction/action" + raceId,function(param1:Array):*
         {
            ProgressFullSprite.close();
            playCombineMovies(param1,callback);
         },names,null,null,ResPriority.NORMAL,true,domain);
      }
      
      private static function playCombineMovies(param1:Array, param2:Function) : void
      {
         var container:Sprite = null;
         var fun:Function = null;
         var movies:Array = param1;
         var callback:Function = param2;
         if(movies.length <= 0)
         {
            applyCallback(callback);
            return;
         }
         container = new Sprite();
         fun = function():void
         {
            movies.forEach(function(param1:MovieClip, param2:int, ... rest):void
            {
               param1.stop();
               ModalDialogManager.getInstance().removeModalDialog(container);
               applyCallback(callback);
            });
         };
         movies.forEach(function(param1:MovieClip, param2:int, ... rest):void
         {
            container.addChild(param1);
            if(param2 == 0)
            {
               param1.addFrameScript(param1.totalFrames - 1,fun);
            }
         });
         ModalDialogManager.getInstance().addModalDialog(container,AlignType.NONE);
      }
      
      public static function showRewardPetListOrPreView(param1:ActReward, param2:Function = null) : void
      {
         InnerActPartOther.showRewardPetListOrPreView(param1,param2);
      }
      
      public static function addRewardIcon(param1:GComponent, param2:ActReward, param3:Number = -1, param4:Boolean = false) : void
      {
         InnerActPartOther.addRewardIcon(param1,param2,param3,param4);
      }
      
      public static function preViewNChoosePrize(param1:ActReward, param2:Function) : void
      {
         InnerActPartOther.preViewNChoosePrize(param1,param2);
      }
      
      public static function selectNChoosePrize(param1:ActReward, param2:Function, param3:Function) : void
      {
         InnerActPartOther.selectNChoosePrize(param1,param2,param3);
      }
      
      public static function setGainNChooseSubPrize(param1:ActReward, param2:int) : void
      {
         InnerActPartOther.setGainNChooseSubPrize(param1,param2);
      }
      
      public static function loadAndPlayPetStartMov(param1:int, param2:GComponent, param3:Function = null, param4:int = 1) : void
      {
         ActMovieHelper.loadAndPlayPetStartMov(param1,param2,param3,param4);
      }
      
      public static function loadAndPlayPetStartMovWithUrl(param1:int, param2:String, param3:String, param4:Function = null, param5:CompactDomain = null) : void
      {
         ActMovieHelper.loadAndPlayPetStartMovWithUrl(param1,param2,param3,param4,param5);
      }
      
      public static function notifyQueue(param1:String, param2:String = "", param3:Function = null, param4:Number = 3, param5:Boolean = true) : void
      {
         var message:String = param1;
         var materialStr:String = param2;
         var callBack:Function = param3;
         var delaySecond:Number = param4;
         var lockScreen:Boolean = param5;
         NotifyQueue.add(message,materialStr);
         if(callBack != null)
         {
            if(lockScreen)
            {
               ActUtil.lockScreen(true);
            }
            TweenLite.delayedCall(delaySecond,function():*
            {
               if(lockScreen)
               {
                  getDefinitionByName("mmo.common.helper.ActUtil").lockScreen(false);
               }
               applyCallback(callBack);
            });
         }
      }
   }
}

