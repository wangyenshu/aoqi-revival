// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.material.panel.strategy.DefaultShowStrategy;
   import mmo.material.panel.strategy.GetViewStrategy;
   
   public class StarGodGetPanel extends MaterialPanelBase
   {
      
      public function StarGodGetPanel()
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
         if(DisplayObject(this.data.view).width > 53 || DisplayObject(this.data.view).height > 53)
         {
            DisplayUtil.scaleDisplay(this.data.view,53,53);
         }
         DisplayUtil.middleDisplay(this.data.view,53,53);
         TextField(content.getChildByName("txt")).text = "一个" + this.data.num.toString() + "级的" + this.data.mName + "星神已经放入你的星神背包";
      }
   }
}

