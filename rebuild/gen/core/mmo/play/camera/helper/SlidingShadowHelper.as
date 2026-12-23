// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.camera.helper
{
   import com.greensock.TweenLite;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.events.TimerEvent;
   import flash.filters.BlurFilter;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import flash.utils.Timer;
   import mmo.common.DisplayUtil;
   import mmo.common.event.EnterFrameManager;
   
   public class SlidingShadowHelper
   {
      
      private var _lastX:Number;
      
      private var _lastY:Number;
      
      private var _target:DisplayObject;
      
      private var _duration:Number;
      
      private var _autoRemoveTimer:Timer;
      
      public function SlidingShadowHelper()
      {
         super();
      }
      
      public function applySlidingShadow(param1:DisplayObject, param2:Number = 800, param3:int = -1) : void
      {
         EnterFrameManager.instance.registerFun(this.onCustomEnterFrame,null,2);
         this._target = param1;
         this._duration = param2;
         this._lastX = param1.x;
         this._lastY = param1.y;
         if(param3 > 0)
         {
            this._autoRemoveTimer = new Timer(param3,1);
            this._autoRemoveTimer.addEventListener(TimerEvent.TIMER,this.clearSlidingShadow);
            this._autoRemoveTimer.start();
         }
      }
      
      public function clearSlidingShadow(param1:TimerEvent = null) : void
      {
         EnterFrameManager.instance.removeFun(this.onCustomEnterFrame);
         if(this._autoRemoveTimer != null)
         {
            this._autoRemoveTimer.removeEventListener(TimerEvent.TIMER,this.clearSlidingShadow);
            this._autoRemoveTimer.stop();
         }
      }
      
      public function onCustomEnterFrame(param1:uint, param2:uint, param3:Number) : void
      {
         var bmd:BitmapData;
         var bound:Rectangle;
         var idx:int;
         var bmp:Bitmap = null;
         var timeElapsed:uint = param1;
         var frameElapsed:uint = param2;
         var serverTime:Number = param3;
         if(this._target == null || this._target.parent == null || !this._target.visible)
         {
            this.clearSlidingShadow();
            return;
         }
         bmd = new BitmapData(this._target.width,this._target.height,true,0);
         bound = this._target.getBounds(this._target);
         bmd.draw(this._target,new Matrix(this._target.scaleX,0,0,this._target.scaleY,-bound.x,-bound.y));
         bmp = new Bitmap(bmd);
         bmp.x = this._lastX + bound.x;
         bmp.y = this._lastY + bound.y;
         idx = this._target.parent.getChildIndex(this._target);
         this._target.parent.addChildAt(bmp,idx);
         bmp.filters = [new BlurFilter()];
         TweenLite.to(bmp,this._duration / 1000,{
            "alpha":0,
            "onComplete":function():void
            {
               DisplayUtil.stopAndRemove(bmp);
            }
         });
         this._lastX = this._target.x;
         this._lastY = this._target.y;
      }
   }
}

