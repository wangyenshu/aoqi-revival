// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.material.panel.strategy.GetViewStrategy;
   import mmo.material.panel.strategy.TipsShowStrategy;
   
   public class ItemGetTips extends MaterialPanelBase
   {
      
      public function ItemGetTips()
      {
         super(new GetViewStrategy(),new TipsShowStrategy());
      }
      
      override protected function initPanel() : void
      {
         this.content.addFrameScript(14,this.onFrame14);
         this.content.addFrameScript(17,this.onFrame17);
         this.content.addFrameScript(25,this.onFrame25);
         this.content.addFrameScript(26,this.onFrame25);
         this.content.addFrameScript(36,this.onFrame25);
         this.content.addFrameScript(59,this.onFrame60);
      }
      
      private function onFrame14() : void
      {
         var _loc1_:MovieClip = this.content.getChildByName("item") as MovieClip;
         while(_loc1_.numChildren > 0)
         {
            _loc1_.removeChildAt(0);
         }
         _loc1_.addChild(data.view);
         var _loc2_:Rectangle = new Rectangle();
         _loc2_.size = new Point(30,30);
         DisplayUtil.align(data.view,_loc2_);
      }
      
      private function onFrame17() : void
      {
         var _loc1_:TextField = this.content.getChildByName("tName") as TextField;
         _loc1_.text = data.mName;
      }
      
      private function onFrame25() : void
      {
         var _loc1_:TextField = this.content.getChildByName("tNum") as TextField;
         _loc1_.text = data.num.toString();
      }
      
      private function onFrame60() : void
      {
         ModalDialogManager.getInstance().removeModalDialog(content);
         content.stop();
         this.onClose(true);
      }
   }
}

