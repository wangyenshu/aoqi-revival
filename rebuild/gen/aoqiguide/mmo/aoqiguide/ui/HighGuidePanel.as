// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.ui
{
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.getDefinitionByName;
   import mmo.common.AlignType;
   import mmo.common.ProgressFullSprite;
   import mmo.common.user.FamilyInfo;
   import mmo.common.utils.panel.PanelEffect;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.family.FamilyMemberType;
   import mmo.interfaces.family.IFamilyService;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.kingroad.IKingRoadService;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.item.IItemService;
   import mmo.interfaces.material.item.Item;
   import mmo.interfaces.navigate.INavigateService;
   import mmo.play.scene.SceneManager;
   
   public class HighGuidePanel extends Sprite
   {
      
      private var _highPanel:HighPanel;
      
      private var _tipsArray:Array = [];
      
      private var _mainPanel:Sprite;
      
      private var clickHelper:ClickHelper;
      
      private var buyMaterialService:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService) as IBuyMaterialService;
      
      private var interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper) as IInteractHelper;
      
      private var presentIds:Array = [91,75,74,73,68,94,64,108];
      
      public function HighGuidePanel(param1:String, param2:HighPanel, param3:Array)
      {
         super();
         this._highPanel = param2;
         this._tipsArray = param3;
         var _loc4_:Class = getDefinitionByName(param1) as Class;
         this._mainPanel = new _loc4_();
         this.addChild(this._mainPanel);
         this.init();
      }
      
      public function showPanel() : void
      {
         ModalDialogManager.getInstance().addModalDialog(this,AlignType.MIDDLE_CENTER,PanelEffect.NONE,false,0,0,true);
      }
      
      private function init() : void
      {
         this.clickHelper = new ClickHelper(this._mainPanel);
         this.clickHelper.regClickFunc("btnClose",this.onClose);
         this.clickHelper.regRegexFunc("btnGo_*",this.onGo);
         this.clickHelper.regClickFunc("btnFamily",this.onFamily);
         this.clickHelper.regClickFunc("btnVip",this.onVip);
         this.clickHelper.regClickFunc("btnKing",this.onKing);
         this.initTips();
      }
      
      private function onKing() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.instance.tryGetService(IKingRoadService,function(param1:IKingRoadService, param2:Object):*
         {
            ProgressFullSprite.close();
            param1.showKingRoadMap();
         });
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
      
      private function onGo(param1:String) : void
      {
         this.onClose();
         this._highPanel.dismiss();
         var _loc2_:Array = param1.split("_");
         SceneManager.getInstance().loadScene(_loc2_[1]);
         if(_loc2_.length > 2)
         {
            this.interactHelper.addGuideArrow(_loc2_[1],new Point(parseFloat(_loc2_[2]),parseFloat(_loc2_[3])),parseFloat(_loc2_[4]));
         }
      }
      
      private function onFamily() : void
      {
         var _loc1_:IFamilyService = ServiceContainer.getService(IFamilyService) as IFamilyService;
         if(FamilyInfo.memberType == FamilyMemberType.NOT_FAMILY_MEMBER)
         {
            _loc1_.showJoinFamily();
         }
         else
         {
            _loc1_.enterFamilyScene(FamilyInfo.familyId,FamilyInfo.familyName,FamilyInfo.level);
         }
      }
      
      private function onClose() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(this);
      }
      
      private function initTips() : void
      {
         var _loc3_:SimpleButton = null;
         var _loc4_:Class = null;
         var _loc5_:Sprite = null;
         var _loc6_:IItemService = null;
         var _loc7_:Item = null;
         var _loc1_:int = 0;
         while(_loc1_ < this._tipsArray.length)
         {
            _loc3_ = this._mainPanel["present" + this._tipsArray[_loc1_]];
            _loc4_ = getDefinitionByName("mmo.aoqiguide.HighPanelTips" + this._tipsArray[_loc1_] + "_res") as Class;
            _loc5_ = new _loc4_();
            TipsManager.getInstance().addCustomTips(_loc3_,_loc5_);
            _loc3_.addEventListener(MouseEvent.CLICK,this.onClickPresent);
            _loc1_++;
         }
         var _loc2_:Sprite = this._mainPanel["item329"];
         if(_loc2_ != null)
         {
            _loc6_ = ServiceContainer.getService(IItemService) as IItemService;
            _loc7_ = _loc6_.getItemById(329);
            TipsManager.getInstance().addComplexTips(_loc2_,_loc7_.name,_loc7_.description);
            _loc2_.addEventListener(MouseEvent.CLICK,this.onClickItem329);
            _loc2_.buttonMode = true;
         }
      }
      
      private function onClickItem329(param1:MouseEvent) : void
      {
         this.buyMaterialService.showBuySingleMaterialPanel(MaterialTypes.ITEM,329);
      }
      
      private function onClickPresent(param1:MouseEvent) : void
      {
         var _loc2_:String = SimpleButton(param1.currentTarget).name;
         var _loc3_:int = parseInt(_loc2_.charAt(7));
         this.buyMaterialService.showBuySingleMaterialPanel(MaterialTypes.TYPE_PACK,this.presentIds[_loc3_]);
      }
   }
}

