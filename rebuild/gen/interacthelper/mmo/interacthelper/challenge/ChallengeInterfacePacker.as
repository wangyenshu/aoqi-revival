// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.challenge
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import mmo.common.DateUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.aoqi.packer.ISetResPacker;
   import mmo.common.aoqi.packer.SetGResPacker;
   import mmo.common.aoqi.packer.SetResPacker;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interacthelper.strategy.StrategyProxy;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.familytalk.IFamilyTalkService;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.interacthelper.IChallengeInterface;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.league.ILeagueService;
   import mmo.interfaces.pet.ride.IRideService;
   import mmo.interfaces.pet.ride.IRideServiceV2;
   import mmo.interfaces.petpackage.IPetPackage;
   import mmo.interfaces.petwarehouse.IPetWarehouseService;
   import mmo.interfaces.relation.IRelationService;
   import mmo.interfaces.robot.data.IRobotDataService;
   import mmo.interfaces.robot.data.RobotDataEvent;
   import mmo.interfaces.shoot.IShootService;
   import mmo.interfaces.team.ITeamService;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;
   
   public class ChallengeInterfacePacker extends EventDispatcher implements IChallengeInterface
   {
      
      private var _robotData:IRobotDataService;
      
      private var _res:*;
      
      private var _setResPacker:ISetResPacker;
      
      private var _clickHelper:ClickHelper;
      
      private var _VWResInfoUrl:String = null;
      
      private var _VWResInfoCls:String = null;
      
      public function ChallengeInterfacePacker(param1:*)
      {
         super();
         this._res = param1;
         this._clickHelper = new ClickHelper(this._res);
         this._setResPacker = param1 is GComponent ? new SetGResPacker(param1) : new SetResPacker(param1);
         this._setResPacker.enabledThrowError = true;
         this.initClickHelper();
         this.initializeFamilyTalk();
         this.initializeShootPanle();
         if(DateUtil.isAfterTimeWithDelayClose("20260515 02:00:00"))
         {
            this.initializePetHouse();
         }
         if(this._setResPacker.getChild("btnVipHeal") != null)
         {
            this._robotData = ServiceContainer.getService(IRobotDataService);
            this._robotData.addEventListener(RobotDataEvent.FREE_HEAL,this.onFreeHeal);
         }
         (this._res as IEventDispatcher).addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         this.setbtnArsenalUnable();
      }
      
      private function setbtnArsenalUnable() : void
      {
         if(this._setResPacker.getChild("btnArsenal") != null)
         {
            this._setResPacker.setVisible("btnArsenal",false);
         }
      }
      
      private function initializePetHouse() : void
      {
         var placeHolder:* = undefined;
         placeHolder = this._setResPacker.getChild("btnVipPetHouse");
         if(placeHolder == null && this._res is GComponent)
         {
            placeHolder = this.findChildByName(this._res,"btnVipPetHouse");
         }
         if(placeHolder == null)
         {
            return;
         }
         ServiceContainer.tryGetService(IPetWarehouseService,function(param1:IPetWarehouseService, param2:Object):void
         {
            var _loc3_:* = undefined;
            var _loc4_:Rectangle = null;
            var _loc5_:* = undefined;
            var _loc6_:Number = 1;
            if(_res is GComponent)
            {
               _loc3_ = param1.getCommonPetHouseFreeTipsG();
               placeHolder.ensureBoundsCorrect();
               _loc5_ = (placeHolder as GObject).parent as GComponent;
               _loc4_ = new Rectangle((placeHolder as GObject).x,(placeHolder as GObject).y,(placeHolder as GObject).width,(placeHolder as GObject).height);
               (_loc5_ as GComponent).addChild(_loc3_ as GComponent);
               _loc6_ = placeHolder.width / 60;
            }
            else
            {
               _loc3_ = param1.getCommonPetHouseFreeTips();
               _loc5_ = (placeHolder as DisplayObject).parent as DisplayObjectContainer;
               _loc4_ = (placeHolder as DisplayObject).getBounds(_loc5_);
               (_loc5_ as DisplayObjectContainer).addChild(_loc3_);
            }
            _loc3_.scaleX = _loc3_.scaleY = _loc6_;
            _loc3_.x = _loc4_.x;
            _loc3_.y = _loc4_.y;
         });
      }
      
      private function findChildByName(param1:GComponent, param2:String) : GComponent
      {
         var _loc4_:GComponent = null;
         var _loc5_:GComponent = null;
         if(Boolean(param1) && param1.name == param2)
         {
            return param1;
         }
         var _loc3_:int = 0;
         while(_loc3_ < param1.numChildren)
         {
            _loc4_ = param1.getChildAt(_loc3_) as GComponent;
            if(!(!_loc4_ || !_loc4_.visible))
            {
               _loc5_ = this.findChildByName(_loc4_,param2);
               if(_loc5_)
               {
                  return _loc5_;
               }
            }
            _loc3_++;
         }
         return null;
      }
      
      private function onRemoved(param1:Event) : void
      {
         (this._res as IEventDispatcher).removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoved);
         if(this._robotData != null)
         {
            this._robotData.removeEventListener(RobotDataEvent.FREE_HEAL,this.onFreeHeal);
            this._robotData = null;
         }
      }
      
      private function onFreeHeal(param1:RobotDataEvent) : void
      {
      }
      
      private function initClickHelper() : void
      {
         this._clickHelper.regClickFunc("btnPackage",this.onPackage);
         this._clickHelper.regClickFunc("btnEquip",this.onEquip);
         this._clickHelper.regClickFunc("btnFormation",this.onFormation);
         this._clickHelper.regClickFunc("btnBossFormation",this.onFormation);
         this._clickHelper.regClickFunc("btnPetWareHouse",this.showPetWareHouse);
         this._clickHelper.regClickFunc("btnVipPetHouse",this.showVipPetHouse);
         this._clickHelper.regClickFunc("btnVipHeal",this.showVipHeal);
         this._clickHelper.regClickFunc("btnBuyBall",this.onBuyBall);
         this._clickHelper.regClickFunc("btnHeal",this.onHeal);
         this._clickHelper.regRegexFunc("btnStrategy_[0-9]*",this.onStrategy);
         this._clickHelper.regClickFunc("btnArsenal",this.onArsenal);
         this._clickHelper.regClickFunc("btnRidePet",this.onRidePet);
         this._clickHelper.regClickFunc("btnPetRelation",this.onPetRelation);
      }
      
      private function onHeal() : void
      {
         var teamService:ITeamService = ServiceContainer.getService(ITeamService);
         if(teamService.getMyTeam() != null)
         {
            teamService.healPet();
            return;
         }
         ServiceContainer.tryGetService(IPetPackage,function(param1:IPetPackage, param2:Object):void
         {
            param1.healMyPets();
         });
      }
      
      private function onBuyBall() : void
      {
         var _loc1_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         _loc1_.showBuyBallPanel();
      }
      
      private function initializeFamilyTalk() : void
      {
         var _loc1_:* = this._setResPacker.getChild("btnFamilyTalk");
         if(_loc1_ == null)
         {
            return;
         }
         var _loc2_:IFamilyTalkService = ServiceContainer.getService(IFamilyTalkService);
         var _loc3_:MovieClip = _loc2_.getNoticeMc();
         if(this._res is GComponent)
         {
            (this._res as GComponent).removeChild(_loc1_ as GObject);
            (this._res as GComponent).addChild(new GObject(_loc3_));
            _loc3_.x = (_loc1_ as DisplayObject).x;
            _loc3_.y = (_loc1_ as DisplayObject).y;
         }
         else
         {
            (this._res as DisplayObjectContainer).removeChild(_loc1_ as DisplayObject);
            (this._res as DisplayObjectContainer).addChild(_loc3_);
            _loc3_.x = (_loc1_ as DisplayObject).x;
            _loc3_.y = (_loc1_ as DisplayObject).y;
         }
         TipsManager.getInstance().addTips(_loc3_,"家族聊天");
      }
      
      private function initializeShootPanle() : void
      {
         var _loc1_:* = this._setResPacker.getChild("btnShootPlace");
         if(_loc1_ == null)
         {
            return;
         }
         var _loc2_:IShootService = ServiceContainer.getService(IShootService) as IShootService;
         var _loc3_:Sprite = _loc2_.getShootButton();
         if(this._res is GComponent)
         {
            _loc3_.x = (_loc1_ as GComponent).x;
            _loc3_.y = (_loc1_ as GComponent).y;
            (this._res as GComponent).addChild(new GObject(_loc3_));
            (this._res as GComponent).removeChild(_loc1_ as GObject);
            return;
         }
         _loc3_.x = (_loc1_ as DisplayObject).x;
         _loc3_.y = (_loc1_ as DisplayObject).y;
         (this._res as DisplayObjectContainer).addChild(_loc3_);
         (this._res as DisplayObjectContainer).removeChild(_loc1_ as DisplayObject);
      }
      
      private function onPackage() : void
      {
         var onGetPetpackage:Function = null;
         onGetPetpackage = function(param1:IService, param2:Object):void
         {
            if(!SceneManager.getInstance().isLoading)
            {
               IPetPackage(param1).show();
            }
         };
         ServiceContainer.instance.tryGetService(IPetPackage,onGetPetpackage,this);
      }
      
      private function onEquip() : void
      {
         var _loc1_:IFormationService = ServiceContainer.getService(IFormationService) as IFormationService;
         _loc1_.showMainPanel(false);
      }
      
      private function onFormation() : void
      {
         var _loc1_:IFormationService = ServiceContainer.getService(IFormationService) as IFormationService;
         _loc1_.showMainPanelFlexibly();
      }
      
      private function onBossFormation() : void
      {
         var _loc1_:IFormationService = ServiceContainer.getService(IFormationService) as IFormationService;
         _loc1_.showMainPanelFlexibly();
      }
      
      private function showPetWareHouse() : void
      {
         ServiceContainer.tryGetService(IPetWarehouseService,function onGetService(param1:IPetWarehouseService, param2:Object):void
         {
            param1.show();
         },this);
      }
      
      private function showVipPetHouse() : void
      {
         if(DateUtil.isAfterTimeWithDelayClose("20260515 02:00:00"))
         {
            this.showPetWareHouse();
            return;
         }
         this.getVipHealAndWarehouseTip(function(param1:MovieClip):*
         {
            var _loc2_:IRobotDataService = ServiceContainer.getService(IRobotDataService) as IRobotDataService;
            _loc2_.vipWarehouseWithTipPanel(param1);
         });
      }
      
      private function showVipHeal() : void
      {
         this.getVipHealAndWarehouseTip(function(param1:MovieClip):*
         {
            var _loc2_:IRobotDataService = ServiceContainer.getService(IRobotDataService) as IRobotDataService;
            _loc2_.vipHealWithTipPanel(param1);
         });
      }
      
      private function onStrategy(param1:String) : void
      {
         var _loc2_:int = int(param1.split("_")[1]);
         StrategyProxy.showStrategy(_loc2_);
      }
      
      private function getVipHealAndWarehouseTip(param1:Function) : void
      {
         var onGetRes:Function = null;
         var callback:Function = param1;
         onGetRes = function(param1:MovieClip, param2:ApplicationDomain):void
         {
            ProgressFullSprite.close();
            callback.apply(null,[param1]);
         };
         if(this._VWResInfoUrl == null || this._VWResInfoUrl == "")
         {
            callback.apply(null,[null]);
            return;
         }
         ProgressFullSprite.show(false);
         ResScheduler.getTempResource(this._VWResInfoUrl,onGetRes,this._VWResInfoCls);
      }
      
      private function onArsenal() : void
      {
         var _loc1_:ILeagueService = ServiceContainer.getService(ILeagueService);
         _loc1_.showArsenal();
      }
      
      private function onRidePet() : void
      {
         var _loc1_:IRideServiceV2 = ServiceContainer.getService(IRideService);
         _loc1_.showMainPanel();
      }
      
      private function onPetRelation() : void
      {
         var _loc1_:IRelationService = ServiceContainer.getService(IRelationService);
         _loc1_.showTeamListPanel();
      }
      
      public function addVipHealAndWarehouseResInfo(param1:String, param2:String) : void
      {
         this._VWResInfoUrl = param1;
         this._VWResInfoCls = param2;
      }
      
      public function regClickFunc(param1:String, param2:Function, param3:* = null, param4:Array = null) : void
      {
         this._clickHelper.regClickFunc(param1,param2,param3,param4);
      }
   }
}

