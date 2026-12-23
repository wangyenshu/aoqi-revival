// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel.modaldialog
{
   import com.fairygui.GObject;
   import flash.display.Bitmap;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.panel.PanelEvent;
   import mmo.interfaces.IDispose;
   import mmo.loader.layer.LayerEvent;
   import mmo.loader.layer.LayerManager;
   
   public class ModalDialogContainer extends Sprite
   {
      
      private var _movieLayer:Sprite;
      
      private var _backgroundLayer:Sprite;
      
      private var _copyStageLayer:Sprite;
      
      private var isMoveAway:Boolean;
      
      private var _mov:DisplayObject;
      
      private var _layerName:String;
      
      private var _isGrayBackground:Boolean;
      
      private var _autoChangeLayer:Boolean;
      
      private var _isActivited:Boolean = true;
      
      public var bitmapCache:Bitmap = null;
      
      public function ModalDialogContainer(param1:DisplayObject, param2:String, param3:Boolean, param4:Boolean)
      {
         super();
         this._mov = param1;
         this._layerName = param2;
         this._isGrayBackground = param3;
         this._autoChangeLayer = param4;
         this.initLayer();
      }
      
      private function initLayer() : void
      {
         this._movieLayer = new Sprite();
         this._backgroundLayer = new Sprite();
         this._copyStageLayer = new Sprite();
         this.addChild(this._copyStageLayer);
         this.addChild(this._backgroundLayer);
         this.addChild(this._movieLayer);
         this.addMovie();
         this.addBackground();
         if(this._autoChangeLayer)
         {
            this.updateCopyStageSprite();
         }
         LayerManager.instance.addEventListener(LayerEvent.SHOW,this.checkVisible);
      }
      
      private function checkVisible(param1:LayerEvent) : void
      {
         if(this.isMoveAway)
         {
         }
      }
      
      public function addBackground() : void
      {
         var _loc1_:Sprite = ModalDialogBackground.getInstance().getBackground(this._layerName,this._isGrayBackground);
         this._backgroundLayer.addChild(_loc1_);
      }
      
      public function removeBackground() : void
      {
         while(this._backgroundLayer.numChildren != 0)
         {
            this._backgroundLayer.removeChildAt(0);
         }
      }
      
      public function updateCopyStageSprite() : void
      {
         ModalDialogManager.getInstance().dispatchEvent(new PanelEvent(PanelEvent.BEFORE_PRINT_SCREEN));
         this.removeAllChild(this._copyStageLayer);
         var _loc1_:Sprite = ModalDialogCopyStage.instance.getCopyStage(this.layerName,this);
         this._copyStageLayer.addChild(_loc1_);
         ModalDialogManager.getInstance().dispatchEvent(new PanelEvent(PanelEvent.AFTER_PRINT_SCREEN));
      }
      
      private function removeAllChild(param1:DisplayObjectContainer) : void
      {
         while(param1.numChildren != 0)
         {
            param1.removeChildAt(0);
         }
      }
      
      private function addMovie() : void
      {
         this._movieLayer.addChild(this._mov);
      }
      
      public function get mov() : DisplayObject
      {
         return this._mov;
      }
      
      public function get layerName() : String
      {
         return this._layerName;
      }
      
      public function get isGrayBackground() : Boolean
      {
         return this._isGrayBackground;
      }
      
      public function get autoChangeLayer() : Boolean
      {
         return this._autoChangeLayer;
      }
      
      public function moveAway() : void
      {
         if(!this.isMoveAway)
         {
            this.isMoveAway = true;
            this.y += 1000;
         }
      }
      
      public function moveBack() : void
      {
         if(this.isMoveAway)
         {
            this.isMoveAway = false;
            this.y -= 1000;
            this.addBackground();
         }
      }
      
      public function deactivate() : void
      {
         if(this._isActivited)
         {
            this._isActivited = false;
            this.onPanelDeactivated(this._mov);
         }
      }
      
      public function activate() : void
      {
         if(!this._isActivited)
         {
            this._isActivited = true;
            this.onPanelActiveted(this._mov);
         }
      }
      
      public function panelAdded() : void
      {
         this.onPanelAdded(this._mov);
      }
      
      private function onPanelDeactivated(param1:DisplayObject) : void
      {
         ModalDialogManager.getInstance().dispatchEvent(new PanelEvent(PanelEvent.WINDOW_DEACTIVATED,{"window":param1}));
      }
      
      private function onPanelActiveted(param1:DisplayObject) : void
      {
         if(this.bitmapCache != null)
         {
            this.bitmapCache.bitmapData.dispose();
            this.bitmapCache = null;
         }
         ModalDialogManager.getInstance().dispatchEvent(new PanelEvent(PanelEvent.WINDOW_ACTIVATED,{"window":param1}));
      }
      
      private function onPanelAdded(param1:DisplayObject) : void
      {
         param1.dispatchEvent(new PanelEvent(PanelEvent.ADDED));
         ModalDialogManager.getInstance().dispatchEvent(new PanelEvent(PanelEvent.WINDOW_ADDED,{"window":param1}));
      }
      
      private function onPanelRemoved(param1:DisplayObject) : void
      {
         if(this.bitmapCache != null)
         {
            this.bitmapCache.bitmapData.dispose();
            this.bitmapCache = null;
         }
         param1.dispatchEvent(new PanelEvent(PanelEvent.REMOVED));
         ModalDialogManager.getInstance().dispatchEvent(new PanelEvent(PanelEvent.WINDOW_REMOVE,{"window":param1}));
      }
      
      public function dispose() : void
      {
         if(this._mov is IDispose)
         {
            IDispose(this._mov).dispose();
         }
         if(Boolean(GObject.cast(this._mov)))
         {
            GObject.cast(this._mov).dispose();
         }
         this.onPanelRemoved(this._mov);
         LayerManager.instance.removeEventListener(LayerEvent.SHOW,this.checkVisible);
         DisplayUtil.stopAndRemove(this);
         ModalDialogBackground.getInstance().removeBackground(this._layerName,this._isGrayBackground);
      }
   }
}

