// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.ui
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.aoqiguide.guide.AoqiGuide_Phase2;
   import mmo.aoqiguide.guide.IGuide;
   import mmo.aoqiguide.helper.AQGDateHelper;
   import mmo.common.InstanceUtil;
   import mmo.common.ModalDialog;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IService;
   import mmo.interfaces.IShowPanel;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.family.IFamilyService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.navigate.INavigateService;
   import mmo.interfaces.newactivity.INewActivityService;
   import mmo.interfaces.petpackage.IPetPackage;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;
   
   public class TipsPanel extends Sprite
   {
      
      private static const GO_TO_HIT_MONSTER_PAGE_ID:int = 10;
      
      private var _mainPanel:Sprite;
      
      private var _resName:String;
      
      private var _clsName:String;
      
      private var clickHelper:ClickHelper;
      
      private var interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper) as IInteractHelper;
      
      private var bms:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService);
      
      private var _pageId:int;
      
      public function TipsPanel(param1:String, param2:String)
      {
         super();
         this._resName = param1;
         this._clsName = param2;
         var _loc3_:String = this._clsName.split(".")[2];
         this._pageId = parseInt(_loc3_.slice(7));
      }
      
      public function showPanel() : void
      {
         ProgressFullSprite.show();
         ResScheduler.getResource(this._resName,function(param1:Sprite):void
         {
            ProgressFullSprite.close();
            startShow(param1);
         },this._clsName);
      }
      
      private function startShow(param1:Sprite) : void
      {
         var doInPeriod:Function = null;
         var funcDisplayTxt:Function = null;
         var panel:Sprite = param1;
         doInPeriod = function(param1:Boolean):void
         {
            var _loc2_:int = param1 ? 1 : 2;
            MovieClip(_mainPanel["mcActivityTip"]).gotoAndStop(_loc2_);
         };
         funcDisplayTxt = function(param1:String):void
         {
            if(MovieClip(_mainPanel["mcActivityTip"]).currentFrame == 1)
            {
               _mainPanel["mcActivityTip"]["txtDate"].text = param1;
            }
         };
         this._mainPanel = panel;
         this.addChild(panel);
         this.initListeners();
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(this);
         AQGDateHelper.doHandleIsInTimePeriod(doInPeriod);
         AQGDateHelper.getDateStr(funcDisplayTxt);
      }
      
      private function initListeners() : void
      {
         this.clickHelper = new ClickHelper(this._mainPanel);
         this.clickHelper.regClickFunc("btnClose",this.onClose);
         this.clickHelper.regRegexFunc("btnGo_*",this.onGo);
         this.clickHelper.regRegexFunc("btnArrow_[A-z]+",this.onClickArrow);
         this.clickHelper.regClickFunc("btnTaige",this.onTaige);
         this.clickHelper.regClickFunc("btnLiuyan",this.onLiuyan);
         this.clickHelper.regClickFunc("btnPackage",this.onPackage);
         this.clickHelper.regClickFunc("btnVip",this.onVip);
         this.clickHelper.regRegexFunc("btnBuy_*",this.onBuy);
         this.clickHelper.regClickFunc("btnHowUseItem",this.onHowUseItem);
         this.clickHelper.regClickFunc("btnNewGift",this.onNewGift);
      }
      
      private function onTaige() : void
      {
         this.onClose();
         var _loc1_:IGuide = new AoqiGuide_Phase2();
         _loc1_.guide();
      }
      
      private function onLiuyan() : void
      {
         var _loc1_:INewActivityService = ServiceContainer.getService(INewActivityService);
         _loc1_.loadAndInitNormalActivity("findlongyantogether");
      }
      
      private function onHowUseItem() : void
      {
         ProgressFullSprite.show();
         ResScheduler.getResource("aoqiguideres/aoqiguidehow9",function(param1:Sprite):*
         {
            ProgressFullSprite.close();
            var _loc2_:SimpleButton = param1.getChildByName("btnFamily") as SimpleButton;
            var _loc3_:SimpleButton = param1.getChildByName("btnToBeVIP") as SimpleButton;
            var _loc4_:SimpleButton = param1.getChildByName("btnShop") as SimpleButton;
            _loc2_.addEventListener(MouseEvent.CLICK,onClickFamily);
            _loc3_.addEventListener(MouseEvent.CLICK,onToBeVip);
            _loc4_.addEventListener(MouseEvent.CLICK,onShop);
            NewDialogWithCallback.showCustomDialog(param1);
         },"mmo.aoqiguide.HowToUseUpGradePanel_res");
      }
      
      private function onNewGift() : void
      {
         var onGotInfo:Function = null;
         onGotInfo = function(param1:Boolean, param2:Boolean, param3:int):void
         {
            var tipRes:MovieClip = null;
            var helper:* = undefined;
            var hasGetResult:Boolean = param1;
            var canGetResult:Boolean = param2;
            var prizeIdResult:int = param3;
            if(canGetResult)
            {
               onClose();
               CommonEventDispatcher.instance.dispatchEvent(new CommonEvent("show_five_gift_panel",{}));
            }
            else
            {
               tipRes = InstanceUtil.getInstance("mmo.aoqiguide.NewGiftTipsRes3",ApplicationDomain.currentDomain) as MovieClip;
               NewDialogWithCallback.showCustomDialog(tipRes,null);
               helper = new ClickHelper(tipRes);
               helper.regRegexFunc("btnArrow_[A-z]+",function(param1:String):*
               {
                  ModalDialog.closeDialog(tipRes,true);
                  var _loc2_:String = param1.split("_")[1];
                  onClose();
                  AoqiGuideManager.instance.dismissMainPanel();
                  interactHelper.addGuideArrowByKey(_loc2_,true);
               });
            }
         };
         CommonEventDispatcher.instance.dispatchEvent(new CommonEvent("getinfo_five_gift",{"callback":onGotInfo}));
      }
      
      private function onClickFamily(param1:MouseEvent) : void
      {
         var _loc2_:IFamilyService = ServiceContainer.getService(IFamilyService) as IFamilyService;
         _loc2_.showJoinFamily();
      }
      
      private function onToBeVip(param1:MouseEvent) : void
      {
         this.onVip();
      }
      
      private function onShop(param1:MouseEvent) : void
      {
         var evt:MouseEvent = param1;
         ProgressFullSprite.show();
         ServiceContainer.tryGetService("RmbShoppingMallService",function(param1:IShowPanel, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.showPanel();
         });
      }
      
      private function onBuy(param1:String) : void
      {
         var _loc2_:* = param1.split("_");
         this.bms.showBuySingleMaterialPanel(_loc2_[1],_loc2_[2]);
      }
      
      private function onVip() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(INavigateService,function(param1:INavigateService, param2:Object):void
         {
            ProgressFullSprite.close();
            param1.goToVip();
         });
      }
      
      private function onPackage() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IPetPackage,this.onGetPetpackage,this);
      }
      
      private function onGetPetpackage(param1:IService, param2:Object) : void
      {
         ProgressFullSprite.close();
         if(!SceneManager.getInstance().isLoading)
         {
            IPetPackage(param1).show();
         }
      }
      
      private function onClose() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this);
      }
      
      private function onGo(param1:String) : void
      {
         this.onClose();
         AoqiGuideManager.instance.dismissMainPanel();
         var _loc2_:Array = param1.split("_");
         SceneManager.getInstance().loadScene(_loc2_[1]);
         if(_loc2_.length > 2)
         {
            this.interactHelper.addGuideArrow(_loc2_[1],new Point(parseFloat(_loc2_[2]),parseFloat(_loc2_[3])),parseFloat(_loc2_[4]));
         }
      }
      
      private function onClickArrow(param1:String) : *
      {
         var _loc2_:String = param1.split("_")[1];
         this.onClose();
         this.interactHelper.addGuideArrowByKey(_loc2_,true);
      }
   }
}

