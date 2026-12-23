// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.filters.DropShadowFilter;
   import flash.geom.Rectangle;
   import mmo.interfaces.IDispose;
   import mmo.loader.LoaderContainer;
   
   public class PanelProxy implements IDispose
   {
      
      private var _window:DisplayObject;
      
      private var _dragArea:DisplayObject;
      
      private var _layer:String;
      
      private var _oldMouseX:int;
      
      private var _oldMouseY:int;
      
      private var _isDrag:uint;
      
      public function PanelProxy(param1:DisplayObject, param2:DisplayObject = null, param3:String = null)
      {
         super();
         this._window = param1;
         this._dragArea = param2;
         this._layer = param3;
      }
      
      public function get window() : DisplayObject
      {
         return this._window;
      }
      
      public function get layer() : String
      {
         return this._layer;
      }
      
      public function init() : void
      {
         if(this._dragArea != null)
         {
            this._dragArea.addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseDown);
         }
         this._window.addEventListener(MouseEvent.MOUSE_DOWN,this.onMouseClickWindow);
         this._window.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveFromStage);
      }
      
      public function dispose() : void
      {
         if(this._isDrag > 0)
         {
            this.onMouseUp(null);
         }
         if(this._dragArea != null)
         {
            this._dragArea.removeEventListener(MouseEvent.MOUSE_DOWN,this.onMouseDown);
            this._dragArea = null;
         }
         if(this._window != null)
         {
            this._window.removeEventListener(MouseEvent.MOUSE_DOWN,this.onMouseClickWindow);
            this._window.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveFromStage);
            if(this._window is IDispose)
            {
               IDispose(this._window).dispose();
            }
            this._window = null;
         }
      }
      
      protected function removePanel(param1:DisplayObject) : void
      {
      }
      
      private function onRemoveFromStage(param1:Event) : void
      {
         var _loc2_:DisplayObject = param1.target as DisplayObject;
         this.removePanel(_loc2_);
         this.dispose();
      }
      
      private function onMouseDown(param1:MouseEvent) : void
      {
         this._oldMouseX = LoaderContainer.instance.stage.mouseX;
         this._oldMouseY = LoaderContainer.instance.stage.mouseY;
         this._isDrag = 0;
         LoaderContainer.instance.stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
         LoaderContainer.instance.stage.addEventListener(MouseEvent.MOUSE_UP,this.onMouseUp);
      }
      
      private function onMouseClickWindow(param1:MouseEvent) : void
      {
         var _loc2_:DisplayObjectContainer = null;
         if(this._window != null && this._window.parent != null)
         {
            _loc2_ = this._window.parent;
            _loc2_.setChildIndex(this._window,_loc2_.numChildren - 1);
         }
      }
      
      private function onMouseMove(param1:MouseEvent) : void
      {
         var _loc2_:DropShadowFilter = null;
         ++this._isDrag;
         if(this._isDrag == 1)
         {
            _loc2_ = new DropShadowFilter(8,45,0,1,18,18);
            Sprite(this._window).filters = [_loc2_];
            this._window.x = this._window.x + LoaderContainer.instance.stage.mouseX - this._oldMouseX;
            this._window.y = this._window.y + LoaderContainer.instance.stage.mouseY - this._oldMouseY;
            Sprite(this._window).startDrag(false,new Rectangle(0,0,LoaderContainer.stageWidth - this._dragArea.width,LoaderContainer.stageHeight - this._dragArea.height));
         }
      }
      
      private function onMouseUp(param1:MouseEvent) : void
      {
         LoaderContainer.instance.stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
         LoaderContainer.instance.stage.removeEventListener(MouseEvent.MOUSE_UP,this.onMouseUp);
         if(this._isDrag > 0)
         {
            if(param1 != null)
            {
               param1.stopImmediatePropagation();
               param1.stopPropagation();
            }
            Sprite(this._window).stopDrag();
            this._window.filters = [];
         }
      }
   }
}

