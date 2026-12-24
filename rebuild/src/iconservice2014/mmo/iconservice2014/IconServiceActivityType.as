package mmo.iconservice2014
{
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.events.IEventDispatcher;
   import mmo.common.GlobalVariable;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.icon.IIconService;
   import mmo.interfaces.icon.IconInfo;
   import mmo.loader.layer.LayerManager;
   
   public class IconServiceActivityType extends IconServiceBase
   {
      
      private var _iconService:IIconService = ServiceContainer.getService("IconServiceRightTop") as IIconService;
      
      public function IconServiceActivityType(param1:IEventDispatcher = null)
      {
         super();
      }
      
      override protected function addAllIcon(param1:Array) : void
      {
         var _loc2_:Array = null;
         if(GlobalVariable.instance.getVar("SHOW_ACTIVITY_TYPE_ICON"))
         {
            for each(_loc2_ in param1)
            {
               this.addOneRowIcon(_loc2_);
            }
         }
      }
      
      private function addOneRowIcon(param1:Array) : void
      {
         var _loc4_:IconInfo = null;
         var _loc5_:InteractiveObject = null;
         var _loc2_:Sprite = this._iconService.getIconByKey("ACTIVITY_TYPE_ICON") as Sprite;
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = param1[_loc3_] as IconInfo;
            _loc5_ = _loc4_.icon as InteractiveObject;
            _loc5_.x = _loc2_.x;
            _loc5_.y = _loc2_.y + (_loc3_ + 1) * 60;
            LayerManager.getBaseControl().addChild(_loc5_);
            TipsManager.getInstance().removeTips(_loc5_);
            this.addTips(_loc5_,_loc4_.tips,45,-5);
            _loc3_++;
         }
         GlobalVariable.instance.setVar("ACTIVITY_TYPE_ICON_QUANTITY",param1.length);
      }
   }
}

