// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.helper
{
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import mmo.loader.layer.LayerManager;
   
   public class MouseOverShowAndHideHelper
   {
      
      private var _showDobj:DisplayObject;
      
      private var _toShowDobjs:Array;
      
      private var _canShow:Boolean = true;
      
      public function MouseOverShowAndHideHelper(param1:DisplayObject, param2:Array, param3:Boolean = true)
      {
         super();
         this._showDobj = param1;
         this._toShowDobjs = param2;
         if(param3)
         {
            this._showDobj.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOver);
            this._showDobj.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOut);
         }
      }
      
      public function set canShow(param1:Boolean) : void
      {
         this._canShow = param1;
         if(!this._canShow)
         {
            this.hide();
         }
      }
      
      private function onMouseOver(param1:MouseEvent) : void
      {
         if(!this._canShow)
         {
            return;
         }
         if(Boolean(this._toShowDobjs[0].visible))
         {
            return;
         }
         this.show();
         LayerManager.stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
      }
      
      private function onMouseMove(param1:MouseEvent) : void
      {
         var _loc3_:DisplayObject = null;
         var _loc2_:Boolean = true;
         for each(_loc3_ in this._toShowDobjs)
         {
            if(_loc3_.visible && _loc3_.hitTestPoint(param1.stageX,param1.stageY))
            {
               _loc2_ = false;
               break;
            }
         }
         if(_loc2_)
         {
            LayerManager.stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
            this.hide();
         }
      }
      
      private function onMouseOut(param1:MouseEvent) : void
      {
         var _loc3_:DisplayObject = null;
         var _loc2_:Boolean = true;
         for each(_loc3_ in this._toShowDobjs)
         {
            if(_loc3_.visible && _loc3_.hitTestPoint(param1.stageX,param1.stageY))
            {
               _loc2_ = false;
               break;
            }
         }
         if(_loc2_)
         {
            this.hide();
         }
      }
      
      public function show() : void
      {
         var _loc1_:DisplayObject = null;
         if(!this._canShow)
         {
            return;
         }
         for each(_loc1_ in this._toShowDobjs)
         {
            _loc1_.visible = true;
         }
      }
      
      public function hide() : void
      {
         var _loc1_:DisplayObject = null;
         LayerManager.stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
         for each(_loc1_ in this._toShowDobjs)
         {
            _loc1_.visible = false;
         }
      }
      
      public function dispose() : *
      {
         this._showDobj.removeEventListener(MouseEvent.MOUSE_OVER,this.onMouseOver);
         LayerManager.stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
         this._toShowDobjs = null;
         this._showDobj = null;
      }
   }
}

