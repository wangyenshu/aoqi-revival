// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.MovieClip;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.material.panel.strategy.DefaultShowStrategy;
   import mmo.material.panel.strategy.GetViewStrategy;
   
   public class GuardStoneGetPanel extends MaterialPanelBase
   {
      
      public function GuardStoneGetPanel()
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
         DisplayUtil.scaleDisplay(this.data.view,60,60);
         TextField(content.getChildByName("txt")).text = "恭喜你！获得 " + this.data.num.toString() + " 个 " + this.data.mName + " 守护石！";
      }
   }
}

