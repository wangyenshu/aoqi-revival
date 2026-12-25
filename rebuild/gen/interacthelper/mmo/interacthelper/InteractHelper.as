// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the QR code picture of a later year (getQRCodeImg) uses the QR encoder of the later library/util (com.google.zxing), which the 2014 libraries do not have: it gives no picture, as it does when the encoder fails.
package mmo.interacthelper
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.BitmapData;
   import flash.display.InteractiveObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import flash.utils.Timer;
   import mmo.common.DateUtil;
   import mmo.common.DisplayUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.helper.ActUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.FamilyInfo;
   import mmo.common.user.UserInfo;
   import mmo.common.utils.tips.TipsManager;
   import mmo.config.ConfigReader;
   import mmo.framework.comm.ExtMap;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interacthelper.arrow.ArrowInfo;
   import mmo.interacthelper.arrow.GuideArrow;
   import mmo.interacthelper.atrribute.AttributeHelper;
   import mmo.interacthelper.buy.BuyClothesPacker;
   import mmo.interacthelper.buy.StrangeBuyPael;
   import mmo.interacthelper.challenge.ChallengeInterfacePacker;
   import mmo.interacthelper.components.RankRecordExtItem;
   import mmo.interacthelper.doubleexp.LastDoubleExpPanel;
   import mmo.interacthelper.era.EraHelper;
   import mmo.interacthelper.exchange.ExchangePacker;
   import mmo.interacthelper.exchange.ExchangeUtil;
   import mmo.interacthelper.filter.AttrFilter;
   import mmo.interacthelper.filter.JobFilter;
   import mmo.interacthelper.filter.TypeFilter;
   import mmo.interacthelper.getpet.GetPetHelper;
   import mmo.interacthelper.heroskill.HeroSkillHelper;
   import mmo.interacthelper.hud.InteractHudHelper;
   import mmo.interacthelper.hud.InteractHudReminder;
   import mmo.interacthelper.job.JobHelper;
   import mmo.interacthelper.money.DiamondHelper;
   import mmo.interacthelper.panel.BuyBallSetter;
   import mmo.interacthelper.panel.InteractPanelContainer;
   import mmo.interacthelper.panel.PetDetailsPanel;
   import mmo.interacthelper.petsign.PetSignHelper;
   import mmo.interacthelper.petupdate.PetUpdateFactory;
   import mmo.interacthelper.petupdate.PetUpdatePacker;
   import mmo.interacthelper.playerState.MyPlayerState;
   import mmo.interacthelper.raceandjob.RaceAndJobHelper;
   import mmo.interacthelper.sceneopener.InteractSceneOpener;
   import mmo.interacthelper.skillicon.NewSkillIconHelper;
   import mmo.interacthelper.skillicon.SkillIconHelper;
   import mmo.interacthelper.strategy.StrategyProxy;
   import mmo.interacthelper.timemanagement.InteractCountDown;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.avatar.IAlbumAvatarProxy;
   import mmo.interfaces.avatar.IAvatarService;
   import mmo.interfaces.battle.consts.GainExpState;
   import mmo.interfaces.battle.data.GainExpInfo;
   import mmo.interfaces.battle.service.BattleParams;
   import mmo.interfaces.battle.service.IBattleService;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.battleconfig.define.SkillDefine;
   import mmo.interfaces.exchange.ExchangeConfig;
   import mmo.interfaces.exchange.IExchangePacker;
   import mmo.interfaces.family.IFamilyService;
   import mmo.interfaces.farm.IFarmService;
   import mmo.interfaces.interacthelper.BaseFilter;
   import mmo.interfaces.interacthelper.IBuyClothesPacker;
   import mmo.interfaces.interacthelper.IChallengeInterface;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.interacthelper.NewSkillIconInfo;
   import mmo.interfaces.interacthelper.SkillIconGroupTypes;
   import mmo.interfaces.interacthelper.update.PetUpdateInfo;
   import mmo.interfaces.material.IAmountUpdateService;
   import mmo.interfaces.material.IMaterialGetPanel;
   import mmo.interfaces.material.clothes.AvatarInfo;
   import mmo.interfaces.material.item.IItemService;
   import mmo.interfaces.materialuse.IMaterialUseService;
   import mmo.interfaces.messagebox.IMessageBox;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.newbie.NewbieEvent;
   import mmo.interfaces.newbie.NewbieEventDispatcher;
   import mmo.interfaces.npc.INpcService;
   import mmo.interfaces.npc.NpcServiceEvent;
   import mmo.interfaces.pet.data.IPetDictionaryDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.interfaces.petpark.IPetParkService;
   import mmo.interfaces.shoppingpanel.IShoppingPanelService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.play.dialog.InteractUtil;
   import mmo.play.globalfunctions.forSvc;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.PlayerManagerEvent;
   import mmo.play.scene.SceneManager;
   import mmo.region.RegionInfo;
   
   [SWF(width="550", height="400", backgroundColor="#ffffff", frameRate="24")]
   public class InteractHelper extends Sprite implements IInteractHelper
   {
      
      private static const tabNewLinePattern:RegExp = /[\t\n\r]/g;
      
      private static const dblSpacePattern:RegExp = /[ ]{2,}/g;
      
      private var _lastChangeSetId:int = 0;
      
      private var _point:Point;
      
      internal var expPanel:InteractDialogBase = null;
      
      private var _myPlayerState:MyPlayerState;
      
      public function InteractHelper()
      {
         super();
      }
      
      public function init() : void
      {
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
         NewSkillIconHelper.preLoadRes();
      }
      
      public function isTired() : Boolean
      {
         var _loc1_:IAntiAddiction = ServiceContainer.getService(IAntiAddiction);
         return _loc1_.isOverHalfTime();
      }
      
      public function isVeryTired() : Boolean
      {
         var _loc1_:IAntiAddiction = ServiceContainer.getService(IAntiAddiction);
         return _loc1_.getAvailableTime() <= 0;
      }
      
      public function isVeryTiredWithTips(param1:String = null) : Boolean
      {
         var _loc2_:IAntiAddiction = ServiceContainer.getService(IAntiAddiction);
         if(_loc2_.getAvailableTime() <= 0)
         {
            param1 = param1 != null ? param1 : "主人，你今天太累了，明天再来吧！";
            _loc2_.showAntiPanel(param1);
            return true;
         }
         return false;
      }
      
      public function showBattleResultWithCallback(param1:Object, param2:Function = null, param3:Function = null, param4:BattleParams = null) : void
      {
         var onBattleEnd:Function = null;
         var br:Object = param1;
         var fightSuccCallback:Function = param2;
         var fightFailCallback:Function = param3;
         var battleParams:BattleParams = param4;
         onBattleEnd = function(param1:Boolean):void
         {
            if(param1)
            {
               if(fightSuccCallback != null)
               {
                  if(battleParams != null)
                  {
                     fightSuccCallback.apply(null,[battleParams]);
                  }
                  else
                  {
                     fightSuccCallback.apply(null);
                  }
               }
            }
            else if(fightFailCallback != null)
            {
               if(battleParams != null)
               {
                  fightFailCallback.apply(null,[battleParams]);
               }
               else
               {
                  fightFailCallback.apply(null);
               }
            }
         };
         var battleService:IBattleService = ServiceContainer.getService(IBattleService);
         if(br == null)
         {
            NewDialog.showFailMessage("没有战斗结果");
            return;
         }
         battleService.playBattleResultWithCallback(br,onBattleEnd);
      }
      
      public function showBonus(param1:int, param2:Function = null, param3:Boolean = true) : void
      {
         var _loc4_:IMaterialGetPanel = ServiceContainer.getService(IMaterialGetPanel);
         _loc4_.showPanelWithChangeSet(param1,param2,true,param3);
      }
      
      public function getNewChangeSetId() : int
      {
         var _loc1_:IAmountUpdateService = ServiceContainer.getService(IAmountUpdateService);
         this._lastChangeSetId = _loc1_.getServerMaterialKey();
         return this._lastChangeSetId;
      }
      
      public function addHUDIcon(param1:String, param2:String, param3:InteractiveObject, param4:int, param5:String, param6:int = 0, param7:Function = null, param8:int = -1) : void
      {
         InteractHudHelper.addHud(param1,param2,param3,param4,param5,param6,param7,param8);
      }
      
      public function regHUDTimingTips(param1:MovieClip, param2:Object, param3:String = "interact/hudtips_res", param4:String = "mmo.interacthelper.hud.HudTips_Res") : void
      {
         new InteractHudReminder().regHud(param1,param2,param4,param3);
      }
      
      public function checkAddSceneOpener(param1:*, param2:Function = null, param3:Function = null) : Sprite
      {
         return new InteractSceneOpener().checkAddEt(param1,param2,param3);
      }
      
      public function playMovie(param1:MovieClip, param2:Function = null, param3:Boolean = true, param4:Number = Infinity, param5:Number = Infinity, param6:Boolean = true, param7:Array = null, param8:* = null) : void
      {
         var _loc9_:ITaskHelper = ServiceContainer.getService(ITaskHelper);
         _loc9_.playMovie(param1,param2,param4,param5,param6,param7,param8,param3);
      }
      
      public function loadPlayMovie(param1:String, param2:String, param3:Function = null, param4:int = 0, param5:int = 0, param6:Boolean = true) : *
      {
         var url:String = param1;
         var cls:String = param2;
         var onEnd:Function = param3;
         var x:int = param4;
         var y:int = param5;
         var grayBg:Boolean = param6;
         ProgressFullSprite.show();
         ResScheduler.getTempResource(url,function(param1:MovieClip, param2:ApplicationDomain):*
         {
            var res:MovieClip = param1;
            var domain:ApplicationDomain = param2;
            ProgressFullSprite.close();
            playMovie(res,function():*
            {
               if(onEnd != null)
               {
                  onEnd.apply();
               }
            },true,x,y,grayBg);
         },cls);
      }
      
      public function everySecCountDown(param1:Number, param2:Function = null, param3:Function = null) : void
      {
         new InteractCountDown().startTimer(param1,param3,param2);
      }
      
      public function getLoadingPanelContainer(param1:String, param2:String, param3:Function = null) : Sprite
      {
         return new InteractPanelContainer(param1,param2,param3);
      }
      
      public function getCDPrice(param1:int, param2:Number, param3:int = 1) : int
      {
         var _loc4_:Number = param2 - DateUtil.getServerTime().getTime();
         if(_loc4_ <= 0)
         {
            return 0;
         }
         var _loc5_:Number = 60 * 1000;
         return Math.ceil(_loc4_ / (_loc5_ * param1)) * param3;
      }
      
      public function doSthTheFirstTime(param1:String, param2:Function) : Boolean
      {
         var _loc3_:* = LocalStore.getValue(param1,UserInfo.userName);
         if(_loc3_ == null)
         {
            param2 && param2.apply();
            LocalStore.setValue(param1,1,UserInfo.userName);
            return true;
         }
         return false;
      }
      
      public function openDoubleExpPanel() : void
      {
         var date:Date;
         var month:int;
         var dd:int;
         var closeFunction:Function = null;
         closeFunction = function():void
         {
            expPanel = null;
         };
         if(this.expPanel != null)
         {
            this.expPanel.close();
         }
         date = DateUtil.getServerTime();
         month = date.month;
         dd = date.date;
         this.expPanel = new LastDoubleExpPanel(closeFunction);
         this.expPanel.show();
      }
      
      public function getDateTodayWithhhmmss(param1:String) : Date
      {
         var tmpMs:Number;
         var hhmmss:String = param1;
         var tmpArr:Array = hhmmss.split(":");
         tmpArr.forEach(function(param1:String, param2:int, param3:Array):*
         {
            param3[param2] = int(param1);
         });
         tmpMs = tmpArr.shift() * 60 * 60 * 1000 + tmpArr.shift() * 60 * 1000 + tmpArr.shift() * 1000;
         return new Date(DateUtil.getTodayZeroClockInMs() + tmpMs);
      }
      
      public function showPetGainExpPanel(param1:GainExpInfo, param2:Function = null) : void
      {
         var onGetMaterialUseService:Function = null;
         var gainExpInfo:GainExpInfo = param1;
         var callback:Function = param2;
         onGetMaterialUseService = function(param1:IMaterialUseService, param2:GainExpInfo):void
         {
            var service:IMaterialUseService = param1;
            var gainExpInfo:GainExpInfo = param2;
            ProgressFullSprite.close();
            if(gainExpInfo.state == GainExpState.EXP_ONLY)
            {
               service.showGainExpPanel(gainExpInfo,callback);
            }
            else if(gainExpInfo.state == GainExpState.LEVEL_UP)
            {
               service.showGainExpPanel(gainExpInfo,function():void
               {
                  service.showLevelUpPanel(gainExpInfo,callback);
               });
            }
            else if(gainExpInfo.state == GainExpState.EVOLUTION)
            {
               service.showGainExpPanel(gainExpInfo,function():void
               {
                  service.showLevelUpPanel(gainExpInfo,function():void
                  {
                     service.showEvolutionPanel(gainExpInfo,callback);
                  });
               });
            }
         };
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(IMaterialUseService,onGetMaterialUseService,this,gainExpInfo);
      }
      
      public function enabelHUD(param1:Boolean) : void
      {
         InteractHelperUtil.enabelHUD(param1);
      }
      
      public function checkArmItem(param1:Function, param2:String = "") : void
      {
         var onGetCurBattleItem:Function = null;
         var callback:Function = param1;
         var armStr:String = param2;
         onGetCurBattleItem = function(param1:SocketClientEvent):void
         {
            ProgressFullSprite.close();
            SocketClient.instance.removeEventListener("3_1_1",onGetCurBattleItem);
            var _loc2_:Array = param1.params.cbi;
            var _loc3_:Boolean = ActUtil.getBattleItemOfMaterialInCbi(_loc2_).length > 0 ? true : false;
            callback.apply(null,[_loc3_]);
         };
         ProgressFullSprite.show(false);
         SocketClient.instance.addEventListener("3_1_1",onGetCurBattleItem);
         SocketClient.instance.sendXtMessage("MaterialExtension","3_1_1",null);
      }
      
      public function addGuideArrow(param1:String, param2:Point, param3:Number = 0, param4:String = "foreground", param5:String = "interact/arrow_res", param6:* = "mmo.interacthelper.arrow.Arrow_res") : void
      {
         var _loc7_:String = param4.toLowerCase();
         var _loc8_:* = new ArrowInfo(param1,param2,param3,_loc7_);
         GuideArrow.instance.checkAddArrow(_loc8_,param5,param6);
      }
      
      public function addGuideArrowByKey(param1:String, param2:Boolean = false) : XML
      {
         var xml:XML;
         var layername:String = null;
         var arrowUrl:String = null;
         var arrowCls:String = null;
         var arr:Array = null;
         var point:Point = null;
         var familyService:IFamilyService = null;
         var petparkservice:IPetParkService = null;
         var key:String = param1;
         var needLoadScene:Boolean = param2;
         var newActivityService:INewActivityService = ServiceContainer.getService(INewActivityService);
         if(newActivityService.addArrowByKey(key))
         {
            return null;
         }
         xml = ConfigReader.instance.arrowConfigObj[key];
         if(xml != null)
         {
            layername = xml.@layer != undefined ? xml.@layer : "foreground";
            layername = layername.toLowerCase();
            arrowUrl = xml.@arrowUrl != undefined ? xml.@arrowUrl : "interact/arrow_res";
            arrowCls = xml.@arrowCls != undefined ? xml.@arrowCls : "mmo.interacthelper.arrow.Arrow_res";
            arr = String(xml.@point).split(",");
            point = new Point(parseFloat(arr[0]),parseFloat(arr[1]));
            this.addGuideArrow(xml.@sceneName,point,parseFloat(xml.@rotation),layername,arrowUrl,arrowCls);
            if(needLoadScene)
            {
               if(xml.@sceneName == "farm")
               {
                  ProgressFullSprite.show();
                  ServiceContainer.instance.tryGetService(IFarmService,function onGetService(param1:IFarmService, param2:Object):void
                  {
                     ProgressFullSprite.close();
                     param1.enterFarm(UserInfo.userName);
                  });
               }
               else if(xml.@sceneName == "family")
               {
                  familyService = ServiceContainer.getService(IFamilyService);
                  if(!familyService.hasJoinedFamily)
                  {
                     familyService.showJoinFamily();
                  }
                  else
                  {
                     this._point = point;
                     PlayerManager.getInstance().addEventListener(PlayerManagerEvent.ENTER_ROOM,this.onEnterRoom);
                     familyService.enterFamilyScene(FamilyInfo.familyId,FamilyInfo.familyName,FamilyInfo.level);
                  }
               }
               else if(xml.@sceneName == "petparkscene")
               {
                  petparkservice = ServiceContainer.getService(IPetParkService) as IPetParkService;
                  petparkservice.enterPetPark();
               }
               else
               {
                  SceneManager.getInstance().loadScene(xml.@sceneName);
               }
            }
         }
         return xml;
      }
      
      private function onEnterRoom(param1:PlayerManagerEvent) : void
      {
         if(param1.userName == UserInfo.userName)
         {
            PlayerManager.getInstance().removeEventListener(PlayerManagerEvent.ENTER_ROOM,this.onEnterRoom);
            if(SceneManager.getInstance().loadedSceneInfo.sceneName == "family" && this._point != null)
            {
               PlayerManager.getInstance().myPlayer.jumpTo(this._point.x,430);
               this._point = null;
            }
         }
      }
      
      public function removeGuideArrow() : void
      {
         GuideArrow.instance.removeArrow();
      }
      
      public function addDelayFrameFun(param1:int, param2:Function = null, param3:int = 1, param4:Function = null, param5:Array = null, param6:Array = null, param7:int = 25, param8:* = null, param9:* = null) : void
      {
         var _loc10_:int = 1000 / param7 * param1;
         this.addDelayTimeFun(_loc10_,param2,param3,param4,param5,param6,param8,param9);
      }
      
      public function addDelayTimeFun(param1:Number, param2:Function = null, param3:int = 1, param4:Function = null, param5:Array = null, param6:Array = null, param7:* = null, param8:* = null) : void
      {
         var timer:Timer = null;
         var delayTime:Number = param1;
         var endCallBack:Function = param2;
         var repeatCount:int = param3;
         var repeatCallBack:Function = param4;
         var endParams:Array = param5;
         var repeatParams:Array = param6;
         var endThisObj:* = param7;
         var repeatThisObj:* = param8;
         timer = new Timer(delayTime,repeatCount);
         timer.addEventListener(TimerEvent.TIMER,function onTimerEvent(param1:TimerEvent):void
         {
            if(timer.currentCount == timer.repeatCount)
            {
               timer.stop();
               timer.removeEventListener(TimerEvent.TIMER,onTimerEvent);
               if(endCallBack != null)
               {
                  endCallBack.apply(endThisObj,endParams);
               }
            }
            else if(repeatCallBack != null)
            {
               repeatCallBack.apply(repeatThisObj,repeatParams);
            }
         });
         timer.start();
      }
      
      public function showBuyBallPanel() : void
      {
         var service:IShoppingPanelService = null;
         var panel:MovieClip = null;
         ProgressFullSprite.show();
         ResScheduler.getResource("shoppingpanelres/buyball",function(param1:MovieClip):void
         {
            var dp:MovieClip = param1;
            panel = dp;
            ServiceContainer.tryGetService(IShoppingPanelService,function(param1:IShoppingPanelService, param2:*):void
            {
               ProgressFullSprite.close();
               service = param1;
               service.setupShoppingButtons(dp);
               var _loc3_:BuyBallSetter = new BuyBallSetter(panel);
               _loc3_.show();
               if(NewbieEventDispatcher.getInstance().hasEventListener(NewbieEvent.SHOW_BUY_PETBALL_PANEL))
               {
                  NewbieEventDispatcher.getInstance().dispatchEvent(new NewbieEvent(NewbieEvent.SHOW_BUY_PETBALL_PANEL));
               }
            });
         },"mmo.shoppingpanelres.BuyPetBallPanel");
      }
      
      public function exchangePack(param1:Sprite, param2:ExchangeConfig) : IExchangePacker
      {
         return new ExchangePacker(param1,param2);
      }
      
      public function showPetDetailPanel(param1:String, param2:String, param3:int, param4:int = 4, param5:MovieClip = null, param6:Boolean = true) : void
      {
         new PetDetailsPanel(param4).showPanel(param1,param2,param3,param5,param6);
      }
      
      public function addPetDetails(param1:*, param2:int, param3:Boolean = false, param4:Boolean = true) : void
      {
         new PetDetailsPanel().addPetDetails(param1,param2,param3,param4);
      }
      
      public function addPetDetailsByAttrAndJod(param1:Sprite, param2:int, param3:int, param4:int = 1, param5:int = 1) : void
      {
         new PetDetailsPanel().addPetDetailsByAttrAndJod(param1,param2,param3,param4,param5);
      }
      
      public function addTabPetDetails(param1:Sprite, param2:Array, param3:Array = null, param4:int = 1) : void
      {
         new PetDetailsPanel().addTabPetDetails(param1,param2,param3,param4);
      }
      
      public function addAttribute(param1:Sprite, param2:int, param3:Number = 20, param4:Number = 20, param5:ApplicationDomain = null, param6:Boolean = true, param7:Boolean = true) : void
      {
         AttributeHelper.add(param1,param2,param3,param4,param5,param6,param7);
      }
      
      public function setAttributeView(param1:Sprite, param2:int, param3:Number = 60, param4:ApplicationDomain = null, param5:Boolean = true, param6:Boolean = true, param7:Function = null) : void
      {
         AttributeHelper.setView(param1,param2,param3,param4,param5,param6,param7);
      }
      
      public function setEraView(param1:Sprite, param2:int, param3:Number = 60, param4:ApplicationDomain = null, param5:Boolean = true, param6:Function = null) : void
      {
         EraHelper.setView(param1,param2,param3,param4,param5,param6);
      }
      
      public function addJob(param1:*, param2:Array, param3:Array, param4:Number = 1, param5:ApplicationDomain = null, param6:Boolean = true, param7:Function = null) : void
      {
         JobHelper.add(param1,param2,param3,param4,param5,param6,param7);
      }
      
      public function showTabPetDetailPanel(param1:String, param2:String, param3:Array, param4:Array = null, param5:int = 1) : void
      {
         new PetDetailsPanel().showTabPetDetailPanel(param1,param2,param3,param4,param5);
      }
      
      public function challengeInterfacePack(param1:*) : IChallengeInterface
      {
         return new ChallengeInterfacePacker(param1);
      }
      
      public function showStrangeBuyPanel(param1:Sprite, param2:int, param3:int, param4:Function, param5:int = -1, param6:int = 8, param7:int = 2, param8:Object = null) : void
      {
         var _loc9_:StrangeBuyPael = new StrangeBuyPael(param1,param2,param3,param4,param5,param6,param7,param8);
         _loc9_.showPanel();
      }
      
      public function onGetExchangeInfo(param1:Array, param2:Function) : void
      {
         ExchangeUtil.onGetExchangeInfo(param1,param2);
      }
      
      public function onFormulaExchange(param1:int, param2:int, param3:Function, param4:int = 1, param5:String = "兑换", param6:Object = null) : void
      {
         ExchangeUtil.onFormulaExchange(param1,param2,param3,param4,param5,param6);
      }
      
      public function newAct(param1:Function, param2:int, param3:int, param4:int = 0, param5:Object = null, param6:Boolean = true, param7:HashMap = null, param8:Function = null, param9:Boolean = true) : void
      {
         InteractHelperUtil.newAct(param1,param2,param3,param4,param5,param6,param7,param8,param9);
      }
      
      public function handleErrCode(param1:int, param2:HashMap = null, param3:Object = null, param4:String = null, param5:Function = null, param6:Boolean = true) : Boolean
      {
         return InteractHelperUtil.handleErrCode(param1,param2,param3,param4,param5,param6);
      }
      
      public function handleExtErrCode(param1:Object, param2:Function = null) : Boolean
      {
         return InteractHelperUtil.handleExtErrCode(param1,param2);
      }
      
      public function addSkillTips(param1:Sprite, param2:int) : void
      {
         var mcSkill0:Sprite = null;
         var mcSkill1:Sprite = null;
         var hsicon:Sprite = null;
         var res:Sprite = param1;
         var raceId:int = param2;
         mcSkill0 = res.getChildByName("nskill") as Sprite;
         mcSkill1 = res.getChildByName("uskill") as Sprite;
         hsicon = res.getChildByName("hsicon") as Sprite;
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IBattleConfig,function(param1:IBattleConfig, param2:Object):void
         {
            var _loc7_:SkillDefine = null;
            ProgressFullSprite.close();
            var _loc3_:IPetDictionaryDataService = ServiceContainer.getService(IPetDictionaryDataService) as IPetDictionaryDataService;
            var _loc4_:PetDictionaryDataItem = _loc3_.getDataItemByRaceId(raceId % 10000);
            var _loc5_:SkillDefine = param1.getSkillDefineById(_loc4_.norSkillNo);
            var _loc6_:SkillDefine = param1.getSkillDefineById(_loc4_.ultSkillNo);
            if(hsicon != null)
            {
               _loc7_ = param1.getSkillDefineById(_loc4_.heroSkillNo);
               TipsManager.getInstance().addComplexTips(hsicon,_loc7_.name,_loc7_.description);
            }
            TipsManager.getInstance().addComplexTips(mcSkill0,_loc5_.name,_loc5_.description);
            TipsManager.getInstance().addComplexTips(mcSkill1,_loc6_.name,_loc6_.description);
         });
      }
      
      public function addSkillIcon(param1:Sprite, param2:int, param3:Boolean = true, param4:Number = 0, param5:int = 0, param6:Number = 60, param7:Boolean = true) : void
      {
         if(param3)
         {
            SkillIconHelper.addSkillIcon(param1,param2,SkillIconGroupTypes.NORMAL_SKILL_ICON_TYPE,param4,param5,param6,param7);
         }
         else
         {
            SkillIconHelper.addSkillIcon(param1,param2,SkillIconGroupTypes.UNIQUE_SKILL_ICON_TYPE,param4,param5,param6,param7);
         }
      }
      
      public function addGroupSkillIcon(param1:Sprite, param2:int, param3:Array, param4:Array, param5:Number = 0, param6:int = 0, param7:Number = 60, param8:Boolean = true) : void
      {
         SkillIconHelper.addGroupSkillIcon(param1,param2,param3,param4,param5,param6,param7,param8);
      }
      
      public function clearFiltersWithTips(param1:*, param2:String = null) : void
      {
         if(param1 == null)
         {
            return;
         }
         InteractHelperUtil.clearFiltersWithTips(param1,param2);
      }
      
      public function applyGrayWithTips(param1:*, param2:String = null) : void
      {
         if(param1 == null)
         {
            return;
         }
         InteractHelperUtil.applyGrayWithTips(param1,param2);
      }
      
      public function isInTimePeriod(param1:*, param2:*, param3:* = null) : Boolean
      {
         var _loc4_:Number = Number(DateUtil.getServerTimeInMS());
         var _loc5_:Number = this.getOffsetDay(param3) * 86400000;
         var _loc6_:Number = this.parse2Date(param1).time + _loc5_;
         var _loc7_:Number = this.parse2Date(param2).time + _loc5_;
         if(_loc4_ >= _loc6_ && _loc4_ < _loc7_)
         {
            return true;
         }
         return false;
      }
      
      private function getOffsetDay(param1:* = null) : int
      {
         if(param1 == null)
         {
            return RegionInfo.offsetDay;
         }
         if(param1 is String)
         {
            return RegionInfo.getVersionOffsetDay(param1);
         }
         if(param1 is int)
         {
            return param1;
         }
         return 0;
      }
      
      private function parse2Date(param1:*) : Date
      {
         if(param1 is Number)
         {
            return new Date(param1);
         }
         if(param1 is Date)
         {
            return param1;
         }
         if(param1 is String)
         {
            return this.paresTimeStr2Date(param1);
         }
         throw new Error("strDate不支持的类型：" + typeof param1);
      }
      
      private function paresTimeStr2Date(param1:String) : Date
      {
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         param1 = param1.replace(tabNewLinePattern," ");
         param1 = param1.replace(dblSpacePattern," ");
         var _loc2_:Array = param1.split(" ");
         var _loc3_:String = _loc2_[0];
         param1 = "0:0:0";
         if(_loc2_.length > 1)
         {
            param1 = _loc2_[1];
         }
         var _loc4_:String = this.getSplitDelim(_loc3_);
         var _loc5_:Array = [];
         if(_loc3_.indexOf(":") == -1 && _loc3_.indexOf("-") == -1)
         {
            _loc11_ = int(_loc3_.substr(0,4));
            _loc12_ = int(_loc3_.substr(4,2));
            _loc13_ = int(_loc3_.substr(6,2));
            _loc5_[0] = _loc11_;
            _loc5_[1] = _loc12_;
            _loc5_[2] = _loc13_;
         }
         else
         {
            _loc5_ = _loc3_.split(_loc4_);
         }
         var _loc6_:String = this.getSplitDelim(param1);
         var _loc7_:Array = param1.split(_loc6_);
         var _loc8_:int = 3 - _loc7_.length;
         var _loc9_:int = 0;
         while(_loc9_ < _loc8_)
         {
            _loc7_.push(0);
            _loc9_++;
         }
         return new Date(_loc5_[0],int(_loc5_[1]) - 1,_loc5_[2],_loc7_[0],_loc7_[1],_loc7_[2]);
      }
      
      private function getSplitDelim(param1:String) : String
      {
         var _loc2_:String = ":";
         if(param1.indexOf("-") != -1)
         {
            _loc2_ = "-";
         }
         return _loc2_;
      }
      
      public function setPlayerState(param1:Boolean) : void
      {
         if(param1)
         {
            if(this._myPlayerState == null)
            {
               return;
            }
            this._myPlayerState.recoverMyPlayerState();
            this._myPlayerState = null;
         }
         else
         {
            this._myPlayerState = new MyPlayerState();
            this._myPlayerState.cancelMyPlayerState();
         }
      }
      
      public function addHeroSkillById(param1:Sprite, param2:int, param3:Number = 0, param4:int = 0, param5:Boolean = true, param6:Sprite = null, param7:Boolean = true, param8:Array = null, param9:Function = null) : void
      {
         HeroSkillHelper.addHeroSkillById(param1,param2,param3,param4,param5,param6,param7,param8,param9);
      }
      
      public function setHeroSkillById(param1:Sprite, param2:int, param3:Array = null, param4:Function = null) : void
      {
         HeroSkillHelper.setHeroSkillById(param1,param2,param3,param4);
      }
      
      public function getDefaultHeroSkillId(param1:String, param2:Array) : int
      {
         return HeroSkillHelper.getDefaultHeroSkillId(param1,param2);
      }
      
      public function petUpdatePacker(param1:MovieClip, param2:PetUpdateInfo) : void
      {
         var _loc3_:PetUpdatePacker = PetUpdateFactory.getPetUpdatePacker(param1,param2.type);
         _loc3_.setUpdateInfo(param2);
      }
      
      public function regRankRecordExtItem(param1:Sprite, param2:Object, param3:Boolean = false) : void
      {
         new RankRecordExtItem(param1,param2,param3);
      }
      
      public function addNewSkillIcon(param1:Sprite, param2:int, param3:Boolean = false, param4:int = -1, param5:int = -1, param6:IBattleConfig = null, param7:Sprite = null, param8:NewSkillIconInfo = null, param9:Boolean = true, param10:PetBriefInfo = null, param11:Boolean = true, param12:Boolean = false, param13:Boolean = false, param14:Boolean = false, param15:int = -1, param16:Boolean = false) : void
      {
         var container:Sprite = param1;
         var raceId:int = param2;
         var isShowSummonPanel:Boolean = param3;
         var petId:int = param4;
         var summonedPetRaceId:int = param5;
         var battleConfig:IBattleConfig = param6;
         var mcIcon:Sprite = param7;
         var newSkillIconInfo:NewSkillIconInfo = param8;
         var addSkillTips:Boolean = param9;
         var petBriefInfo:PetBriefInfo = param10;
         var addPsychisSkillTip:Boolean = param11;
         var mini:Boolean = param12;
         var multilFormTip:Boolean = param13;
         var isShowCarryPanel:Boolean = param14;
         var carriedPetRaceId:int = param15;
         var innerTipsAvailable:Boolean = param16;
         try
         {
            NewSkillIconHelper.addSkillIcon(container,raceId,isShowSummonPanel,petId,summonedPetRaceId,battleConfig,mcIcon,newSkillIconInfo,addSkillTips,petBriefInfo,addPsychisSkillTip,mini,multilFormTip,isShowCarryPanel,carriedPetRaceId,innerTipsAvailable);
         }
         catch(e:Error)
         {
            if(ConfigReader.instance.debug)
            {
               throw e;
            }
            throw new Error("[@LegendSkillConfig,msg=\"" + e.message + "\"");
         }
      }
      
      public function setRaceAndJob(param1:int, param2:MovieClip, param3:MovieClip) : void
      {
         RaceAndJobHelper.setRaceAndJob(param1,param2,param3);
      }
      
      public function addUserAvatar(param1:Sprite, param2:String = "6;7", param3:Array = null) : void
      {
         DisplayUtil.clearContainer(param1);
         var _loc4_:IAvatarService = ServiceContainer.getService(IAvatarService) as IAvatarService;
         var _loc5_:IAlbumAvatarProxy = _loc4_.getAlbumAvatarProxy(false);
         var _loc6_:AvatarInfo = new AvatarInfo();
         _loc6_.setAvatarInfoWithString(param2);
         if(param3 != null)
         {
            _loc5_.setAvatarInfoWithCustomParts(_loc6_,param3);
         }
         else
         {
            _loc5_.setAvatarInfo(_loc6_);
         }
         param1.addChild(_loc5_.getSprite());
      }
      
      public function insertMessageBox(param1:int, param2:Number = 0, param3:Boolean = true) : void
      {
         var cdTimes:Array = null;
         var msgId:int = param1;
         var cdMs:Number = param2;
         var needCheckCD:Boolean = param3;
         cdTimes = [];
         if(!needCheckCD)
         {
            cdTimes.push(0);
         }
         else if(cdMs > DateUtil.getServerTimeInMS())
         {
            cdTimes.push(cdMs);
         }
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(IMessageBox,function(param1:IMessageBox, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.insert(msgId,cdTimes);
         });
      }
      
      public function sendXtMsgWithCallback(param1:String, param2:String, param3:Function, param4:Object = null, param5:Boolean = true, param6:HashMap = null, param7:Function = null, param8:Boolean = true) : void
      {
         var onRspn:Function = null;
         var extName:String = param1;
         var cmd:String = param2;
         var callback:Function = param3;
         var params:Object = param4;
         var lockScreen:Boolean = param5;
         var returnCode2ErrMsg:HashMap = param6;
         var failCallback:Function = param7;
         var showOtherBussinessErrMsgDialog:Boolean = param8;
         onRspn = function(param1:SocketClientEvent):void
         {
            if(!shouldAcceptResponse(cmd,params,param1.params))
            {
               return;
            }
            SocketClient.instance.removeEventListener(cmd,onRspn);
            if(lockScreen)
            {
               ProgressFullSprite.close();
            }
            if(param1.params.r != null)
            {
               if(param1.params.r != 1)
               {
                  if(!handleErrCode(param1.params.r,returnCode2ErrMsg,param1.params,null,failCallback,showOtherBussinessErrMsgDialog))
                  {
                     return;
                  }
               }
            }
            InteractUtil.applyCallback(callback,[param1.params]);
         };
         if(lockScreen)
         {
            ProgressFullSprite.show(false);
         }
         SocketClient.instance.addEventListener(cmd,onRspn);
         SocketClient.instance.sendXtMessage(extName,cmd,params);
      }
      
      private function shouldAcceptResponse(param1:String, param2:Object, param3:Object) : Boolean
      {
         var _loc4_:String = ExtMap.getExtNameFromCmd(param1);
         if(_loc4_ == "SimpleActExtension")
         {
            return param2["ai"] == param3["ai"];
         }
         if(param3.hasOwnProperty("_cmd"))
         {
            return param3["_cmd"] == param1;
         }
         return true;
      }
      
      public function setGetPetPanel(param1:Sprite, param2:int, param3:int, param4:int = 5000, param5:Number = 1, param6:Number = 0.9) : void
      {
         GetPetHelper.setRes(param1,param2,param3,param4,param5,param6);
      }
      
      public function showGetPetPanel(param1:Sprite, param2:int, param3:int, param4:Function, param5:int = 5000, param6:int = 0, param7:Number = 1, param8:Number = 0.9, param9:Function = null) : void
      {
         GetPetHelper.show(param1,param2,param3,param4,param5,param6,param7,param8,param9);
      }
      
      public function buyClothesPacker(param1:MovieClip, param2:Boolean = false, param3:int = 3) : IBuyClothesPacker
      {
         return new BuyClothesPacker(param1,param2,param3);
      }
      
      public function getAvatarTipsPanel(param1:String = "6;7", param2:Number = 0.7, param3:String = "interact/avatar_res", param4:String = "mmo.interacthelper.avatar.AvatarTipsPanel_res", param5:Array = null) : Sprite
      {
         var sp:Sprite = null;
         var clothes:String = param1;
         var scale:Number = param2;
         var resUrl:String = param3;
         var resCls:String = param4;
         var skinPosInfos:Array = param5;
         sp = new Sprite();
         LoadResUtil.downloadTempResNoLockHelper(resUrl,resCls,function(param1:MovieClip):void
         {
            var _loc2_:Sprite = param1["container"];
            _loc2_.scaleX = scale;
            _loc2_.scaleY = scale;
            addUserAvatar(_loc2_,clothes,skinPosInfos);
            sp.addChild(param1);
         });
         return sp;
      }
      
      public function addLastWeekLabel(param1:*, param2:Number = 0, param3:Number = 0, param4:int = 1, param5:Number = 1, param6:int = -1) : void
      {
         var panel:* = param1;
         var x:Number = param2;
         var y:Number = param3;
         var type:int = param4;
         var scale:Number = param5;
         var index:int = param6;
         var filePath:String = "interact/lastweeklabel_res";
         var className:String = "mmo.interacthelper.LastWeekLabel";
         className += type;
         LoadResUtil.downloadTempResNoLockHelper(filePath,className,function(param1:MovieClip):void
         {
            var _loc2_:GComponent = null;
            var _loc3_:Sprite = null;
            param1.x = x;
            param1.y = y;
            param1.scaleX = param1.scaleY = scale;
            if(panel is GComponent)
            {
               _loc2_ = panel as GComponent;
               index = index == -1 ? int(_loc2_.numChildren) : index;
               _loc2_.addChildAt(new GObject(param1),index);
            }
            else
            {
               _loc3_ = panel as Sprite;
               index = index == -1 ? _loc3_.numChildren : index;
               _loc3_.addChildAt(param1,index);
            }
         });
      }
      
      public function traceMsg(param1:String) : void
      {
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent("handle_trace",param1));
      }
      
      public function checkSuperGod(param1:PetBriefInfo, param2:int, param3:Array, param4:Function, param5:Function = null, param6:Function = null, param7:Function = null) : void
      {
         var thePet:PetBriefInfo = param1;
         var needSGB:int = param2;
         var raceIdsNotNeedLv100:Array = param3;
         var ok:Function = param4;
         var needToUpgrade:Function = param5;
         var needToBuySGB:Function = param6;
         var needToUpgradeAndBuySGB:Function = param7;
         var isNeedLv100:Function = function(param1:int):Boolean
         {
            if(raceIdsNotNeedLv100 == null)
            {
               return true;
            }
            return raceIdsNotNeedLv100.indexOf(param1) == -1;
         };
         var itemSvc:IItemService = ServiceContainer.getService(IItemService);
         if(itemSvc.getMyItemQuantityById(1186) < needSGB)
         {
            if(Boolean(isNeedLv100(thePet.raceId)) && thePet.level < 100)
            {
               InteractUtil.applyCallback(needToUpgradeAndBuySGB);
            }
            else
            {
               InteractUtil.applyCallback(needToBuySGB);
            }
         }
         else if(Boolean(isNeedLv100(thePet.raceId)) && thePet.level < 100)
         {
            InteractUtil.applyCallback(needToUpgrade);
         }
         else
         {
            ok();
         }
      }
      
      public function openStrategy(param1:int) : void
      {
         StrategyProxy.showStrategy(param1);
      }
      
      public function openConfigStrategy(param1:int, param2:Object = null, param3:Boolean = false) : void
      {
         StrategyProxy.openConfigStrategy(param1,param2,param3);
      }
      
      public function addBuddyBubble(param1:int, param2:Object = null) : void
      {
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent("add_buddy_bubble",{
            "type":param1,
            "extParams":param2
         }));
      }
      
      public function removeBuddyBubble(param1:int) : void
      {
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent("remove_buddy_bubble",{"type":param1}));
      }
      
      public function showTypeFilterWithClose(param1:Function, param2:Function = null, param3:Function = null) : BaseFilter
      {
         var _loc4_:BaseFilter = new TypeFilter(true,param1,null,param2,param3);
         _loc4_.showPanel();
         return _loc4_;
      }
      
      public function showTypeFilterWithoutClose(param1:Function, param2:Sprite = null, param3:int = 0, param4:Boolean = false, param5:Number = 0, param6:Number = 0, param7:Function = null, param8:Function = null) : BaseFilter
      {
         var _loc9_:BaseFilter = new TypeFilter(false,param1,param2,param7,param8,param3,param4,param5,param6);
         _loc9_.showPanel();
         return _loc9_;
      }
      
      public function showAttrFilterWithClose(param1:Function, param2:Function = null, param3:Function = null) : BaseFilter
      {
         var _loc4_:BaseFilter = new AttrFilter(true,param1,null,param2,param3);
         _loc4_.showPanel();
         return _loc4_;
      }
      
      public function showAttrFilterWithoutClose(param1:Function, param2:Sprite = null, param3:int = 0, param4:Boolean = false, param5:Number = 0, param6:Number = 0, param7:Function = null, param8:Function = null) : BaseFilter
      {
         var _loc9_:BaseFilter = new AttrFilter(false,param1,param2,param7,param8,param3,param4,param5,param6);
         _loc9_.showPanel();
         return _loc9_;
      }
      
      public function showJobFilterWithClose(param1:Function, param2:Function = null, param3:Function = null) : BaseFilter
      {
         var _loc4_:BaseFilter = new JobFilter(true,param1,null,param2,param3);
         _loc4_.showPanel();
         return _loc4_;
      }
      
      public function showJobFilterWithoutClose(param1:Function, param2:Sprite = null, param3:int = 0, param4:Boolean = false, param5:Number = 0, param6:Number = 0, param7:Function = null, param8:Function = null) : BaseFilter
      {
         var _loc9_:BaseFilter = new JobFilter(false,param1,param2,param7,param8,param3,param4,param5,param6);
         _loc9_.showPanel();
         return _loc9_;
      }
      
      public function handlePetSign(param1:int, param2:*, param3:Number = 0, param4:Number = 0, param5:Number = 1) : void
      {
         PetSignHelper.setPetSign(param1,param2,param3,param4,param5);
      }
      
      public function getQRCodeImg(param1:String, param2:int, param3:uint = 0, param4:uint = 16777215) : BitmapData
      {
         var resultBits:Array;
         var i:int;
         var bmpd:BitmapData;
         var h:int;
         var whitepixel:Boolean = false;
         var result:Object = null;
         var w:int = 0;
         var content:String = param1;
         var imgSize:int = param2;
         var imgColor:uint = param3;
         var bgColor:uint = param4;
         return null;
         resultBits = new Array(result.getWidth());
         i = 0;
         while(i < result.getWidth())
         {
            resultBits[i] = result._get(i,0);
            i++;
         }
         bmpd = new BitmapData(imgSize,imgSize,false,39168);
         h = 0;
         while(h < bmpd.height)
         {
            w = 0;
            while(w < bmpd.width)
            {
               whitepixel = result._get(w,h) == 0;
               if(whitepixel)
               {
                  bmpd.setPixel(w,h,bgColor);
               }
               else
               {
                  bmpd.setPixel(w,h,imgColor);
               }
               w++;
            }
            h++;
         }
         return bmpd;
      }
      
      public function getDefaultPsychicsSkillId(param1:String, param2:Array) : int
      {
         return HeroSkillHelper.getDefaultPsychicsSkillId(param1,param2);
      }
      
      public function regMyDiamondRes(param1:*, param2:Function = null) : void
      {
         new DiamondHelper(param1,param2);
      }
      
      public function talk(param1:XML, param2:Object, param3:Function = null) : void
      {
         var npcSvc:INpcService = null;
         var actionsF:Object = null;
         var ted:TaskEventDispatcher = null;
         var onTaskAction:Function = null;
         var onEndNpcTalk:Function = null;
         var xml:XML = param1;
         var actions:Object = param2;
         var callback:Function = param3;
         npcSvc = forSvc(INpcService);
         actionsF = null;
         var callbackF:Function = null;
         if(actions != null)
         {
            if(actions is String)
            {
               actionsF = {};
               actionsF[actions as String] = callback;
            }
            else if(actions is Function)
            {
               callbackF = actions as Function;
            }
            else
            {
               actionsF = actions;
            }
         }
         else
         {
            callbackF = callback;
         }
         if(actionsF != null)
         {
            ted = TaskEventDispatcher.instance;
            onTaskAction = function(param1:TaskEvent):*
            {
               var _loc2_:String = param1.params["action"];
               if(actionsF.hasOwnProperty(_loc2_))
               {
                  ted.removeEventListener(TaskEvent.ON_TASK_ACTION,onTaskAction);
                  actionsF[_loc2_]();
               }
            };
            ted.addEventListener(TaskEvent.ON_TASK_ACTION,onTaskAction);
         }
         else if(callbackF != null)
         {
            onEndNpcTalk = function(param1:NpcServiceEvent):*
            {
               npcSvc.removeEventListener(NpcServiceEvent.ON_END_NPC_TALK,onEndNpcTalk);
               callbackF();
            };
            npcSvc.addEventListener(NpcServiceEvent.ON_END_NPC_TALK,onEndNpcTalk);
         }
         npcSvc.showNpcPanelFreelyByXml(xml,-1);
      }
   }
}

