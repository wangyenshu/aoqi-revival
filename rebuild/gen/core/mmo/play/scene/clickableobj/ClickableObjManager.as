// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.clickableobj
{
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import flash.utils.getTimer;
   import mmo.common.GlobalVariable;
   import mmo.interfaces.IDispose;
   import mmo.play.player.movable.IMovable;
   import mmo.play.scene.helper.ClickedSymbolHelper;
   
   public final class ClickableObjManager implements IDispose
   {
      
      private static const MOUSE_CLICK_INTERVAL:int = 500;
      
      private var _clickObjList:Object;
      
      private var _controlItem:IMovable;
      
      private var _mouseClickTime:int;
      
      private var _curClickObj:DisplayObject;
      
      private var _initPlayerPt:Point;
      
      public function ClickableObjManager()
      {
         super();
         this._clickObjList = {};
         this._mouseClickTime = 0;
      }
      
      public function setControlItem(param1:IMovable) : void
      {
         this._controlItem = param1;
         this._initPlayerPt = new Point(this._controlItem.x,this._controlItem.y);
      }
      
      public function get curClickObject() : DisplayObject
      {
         return this._curClickObj;
      }
      
      public function addClickableObj(param1:DisplayObject, param2:DisplayObject) : void
      {
         this._clickObjList[param1.name] = param2;
         param1.addEventListener(MouseEvent.CLICK,this.onClickEntrance,false,0,true);
      }
      
      public function dispose() : void
      {
         this._clickObjList = null;
      }
      
      public function resetControlItem() : void
      {
         GlobalVariable.instance.setVar("will_click_and_open_new_act",false);
         if(this._controlItem != null)
         {
            this._controlItem.jumpTo(this._initPlayerPt.x,this._initPlayerPt.y);
         }
      }
      
      private function onClickEntrance(param1:MouseEvent) : void
      {
         param1.stopImmediatePropagation();
         if(this._controlItem == null)
         {
            return;
         }
         var _loc2_:uint = uint(getTimer());
         if(this._mouseClickTime > 0)
         {
            if(_loc2_ - this._mouseClickTime < MOUSE_CLICK_INTERVAL)
            {
               return;
            }
         }
         this._mouseClickTime = _loc2_;
         var _loc3_:DisplayObject = param1.currentTarget as DisplayObject;
         var _loc4_:DisplayObject = this._clickObjList[_loc3_.name] as DisplayObject;
         if(_loc4_ == null)
         {
            return;
         }
         var _loc5_:Object = null;
         _loc5_ = this._controlItem.walkTo(_loc4_.x,_loc4_.y);
         if(_loc5_ != null)
         {
            ClickedSymbolHelper.addClickedSymbol();
            this._curClickObj = _loc4_;
         }
      }
   }
}

