// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.material.panel.strategy.DefaultShowStrategy;
   import mmo.material.panel.strategy.GetViewStrategy;
   
   public class FossilItemGetPanel extends MaterialPanelBase
   {
      
      private static const ATTRIBUTE_FOSSIL:Array = [2000,3000,4000,5000,6000];
      
      public function FossilItemGetPanel()
      {
         super(new GetViewStrategy(),new DefaultShowStrategy());
      }
      
      override protected function initPanel() : void
      {
         var _loc2_:String = null;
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
         if(ATTRIBUTE_FOSSIL.indexOf(this.data.mid) != -1)
         {
            _loc2_ = "你已获得" + this.data.num.toString() + "个未鉴定化石，快去孵化吧！";
         }
         else
         {
            _loc2_ = this.data.num.toString() + " 个 " + this.data.mName + " 已经放入你的考古宝箱中";
         }
         TextField(content.getChildByName("txt")).text = _loc2_;
      }
   }
}

