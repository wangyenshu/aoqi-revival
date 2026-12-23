// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.multipage
{
   import com.fairygui.GComponent;
   import flash.events.EventDispatcher;
   
   public class PageBase extends EventDispatcher implements IPage
   {
      
      protected var _container:*;
      
      protected var _view:*;
      
      protected var _key:*;
      
      protected var _params:*;
      
      protected var _domain:*;
      
      protected var _isViewShowing:Boolean;
      
      protected var _isFairyGUIRes:Boolean;
      
      public function PageBase()
      {
         super();
      }
      
      public function createView(param1:*, param2:*, param3:* = null, param4:* = null) : void
      {
         this._key = param1;
         this._params = param3;
         this._container = param2;
         this._isFairyGUIRes = this._container is GComponent;
         this._domain = param4;
      }
      
      public function set visible(param1:Boolean) : void
      {
         if(this._view == null)
         {
            return;
         }
         this._view.visible = param1;
         this._view.x = this._view.y = param1 ? 0 : 1000;
         if(param1)
         {
            this._isViewShowing = true;
            this.onAfterShowView();
         }
         else
         {
            this._isViewShowing = false;
            this.onAfterHideView();
         }
      }
      
      public function dispose() : void
      {
         this._view = null;
      }
      
      protected function onAfterShowView() : void
      {
      }
      
      protected function onAfterHideView() : void
      {
      }
   }
}

