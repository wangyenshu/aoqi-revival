// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.ui
{
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.utils.getDefinitionByName;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.common.AlignType;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.buymaterial.IBuyMaterialService;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.navigate.INavigateService;
   
   public class HighPanel extends PanelBase
   {
      
      private const CLS_NAME:String = "mmo.aoqiguide.HighPanel_res";
      
      private var presentIds:Array = [91,75,74,73,68,94,64];
      
      public function HighPanel()
      {
         super(this.CLS_NAME);
      }
      
      override protected function initPanel() : void
      {
         super.initPanel();
         regClickListener("btnMainPanel",this.onMainPanel);
         regClickListener("btnVip",this.onVip);
         regRegexListener("guide[0-9]",this.onGuide);
         this.initPresents();
      }
      
      private function onGuide(param1:String) : void
      {
         var _loc2_:int = parseInt(param1.charAt(5));
         var _loc3_:Array = [[0,1,2,3],[4],[5,6],[7]];
         var _loc4_:HighGuidePanel = new HighGuidePanel("mmo.aoqiguide.HighGuidePanel" + _loc2_ + "_res",this,_loc3_[_loc2_]);
         _loc4_.showPanel();
      }
      
      private function initPresents() : void
      {
         var _loc2_:SimpleButton = null;
         var _loc3_:Class = null;
         var _loc4_:Sprite = null;
         var _loc1_:int = 0;
         while(_loc1_ < this.presentIds.length)
         {
            _loc2_ = panel["present" + _loc1_];
            _loc3_ = getDefinitionByName("mmo.aoqiguide.HighPanelTips" + _loc1_ + "_res") as Class;
            _loc4_ = new _loc3_();
            TipsManager.getInstance().addCustomTips(_loc2_,_loc4_);
            _loc2_.addEventListener(MouseEvent.CLICK,this.onClickPresent);
            _loc1_++;
         }
      }
      
      private function onClickPresent(param1:MouseEvent) : void
      {
         var _loc2_:String = SimpleButton(param1.currentTarget).name;
         var _loc3_:int = parseInt(_loc2_.charAt(7));
         var _loc4_:IBuyMaterialService = ServiceContainer.getService(IBuyMaterialService) as IBuyMaterialService;
         _loc4_.showBuySingleMaterialPanel(MaterialTypes.TYPE_PACK,this.presentIds[_loc3_]);
      }
      
      private function onMainPanel() : void
      {
         this.dismiss();
         AoqiGuideManager.instance.showMainPanel();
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
      
      override public function dismiss() : void
      {
         var _loc2_:SimpleButton = null;
         var _loc1_:int = 0;
         while(_loc1_ < this.presentIds.length)
         {
            _loc2_ = panel["present" + _loc1_];
            _loc2_.removeEventListener(MouseEvent.CLICK,this.onClickPresent);
            _loc1_++;
         }
         super.dismiss();
      }
      
      override protected function addToStage() : void
      {
         ModalDialogManager.getInstance().addModalDialogWithChangLayer(panel,AlignType.NONE);
      }
   }
}

