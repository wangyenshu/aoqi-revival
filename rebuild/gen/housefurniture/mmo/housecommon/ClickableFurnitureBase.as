// LATER: decompiled from the live house/housefurnitureservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.housecommon
{
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.house.IHouseService;
   import mmo.interfaces.house.houseinterfaces.item.IExtendableItem;
   import mmo.interfaces.house.houseinterfaces.item.MaterialLayoutInfo;
   
   public class ClickableFurnitureBase extends Sprite implements IExtendableItem
   {
      
      private var isEdit:Boolean;
      
      protected var houseService:IHouseService = ServiceContainer.getService(IHouseService) as IHouseService;
      
      public function ClickableFurnitureBase()
      {
         super();
      }
      
      public function init(param1:MaterialLayoutInfo) : void
      {
         if(this.canOpenOthers() || Boolean(this.houseService.isMyHouse))
         {
            this.addEventListener(MouseEvent.CLICK,this.onClick,true);
            this.buttonMode = true;
         }
      }
      
      public function set editState(param1:Boolean) : void
      {
         this.isEdit = param1;
      }
      
      protected function onClickWhenNotEdting() : void
      {
      }
      
      protected function canOpenOthers() : Boolean
      {
         return false;
      }
      
      protected function onClickOtherWhenNotEdting() : void
      {
      }
      
      protected function addTips(param1:String) : void
      {
         TipsManager.getInstance().addTips(this,param1);
      }
      
      private function onClick(param1:MouseEvent) : void
      {
         param1.stopImmediatePropagation();
         if(this.isEdit)
         {
            return;
         }
         if(this.houseService.isMyHouse)
         {
            this.onClickWhenNotEdting();
         }
         else
         {
            this.onClickOtherWhenNotEdting();
         }
      }
      
      public function dispose() : void
      {
         this.removeEventListener(MouseEvent.CLICK,this.onClick,true);
      }
   }
}

