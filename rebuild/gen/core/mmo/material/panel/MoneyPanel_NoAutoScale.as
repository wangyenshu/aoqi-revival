// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.panel.floatpanel.FloatPanelManager;
   import mmo.material.panel.strategy.GetViewStrategy_NoAutoScale;
   import mmo.material.panel.strategy.ShowMoneyStrategy;
   import mmo.util.component.artnumber.ArtNumberManager;
   
   public class MoneyPanel_NoAutoScale extends MaterialPanelBase
   {
      
      public function MoneyPanel_NoAutoScale()
      {
         super(new GetViewStrategy_NoAutoScale(),new ShowMoneyStrategy());
      }
      
      override protected function initPanel() : void
      {
         var _loc1_:MovieClip = this.content.getChildByName("mcMoney") as MovieClip;
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ <= 5)
         {
            _loc2_.push(_loc1_.getChildByName("t" + _loc3_));
            _loc3_++;
         }
         ArtNumberManager.setNumber(_loc2_,data.num,false);
         this.showMoneyPanel();
      }
      
      private function showMoneyPanel() : void
      {
         var midMoney:MovieClip;
         var midMovieClip:MovieClip;
         if(content == null)
         {
            return;
         }
         midMoney = this.content.getChildByName("mcMoney") as MovieClip;
         Sprite(midMoney["container"]).addChild(data.view);
         midMovieClip = content as MovieClip;
         midMovieClip.addFrameScript(midMovieClip.totalFrames - 1,function():void
         {
            FloatPanelManager.getInstance().removeFloatPanel(content);
            DisplayUtil.stopAndRemove(content);
            onClose(true);
         });
      }
   }
}

