// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import mmo.common.EventBinder;
   import mmo.common.InstanceUtil;
   import mmo.common.ModalDialog;
   import mmo.common.NumberUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.custom.NotEnoughDiamondDialog_Panel;
   import mmo.common.eventdispatcher.CommonEvent;
   import mmo.common.eventdispatcher.CommonEventDispatcher;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.IService;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.interfaces.survey.ISurvey;
   import mmo.interfaces.wealthmanager.IWealthManagerService;
   import mmo.loader.scheduler.ResScheduler;
   
   internal class NotEnoughDiamondDialog
   {
      
      private static const NOTENOUGH_DIAMOND_DIALOG_RES:String = "mmo.common.dialog.NotEnoughDiamondDialog_Res";
      
      private static const NOT_LIMIT_CHARGE_DIAMOND:int = 1;
      
      private static const LIMIT_CHARGE_DIAMOND:int = 2;
      
      private var _closeFun:Function;
      
      private var _costDiamond:int;
      
      private var _useDiamondType:int;
      
      public function NotEnoughDiamondDialog()
      {
         super();
      }
      
      public function showDialog(param1:Function, param2:int = -1, param3:int = 1) : void
      {
         var closeFunc:Function = param1;
         var costDiamond:int = param2;
         var useDiamondType:int = param3;
         this._closeFun = closeFunc;
         this._costDiamond = costDiamond;
         this._useDiamondType = useDiamondType;
         if(ApplicationDomain.currentDomain.hasDefinition(NOTENOUGH_DIAMOND_DIALOG_RES))
         {
            this.showNewDiamondHandler();
         }
         else
         {
            ProgressFullSprite.show(false);
            ResScheduler.getResource("library_res/common_res_notenoughdiamond",function(param1:*):void
            {
               ProgressFullSprite.close();
               showNewDiamondHandler();
            });
         }
      }
      
      private function showNewDiamondHandler() : void
      {
         var dialogRes:Sprite;
         var panel:Sprite;
         var ch:ClickHelper;
         var needExchangeDiamond:int = 0;
         var totalDiamonds:int = 0;
         var dialog:ModalDialog = null;
         var moneyService:IMoneyService = ServiceContainer.getService(IMoneyService);
         if(this._useDiamondType == NOT_LIMIT_CHARGE_DIAMOND)
         {
            totalDiamonds = int(moneyService.getMoneyByMoneytpye(MoneyType.DIAMOND));
         }
         else
         {
            totalDiamonds = int(moneyService.getMoneyByMoneytpye(MoneyType.RECHARGE_DIAMOND));
         }
         needExchangeDiamond = this._costDiamond - totalDiamonds;
         needExchangeDiamond = needExchangeDiamond <= 0 ? 0 : needExchangeDiamond;
         dialogRes = InstanceUtil.getInstance(NOTENOUGH_DIAMOND_DIALOG_RES,ApplicationDomain.currentDomain);
         panel = new NotEnoughDiamondDialog_Panel(dialogRes,this._closeFun) as Sprite;
         dialog = ModalDialog.getCustomDialog(panel);
         ch = new ClickHelper(panel);
         ch.setStateButtonEnbale(false);
         new EventBinder(panel).bind(CommonEventDispatcher.instance,"ON_WEALTH_EXCHANGE_UPDATE",function(param1:CommonEvent):*
         {
            if(_closeFun != null)
            {
               _closeFun();
            }
            dialog.close();
         });
         ch.regClickFunc("btnCharge",function():void
         {
            doSomeStatics(23298,23304);
            onExchageDiamondPanel();
         });
         ch.regRegexFunc("btnGetService_[A-z]+(_[0-9]+)*",function onClickGetService(param1:String):void
         {
            getService(param1);
         });
         dialog.show();
      }
      
      private function showDiamondHandler() : void
      {
      }
      
      private function doSomeStatics(param1:int, param2:int) : void
      {
         var _loc3_:ISurvey = ServiceContainer.getService(ISurvey);
         if(this._costDiamond == -1)
         {
            if(param2 != -1)
            {
               _loc3_.sendStatisticsInTwoMin(param2);
            }
         }
         else if(param1 != -1)
         {
            _loc3_.sendStatisticsInTwoMin(param1);
         }
      }
      
      private function setNotEnoughDiamondPanel(param1:Sprite, param2:int, param3:int) : void
      {
         var mcExchange:MovieClip = null;
         var txtNeedExchangeDiamond:TextField = null;
         var spNeedExchangeDiamond:Sprite = null;
         var txtAobi:TextField = null;
         var txtMyTotalDiamonds:TextField = null;
         var numAobi:Number = NaN;
         var panel:Sprite = param1;
         var needExchangeDiamond:int = param2;
         var totalDiamonds:int = param3;
         mcExchange = panel["mcExchange"];
         if(needExchangeDiamond <= 0)
         {
            mcExchange.gotoAndStop(1);
         }
         else
         {
            mcExchange.gotoAndStop(2);
            txtNeedExchangeDiamond = mcExchange["txtNeedExchangeDiamond"];
            spNeedExchangeDiamond = mcExchange["spNeedExchangeDiamond"];
            txtAobi = mcExchange["txtAobi"];
            txtMyTotalDiamonds = mcExchange["txtMyTotalDiamonds"];
            txtNeedExchangeDiamond.text = needExchangeDiamond.toString();
            txtMyTotalDiamonds.text = totalDiamonds.toString();
            numAobi = Math.ceil(needExchangeDiamond / 10);
            if(Boolean(txtAobi))
            {
               txtAobi.text = numAobi.toString();
            }
            spNeedExchangeDiamond.mouseEnabled = false;
            spNeedExchangeDiamond.mouseChildren = false;
            NumberUtil.instance.setArtNum(spNeedExchangeDiamond,numAobi * 10,true,true);
         }
         mcExchange["mcCharge"].gotoAndStop(1);
         ServiceContainer.tryGetService(IWealthManagerService,function(param1:IWealthManagerService, param2:Object):*
         {
            param1.updateDirectChargeWeeklyLimit(mcExchange["mcCharge"]);
         });
      }
      
      private function onExchageDiamondPanel() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(IWealthManagerService,function(param1:IWealthManagerService, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.showExchange();
         });
      }
      
      private function getService(param1:String) : void
      {
         var serviceName:String;
         var values:Array = null;
         var extParamsName:String = null;
         var functionName:String = null;
         var targetName:String = param1;
         values = targetName.split("_");
         extParamsName = values[3];
         if(extParamsName == "clearAll")
         {
            ModalDialogManager.getInstance().clearAll();
         }
         serviceName = values[1];
         functionName = values[2];
         ProgressFullSprite.show(false);
         ServiceContainer.tryGetService(serviceName,function(param1:IService, param2:Object):void
         {
            ProgressFullSprite.close();
            var _loc3_:Function = param1[functionName] as Function;
            var _loc4_:Array = [];
            if(extParamsName == "clearAll")
            {
               _loc4_ = values.concat().splice(4,values.length - 1);
            }
            else
            {
               _loc4_ = values.concat().splice(3,values.length - 1);
            }
            _loc3_.apply(null,_loc4_);
         });
      }
   }
}

