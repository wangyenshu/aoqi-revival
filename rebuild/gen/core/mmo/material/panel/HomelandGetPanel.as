// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.material.panel.strategy.DefaultShowStrategy;
   import mmo.material.panel.strategy.GetHomelandItemStrategy;
   
   public class HomelandGetPanel extends MaterialPanelBase
   {
      
      public function HomelandGetPanel()
      {
         super(new GetHomelandItemStrategy(),new DefaultShowStrategy());
      }
      
      override protected function initPanel() : void
      {
         var _loc1_:String = "家园装扮中";
         var _loc2_:MovieClip = MovieClip(content.getChildByName("ct"));
         while(_loc2_.numChildren > 0)
         {
            _loc2_.removeChildAt(0);
         }
         _loc2_.addChild(this.data.view);
         if(DisplayObject(this.data.view).width > 53 || DisplayObject(this.data.view).height > 53)
         {
            DisplayUtil.scaleDisplay(this.data.view,53,53);
         }
         DisplayUtil.middleDisplay(this.data.view,53,53);
         TextField(content.getChildByName("txt")).text = this.data.mName + " 已经放入你的" + _loc1_;
      }
   }
}

