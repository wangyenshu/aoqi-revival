// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.camera.helper
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.BlendMode;
   import flash.display.DisplayObjectContainer;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.loader.LoaderContainer;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneManager;
   
   public class ColorReverseHelper
   {
      
      private static var _instance:ColorReverseHelper;
      
      private var _container:DisplayObjectContainer;
      
      private var _reverseBitmap:Bitmap;
      
      private var _autoRemoveTimer:Timer;
      
      private var _isReversing:Boolean = false;
      
      public function ColorReverseHelper()
      {
         super();
         this._container = LayerManager.getBaseScene();
      }
      
      public static function get instance() : ColorReverseHelper
      {
         if(_instance == null)
         {
            _instance = new ColorReverseHelper();
         }
         return _instance;
      }
      
      public function reverseColor(param1:int = -1) : void
      {
         if(SceneManager.getInstance().isLoading || this._isReversing)
         {
            return;
         }
         var _loc2_:BitmapData = new BitmapData(LoaderContainer.stageWidth,LoaderContainer.stageHeight);
         this._reverseBitmap = new Bitmap(_loc2_);
         this._reverseBitmap.blendMode = BlendMode.INVERT;
         this._container.addChild(this._reverseBitmap);
         if(param1 > 0)
         {
            this._autoRemoveTimer = new Timer(param1,1);
            this._autoRemoveTimer.addEventListener(TimerEvent.TIMER,this.onAutoRemoveTimer);
            this._autoRemoveTimer.start();
         }
         this._isReversing = true;
      }
      
      public function clearBlendMode() : void
      {
         this._autoRemoveTimer.removeEventListener(TimerEvent.TIMER,this.onAutoRemoveTimer);
         this._autoRemoveTimer.stop();
         this._autoRemoveTimer = null;
         this._isReversing = false;
         if(this._reverseBitmap != null && this._container.contains(this._reverseBitmap))
         {
            this._container.removeChild(this._reverseBitmap);
         }
      }
      
      private function onAutoRemoveTimer(param1:TimerEvent) : void
      {
         this.clearBlendMode();
      }
   }
}

