// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.dialog.tip
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.common.NumberUtil;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.utils.panel.PanelEvent;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsHelper;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.money.MoneyType;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.region.Translator;
   
   public class TipsWorkPanel extends InteractDialogBase
   {
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper);
      
      private var artNumHash:HashMap;
      
      private var data:TipsBaseModel;
      
      private var frameHash:HashMap;
      
      private var moneyservice:IMoneyService = ServiceContainer.getService(IMoneyService) as IMoneyService;
      
      private var txtDiamond:TextField;
      
      private var txtGold:TextField;
      
      private var txtOwnDiamond:TextField;
      
      private var txtOwnGold:TextField;
      
      private var type:int;
      
      private var userInfoHash:HashMap;
      
      public function TipsWorkPanel(param1:String, param2:String, param3:TipsBaseModel = null)
      {
         super(param1,param2);
         needAutoAddExtClick = true;
         if(param3 != null)
         {
            this.data = param3;
         }
         else
         {
            this.data = new TipsBaseModel();
         }
         this.artNumHash = this.data.getArtNumHash();
         this.type = this.data.type;
         this.userInfoHash = this.data.getTextsHash();
         this.frameHash = this.data.getFrameHash();
      }
      
      public function setArtNum(param1:String, param2:int) : TipsWorkPanel
      {
         if(_res[param1] != null)
         {
            this.toSetArtNum(param1,param2);
         }
         return this;
      }
      
      public function setUserNum(param1:String, param2:int) : TipsWorkPanel
      {
         this.setUserText(param1,param2.toString());
         return this;
      }
      
      public function setUserText(param1:String, param2:String) : TipsWorkPanel
      {
         this.userInfoHash.add(param1,param2);
         return this;
      }
      
      override public function show(param1:Boolean = true, param2:int = 4) : void
      {
         super.show(param1,param2);
      }
      
      override protected function addLisenters() : void
      {
         super.addLisenters();
         ModalDialogManager.getInstance().addEventListener(PanelEvent.WINDOW_ACTIVATED,this.onWindowActivated);
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regClickFunc("btnOk",this.onOk);
         _clickHelper.regClickFunc("btnCancel",this.onCancel);
         _clickHelper.regClickFunc("btnOneKey",this.onOneKey);
         this.initUserClickFunc();
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         super.initComponent(param1);
         _res.gotoAndStop(this.type);
         TipsHelper.addSingleConainerMaterialsTips(this._res,true);
         this.txtGold = _res["txtGold"];
         this.txtOwnGold = _res["txtOwnGold"];
         this.txtDiamond = _res["txtDiamond"];
         this.txtOwnDiamond = _res["txtOwnDiamond"];
         this._interactHelper.challengeInterfacePack(_res);
         this.update();
      }
      
      protected function onWindowActivated(param1:PanelEvent) : void
      {
         if(param1.params["window"] != this)
         {
            return;
         }
         this.update();
      }
      
      override protected function addToStage() : void
      {
         var _loc1_:IAntiAddiction = null;
         super.addToStage();
         if(this.data.attachTireTipObj != null)
         {
            if(Boolean(this.data.attachTireTipObj["isAdd"]))
            {
               _loc1_ = ServiceContainer.getService(IAntiAddiction);
               _loc1_.addTiredTip2Container(this._res,this.data.attachTireTipObj["pos"]);
            }
         }
      }
      
      override protected function removeLisenters() : void
      {
         super.removeLisenters();
         ModalDialogManager.getInstance().removeEventListener(PanelEvent.WINDOW_ACTIVATED,this.onWindowActivated);
      }
      
      private function getDiamondNum() : int
      {
         var _loc1_:IMoneyService = ServiceContainer.getService(IMoneyService) as IMoneyService;
         return _loc1_.getMoneyByMoneytpye(MoneyType.DIAMOND);
      }
      
      private function getGoldNum() : int
      {
         var _loc1_:IMoneyService = ServiceContainer.getService(IMoneyService) as IMoneyService;
         return _loc1_.getMoneyByMoneytpye(MoneyType.NORMAL_JIN_BI);
      }
      
      private function initUserClickFunc() : void
      {
         var _loc1_:String = null;
         var _loc2_:Function = null;
         for each(_loc1_ in this.data.getUserFuncHash().getKeys())
         {
            _loc2_ = this.data.getUserFuncHash().getValue(_loc1_);
            if(_loc2_ != null && _loc2_.length != 0)
            {
               _clickHelper.regRegexFunc(_loc1_,_loc2_);
            }
            else
            {
               _clickHelper.regClickFunc(_loc1_,_loc2_);
            }
         }
      }
      
      private function onCancel() : void
      {
         close();
         if(this.data.cancelCallback != null)
         {
            this.data.cancelCallback.apply();
         }
      }
      
      private function onOk() : void
      {
         if(this.data.needGold != 0)
         {
            if(this.getGoldNum() < this.data.needGold)
            {
               NewDialogWithCallback.showNotEnoughGoldDialog(null);
               return;
            }
         }
         if(this.data.needDiamond != 0)
         {
            if(this.getDiamondNum() < this.data.needDiamond)
            {
               NewDialogWithCallback.showNotEnoughDiamondDialog(null,this.data.needDiamond);
               return;
            }
         }
         close();
         if(this.data.okCallback != null)
         {
            this.data.okCallback.apply();
         }
      }
      
      private function onOneKey() : void
      {
         close();
         if(this.data.oneKeyCallback != null)
         {
            this.data.oneKeyCallback.apply();
         }
      }
      
      private function setFrame(param1:String, param2:int) : void
      {
         if(_res[param1] == null)
         {
            return;
         }
         MovieClip(_res[param1]).gotoAndStop(param2);
      }
      
      private function setTexts(param1:TextField, param2:String) : void
      {
         if(param1 == null)
         {
            return;
         }
         param1.text = Translator.translate(param2);
      }
      
      private function toSetArtNum(param1:String, param2:int) : void
      {
         var _loc3_:Sprite = _res[param1];
         NumberUtil.instance.setArtNum(_loc3_,param2);
      }
      
      private function update() : void
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:String = null;
         this.setTexts(this.txtGold,this.data.needGold.toString());
         this.setTexts(this.txtOwnGold,this.getGoldNum().toString());
         this.setTexts(this.txtDiamond,this.data.needDiamond.toString());
         this.setTexts(this.txtOwnDiamond,this.getDiamondNum().toString());
         var _loc1_:Array = this.userInfoHash.getKeys();
         for each(_loc2_ in _loc1_)
         {
            this.setTexts(_res[_loc2_],this.userInfoHash.getValue(_loc2_));
         }
         _loc3_ = this.artNumHash.getKeys();
         for each(_loc4_ in _loc3_)
         {
            this.setArtNum(_loc4_,this.artNumHash.getValue(_loc4_));
         }
         _loc5_ = this.frameHash.getKeys();
         for each(_loc6_ in _loc5_)
         {
            this.setFrame(_loc6_,this.frameHash.getValue(_loc6_));
         }
      }
   }
}

