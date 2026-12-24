// REBUILT from the later baseservice/iconservice.swf (decompiled; the 2014 copy is lost), with the
// places of the 2014 HUD: a January 2014 game screenshot (image 98 of
// interactext/spshieldfrog/frogcollectchipgame_res.swf) shows the icon slots, four at the top left
// (x 5, 70, 135, 200) and three at the top right left of the 周刊 book (x 693, 758, 824), 55 wide,
// 65 apart, from y 12. The right column
// starts above the 2014 指引 star (y 310, not 400).
package mmo.iconservice2014
{
   import flash.display.InteractiveObject;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.icon.IconInfo;
   import mmo.loader.layer.LayerManager;
   
   public class IconServiceRightSide extends IconServiceBase
   {
      
      public function IconServiceRightSide()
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
         var _loc3_:IconInfo = null;
         var _loc4_:InteractiveObject = null;
         var _loc5_:Number = NaN;
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_] as IconInfo;
            _loc4_ = _loc3_.icon as InteractiveObject;
            _loc4_.y = 310 - IconServiceConfig.STAGE_GAP_HEIGHT - _loc4_.height - _loc2_ * (_loc4_.height + IconServiceConfig.ICON_GAP_HEIGHT);
            _loc5_ = IconServiceConfig.STAGE_GAP_WIDTH + IconServiceConfig.ICON_HEIGHT / 2 - _loc4_.width * _loc4_.scaleX / 2;
            _loc4_.x = 908 - _loc5_ + IconServiceConfig.ICON_SPACE * _loc3_.row;
            LayerManager.getBaseControl().addChild(_loc4_);
            TipsManager.getInstance().removeTips(_loc4_);
            this.addTips(_loc4_,_loc3_.tips,45,-5);
            _loc2_++;
         }
      }
   }
}

