// REBUILT from the later baseservice/iconservice.swf (decompiled; the 2014 copy is lost), with the
// places of the 2014 HUD: a January 2014 game screenshot (image 98 of
// interactext/spshieldfrog/frogcollectchipgame_res.swf) shows the icon slots, four at the top left
// (x 5, 70, 135, 200) and three at the top right left of the 周刊 book (x 693, 758, 824), 55 wide,
// 65 apart, from y 12.
package mmo.iconservice2014
{
   import flash.display.InteractiveObject;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.icon.IconInfo;
   import mmo.loader.layer.LayerManager;
   
   public class IconServiceRightTop extends IconServiceBase
   {
      
      public function IconServiceRightTop()
      {
         super();
      }
      
      override protected function addAllIcon(param1:Array) : void
      {
         var _loc2_:Array = null;
         for each(_loc2_ in param1)
         {
            this.addOneRowIcon(_loc2_);
         }
      }
      
      private function addOneRowIcon(param1:Array) : void
      {
         var _loc4_:IconInfo = null;
         var _loc5_:InteractiveObject = null;
         var _loc6_:int = 0;
         var _loc2_:Number = IconServiceConfig.RIGHT_TOP_EDGE;
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = param1[_loc3_] as IconInfo;
            _loc5_ = _loc4_.icon as InteractiveObject;
            _loc6_ = _loc4_.isFixWidthValidate() ? int(_loc4_.fixWidth) : int(IconServiceConfig.ICON_WIDTH);
            _loc5_.x = _loc2_ - _loc6_;
            _loc5_.y = IconServiceConfig.STAGE_GAP_HEIGHT + IconServiceConfig.ICON_SPACE * _loc4_.row;
            LayerManager.getBaseControl().addChild(_loc5_);
            TipsManager.getInstance().removeTips(_loc5_);
            if(_loc3_ == 0)
            {
               this.addTips(_loc5_,_loc4_.tips,-45,-5);
            }
            else
            {
               this.addTips(_loc5_,_loc4_.tips,45,-5);
            }
            _loc2_ -= _loc6_ + IconServiceConfig.ICON_GAP_WIDTH;
            _loc3_++;
         }
      }
   }
}

