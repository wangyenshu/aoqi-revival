// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.material.panel.strategy.DefaultShowStrategy;
   import mmo.material.panel.strategy.GetViewStrategy;
   
   public class PetEggGetPanel extends MaterialPanelBase
   {
      
      private static const VIEW_WIDTH:Number = 53;
      
      public function PetEggGetPanel()
      {
         super(new GetViewStrategy(),new DefaultShowStrategy());
      }
      
      override protected function initPanel() : void
      {
         var _loc1_:MovieClip = MovieClip(content.getChildByName("ct"));
         while(_loc1_.numChildren > 0)
         {
            _loc1_.removeChildAt(0);
         }
         _loc1_.addChild(this.data.view);
         if(DisplayObject(this.data.view).width > VIEW_WIDTH || DisplayObject(this.data.view).height > VIEW_WIDTH)
         {
            DisplayUtil.scaleDisplay(this.data.view,VIEW_WIDTH,VIEW_WIDTH);
         }
         DisplayUtil.middleDisplay(this.data.view,VIEW_WIDTH,VIEW_WIDTH);
         var _loc2_:TextField = content.getChildByName("txt") as TextField;
         _loc2_.text = this.data.num.toString() + " 个 " + this.data.mName + " 已经放入你的背包中";
      }
   }
}

