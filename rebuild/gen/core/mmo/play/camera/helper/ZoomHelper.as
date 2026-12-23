// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.camera.helper
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Timer;
   import mmo.loader.LoaderContainer;
   import mmo.loader.layer.LayerManager;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.SceneManager;
   
   public class ZoomHelper
   {
      
      private static var _instance:ZoomHelper;
      
      private static const STAGE_WIDTH:Number = LoaderContainer.stageWidth;
      
      private static const STAGE_HEIGHT:Number = LoaderContainer.stageHeight;
      
      private static const STEP_NUM:int = 10;
      
      private var _zoomInTarget:DisplayObject;
      
      private var _zoomInBitmap:Bitmap;
      
      private var _zoomInSprite:Sprite;
      
      private var _zoomInScale:Number;
      
      private var _zoomInDifX:Number;
      
      private var _zoomInDifY:Number;
      
      private var _zoomInTimer:Timer;
      
      private var _zoomInFinalScale:Number;
      
      private var _isZooming:Boolean = false;
      
      private var _scene:SceneBase;
      
      public function ZoomHelper()
      {
         super();
      }
      
      public static function get instance() : ZoomHelper
      {
         if(_instance == null)
         {
            _instance = new ZoomHelper();
         }
         return _instance;
      }
      
      public function zoomIn(param1:DisplayObject, param2:Number, param3:int) : void
      {
         var bound:Rectangle;
         var temp:int;
         var timer:Timer = null;
         var fun:Function = null;
         var target:DisplayObject = param1;
         var finalScale:Number = param2;
         var autoRemoveTime:int = param3;
         if(SceneManager.getInstance().isLoading || this._isZooming)
         {
            return;
         }
         this._scene = SceneManager.getInstance().loadedSceneInfo.scene;
         this._zoomInFinalScale = finalScale;
         this._zoomInTarget = target;
         bound = target.getBounds(target.parent);
         this._zoomInDifX = (bound.x - (this._scene.scrollRect.x + STAGE_WIDTH / 2)) / STEP_NUM;
         this._zoomInDifY = -(STAGE_HEIGHT / 2 - (bound.y - this._scene.scrollRect.y) - bound.height / 2) / STEP_NUM;
         this._zoomInScale = target.height * finalScale / STAGE_HEIGHT;
         temp = STEP_NUM;
         while(temp > 1)
         {
            this._zoomInScale = Math.sqrt(this._zoomInScale);
            temp--;
         }
         this._zoomInTimer = new Timer(300 / STEP_NUM,STEP_NUM);
         this._zoomInTimer.addEventListener(TimerEvent.TIMER,this.onZoomInStep);
         this._zoomInTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onZoomInComplete);
         this._zoomInTimer.start();
         this._scene.res.addEventListener(Event.ENTER_FRAME,this.renderZoomIn);
         if(autoRemoveTime > 0)
         {
            timer = new Timer(autoRemoveTime,1);
            timer.addEventListener(TimerEvent.TIMER,fun = function(param1:TimerEvent):void
            {
               timer.removeEventListener(TimerEvent.TIMER,fun);
               timer.stop();
               zoomOut();
            });
            timer.start();
         }
         this._isZooming = true;
      }
      
      public function zoomOut() : void
      {
         this.clearZoomInSprite();
         this._isZooming = false;
         this._scene.res.removeEventListener(Event.ENTER_FRAME,this.renderZoomIn);
      }
      
      private function onZoomInStep(param1:TimerEvent) : void
      {
         var _loc2_:Rectangle = this._scene.scrollRect;
         _loc2_.x += this._zoomInDifX;
         _loc2_.y += this._zoomInDifY;
         this.adjustScrollRectScene(_loc2_);
         this._scene.scrollRect = _loc2_;
         this._zoomInScale *= this._zoomInScale;
      }
      
      private function onZoomInComplete(param1:Event) : void
      {
         this._zoomInTimer.stop();
         this._zoomInTimer.removeEventListener(TimerEvent.TIMER,this.onZoomInStep);
         this._zoomInTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onZoomInComplete);
         this._zoomInTimer = null;
         this._zoomInScale = this._zoomInTarget.height * this._zoomInFinalScale / STAGE_HEIGHT;
      }
      
      private function renderZoomIn(param1:Event = null) : void
      {
         this.clearZoomInSprite();
         var _loc2_:Number = this._zoomInScale * STAGE_WIDTH;
         var _loc3_:Number = this._zoomInScale * STAGE_HEIGHT;
         var _loc4_:Point = new Point(this._zoomInTarget.x,this._zoomInTarget.y);
         var _loc5_:Point = this._scene.scenePointToStage(_loc4_);
         var _loc6_:Rectangle = new Rectangle(_loc5_.x - _loc2_ / 2,_loc5_.y - _loc3_ / 2,_loc2_,_loc3_);
         this.adjustScrollRectStage(_loc6_);
         if(_loc2_ == 0 || _loc3_ == 0)
         {
            return;
         }
         var _loc7_:BitmapData = new BitmapData(_loc2_,_loc3_);
         _loc7_.draw(LayerManager.getBaseScene(),new Matrix(1,0,0,1,-_loc6_.x,-_loc6_.y),null,null,null,true);
         this._zoomInBitmap = new Bitmap(_loc7_);
         this._zoomInBitmap.width = STAGE_WIDTH;
         this._zoomInBitmap.height = STAGE_HEIGHT;
         this._zoomInSprite = new Sprite();
         this._zoomInSprite.addChild(this._zoomInBitmap);
         LayerManager.getBaseScene().addChild(this._zoomInSprite);
      }
      
      private function clearZoomInSprite() : void
      {
         if(this._zoomInSprite != null && Boolean(LayerManager.getBaseScene().contains(this._zoomInSprite)))
         {
            LayerManager.getBaseScene().removeChild(this._zoomInSprite);
         }
      }
      
      private function adjustScrollRectScene(param1:Rectangle) : *
      {
         if(param1.x < 0)
         {
            param1.x = 0;
         }
         if(param1.y < 0)
         {
            param1.y = 0;
         }
         if(param1.x + param1.width > this._scene.getSceneWidth())
         {
            param1.x = this._scene.getSceneWidth() - param1.width;
         }
         if(param1.y + param1.height > this._scene.getSceneHeight())
         {
            param1.y = this._scene.getSceneHeight() - param1.height;
         }
      }
      
      private function adjustScrollRectStage(param1:Rectangle) : *
      {
         if(param1.x < 0)
         {
            param1.x = 0;
         }
         if(param1.y < 0)
         {
            param1.y = 0;
         }
         if(param1.x + param1.width > STAGE_WIDTH)
         {
            param1.x = STAGE_WIDTH - param1.width;
         }
         if(param1.y + param1.height > STAGE_HEIGHT)
         {
            param1.y = STAGE_HEIGHT - param1.height;
         }
      }
   }
}

