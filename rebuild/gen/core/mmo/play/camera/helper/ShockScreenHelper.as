// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.camera.helper
{
   import flash.display.Sprite;
   import flash.events.TimerEvent;
   import flash.geom.Rectangle;
   import flash.utils.Timer;
   import mmo.loader.LoaderContainer;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneManager;
   
   public class ShockScreenHelper
   {
      
      private static var _instance:ShockScreenHelper;
      
      private static var PI_180:Number = Math.PI / 180;
      
      private var _container:Sprite;
      
      private var _shockTimer:Timer;
      
      private var _shockFlipFlag:Boolean;
      
      private var _shockSwingX:Number;
      
      private var _shockSwingY:Number;
      
      private var _shockDeltaX:Number;
      
      private var _shockDeltaY:Number;
      
      private var _isShocking:Boolean;
      
      private var _angle:Number;
      
      private var _swing:Number;
      
      private var _shockTime:int;
      
      public function ShockScreenHelper()
      {
         super();
      }
      
      public static function get instance() : ShockScreenHelper
      {
         if(_instance == null)
         {
            _instance = new ShockScreenHelper();
         }
         return _instance;
      }
      
      public function shockScreen(param1:Sprite, param2:Number = 30, param3:Number = 0, param4:int = 2) : void
      {
         if(SceneManager.getInstance().isLoading || this._isShocking)
         {
            return;
         }
         this._container = param1 == null ? this.getContainer() : param1;
         this._swing = param2;
         this._angle = param3;
         this._shockTime = param4;
         this._shockDeltaX = this._shockSwingX = Math.sin(param3 * PI_180) * param2;
         this._shockDeltaY = this._shockSwingY = Math.cos(param3 * PI_180) * param2;
         this._shockTimer = new Timer(40,0);
         this._shockTimer.addEventListener(TimerEvent.TIMER,this.onShockTimer);
         this._shockTimer.start();
         this._isShocking = true;
      }
      
      private function getContainer() : Sprite
      {
         var _loc1_:String = LayerManager.getCurrentLayer();
         if(_loc1_ == LayerManager.BASE_LAYER)
         {
            return LayerManager.getBaseScene();
         }
         if(_loc1_ == LayerManager.FIGHTING_LAYER)
         {
            return LayerManager.getFightingScene();
         }
         return LayerManager.getMovieLayer();
      }
      
      private function onShockTimer(param1:TimerEvent) : void
      {
         this._shockDeltaX = this._shockSwingX = Math.sin(this._angle * PI_180) * this._swing;
         this._shockDeltaY = this._shockSwingY = Math.cos(this._angle * PI_180) * this._swing;
         if(this._shockTime == 0)
         {
            this.removeShock();
            return;
         }
         --this._shockTime;
         var _loc2_:Rectangle = this._container.scrollRect;
         if(_loc2_ == null)
         {
            this._container.scrollRect = new Rectangle(0,0,LoaderContainer.stageWidth,LoaderContainer.stageHeight);
            _loc2_ = this._container.scrollRect;
         }
         _loc2_.x += this._shockFlipFlag ? -this._shockDeltaX : this._shockDeltaX;
         _loc2_.y += this._shockFlipFlag ? this._shockDeltaY : -this._shockDeltaY;
         this._container.scrollRect = _loc2_;
         this._shockFlipFlag = !this._shockFlipFlag;
      }
      
      private function removeShock() : void
      {
         this._shockTimer.removeEventListener(TimerEvent.TIMER,this.onShockTimer);
         this._shockTimer.stop();
         this._isShocking = false;
         this._shockFlipFlag = false;
         this._shockFlipFlag = false;
         this._shockSwingX = 0;
         this._shockFlipFlag = false;
         this._shockSwingX = 0;
         this._shockTime = 0;
      }
   }
}

