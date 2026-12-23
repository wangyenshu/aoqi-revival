// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.text.TextField;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.panel.helper.ClickHelper;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.nicknamecard.INickNameCard;
   import mmo.material.panel.strategy.DefaultShowStrategy;
   import mmo.material.panel.strategy.GetViewStrategy;
   
   public class NickNameCardGetPanel extends MaterialPanelBase
   {
      
      public function NickNameCardGetPanel()
      {
         super(new GetViewStrategy(),new DefaultShowStrategy());
      }
      
      override public function showPanel(param1:MaterialPanelData, param2:Function) : void
      {
         super.showPanel(param1,param2);
      }
      
      override protected function initPanel() : void
      {
         var _loc1_:MovieClip = MovieClip(content.getChildByName("ct"));
         while(_loc1_.numChildren > 0)
         {
            _loc1_.removeChildAt(0);
         }
         var _loc2_:DisplayObject = this.data.view;
         _loc2_.scaleX = 2.6;
         _loc2_.scaleY = 2.6;
         _loc1_.addChild(_loc2_);
         TextField(content.getChildByName("txt")).text = data.mName;
         var _loc3_:ClickHelper = new ClickHelper(content);
         _loc3_.regClickFunc("btnOpen",this.btnOpen);
      }
      
      private function btnOpen() : void
      {
         ProgressFullSprite.show();
         ServiceContainer.tryGetService(INickNameCard,function(param1:INickNameCard, param2:Object):void
         {
            onClose(true);
            ModalDialogManager.getInstance().clearAll();
            ProgressFullSprite.close();
            param1.showMainPanel();
         });
      }
   }
}

