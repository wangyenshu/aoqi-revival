// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt.easyview
{
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Matrix;
   import flash.geom.Rectangle;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.dt.BitmapDataWrapper;
   import mmo.interfaces.IDispose;
   
   public class BitmapMovieClip extends Sprite implements IDispose
   {
      
      private var _bitmapDatas:Vector.<BitmapDataWrapper> = null;
      
      private var _bitmaps:Vector.<Bitmap> = new Vector.<Bitmap>();
      
      private var _currentFrame:int = 0;
      
      private var _playing:Boolean = true;
      
      private var _mc:MovieClip = null;
      
      private var _bounds:Object = null;
      
      private var _scale:Number = 1;
      
      private var _dataShared:Boolean = false;
      
      private var _autoDispose:Boolean = false;
      
      private var _smoothing:Boolean = false;
      
      private var _frameCount:int;
      
      private var _cacheFrameInterval:int = 1;
      
      public function BitmapMovieClip(param1:Boolean = false, param2:Boolean = false)
      {
         super();
         if(param1)
         {
            addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStageX);
         }
         this._autoDispose = param1;
         this._smoothing = param2;
         this._frameCount = 0;
         addEventListener(Event.ENTER_FRAME,this.onEnterFrameX);
      }
      
      public static function captureFrame(param1:MovieClip, param2:int, param3:Number = 1, param4:Object = null) : BitmapDataWrapper
      {
         var _loc5_:BitmapDataWrapper = null;
         var _loc6_:Matrix = null;
         var _loc7_:Rectangle = null;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         if(param2 != -1)
         {
            param1.gotoAndStop(param2);
         }
         if(param1.numChildren == 0)
         {
            return BitmapDataWrapper.EMPTY;
         }
         if(param4 == null)
         {
            _loc7_ = param1.getBounds(param1);
            if(param3 != 1)
            {
               _loc8_ = _loc7_.top * param3;
               _loc9_ = _loc7_.left * param3;
               _loc10_ = _loc7_.x - (_loc7_.left - _loc9_);
               _loc11_ = _loc7_.y - (_loc7_.top - _loc8_);
               _loc7_ = new Rectangle(_loc10_,_loc11_,_loc7_.width * param3,_loc7_.height * param3);
            }
         }
         else if(param4 is Rectangle)
         {
            _loc7_ = param4 as Rectangle;
         }
         else
         {
            if(!(param4 is Function))
            {
               throw new Error("Invalid type of bounds: " + typeof param4);
            }
            _loc7_ = (param4 as Function).call(null,param1);
         }
         if(_loc7_.width == 0 || _loc7_.height == 0)
         {
            return BitmapDataWrapper.EMPTY;
         }
         _loc6_ = new Matrix();
         _loc6_.tx = -_loc7_.x;
         _loc6_.ty = -_loc7_.y;
         _loc6_.a = param3;
         _loc6_.d = param3;
         _loc5_ = new BitmapDataWrapper(_loc7_.width,_loc7_.height,true,0);
         _loc5_.draw(param1,_loc6_);
         _loc5_.x = _loc7_.x;
         _loc5_.y = _loc7_.y;
         return _loc5_;
      }
      
      public static function captureAllFrames(param1:MovieClip, param2:Number = 1, param3:Rectangle = null) : Vector.<BitmapDataWrapper>
      {
         var _loc4_:Vector.<BitmapDataWrapper> = new Vector.<BitmapDataWrapper>(param1.totalFrames);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc4_[_loc5_] = captureFrame(param1,_loc5_ + 1,param2,param3);
            _loc5_++;
         }
         return _loc4_;
      }
      
      public function set cacheFrameInterval(param1:int) : void
      {
         this._cacheFrameInterval = param1;
      }
      
      public function setBitmapData(param1:BitmapDataWrapper, param2:int) : void
      {
         var _loc3_:Boolean = this._bitmaps[param2 - 1].visible;
         if(this._bitmaps[param2 - 1].parent != null)
         {
            this._bitmaps[param2 - 1].parent.removeChild(this._bitmaps[param2 - 1]);
         }
         this._bitmaps[param2 - 1] = addChild(new Bitmap(param1,"auto",this._smoothing)) as Bitmap;
         this._bitmaps[param2 - 1].x = param1.x;
         this._bitmaps[param2 - 1].y = param1.y;
         this._bitmaps[param2 - 1].visible = _loc3_;
      }
      
      public function setBitmapDatas(param1:Vector.<BitmapDataWrapper>, param2:Boolean = true) : void
      {
         this._bitmaps = new Vector.<Bitmap>(param1.length);
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            this._bitmaps[_loc3_] = addChild(new Bitmap(param1[_loc3_],"auto",this._smoothing)) as Bitmap;
            this._bitmaps[_loc3_].x = param1[_loc3_].x;
            this._bitmaps[_loc3_].y = param1[_loc3_].y;
            this._bitmaps[_loc3_].visible = false;
            _loc3_++;
         }
         this._currentFrame = 1;
         this._dataShared = param2;
      }
      
      public function setBitmapDatasDynamic(param1:Vector.<BitmapDataWrapper>, param2:MovieClip, param3:Number = 1, param4:Object = null, param5:int = -1) : void
      {
         this._dataShared = param1 != null;
         this._bitmapDatas = param1;
         this._bitmaps = new Vector.<Bitmap>(param5 == -1 ? param2.totalFrames : param5);
         this._scale = param3;
         this._bounds = param4;
         this._currentFrame = 1;
         this._mc = param2;
         this._mc.gotoAndStop(1);
      }
      
      public function gotoAndPlay(param1:Object) : void
      {
         this._currentFrame = int(param1);
         this.refresh();
      }
      
      public function gotoAndStop(param1:Object) : void
      {
         this._currentFrame = int(param1);
         this.refresh();
      }
      
      public function play() : void
      {
         this._playing = true;
      }
      
      public function stop() : void
      {
         this._playing = false;
      }
      
      public function dispose() : void
      {
         var _loc1_:Bitmap = null;
         if(!this._dataShared)
         {
            for each(_loc1_ in this._bitmaps)
            {
               if(_loc1_ != null && _loc1_.bitmapData != null)
               {
                  if(_loc1_.bitmapData.width > 0 && _loc1_.bitmapData.height > 0)
                  {
                     _loc1_.bitmapData.dispose();
                  }
               }
            }
         }
         if(this._mc != null)
         {
            DisplayUtil.stop(this._mc);
         }
         this._playing = false;
         this._mc = null;
         this._bitmaps = null;
         this._bitmapDatas = null;
         removeEventListener(Event.ENTER_FRAME,this.onEnterFrameX);
         removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStageX);
      }
      
      public function get currentFrame() : int
      {
         return this._currentFrame;
      }
      
      private function onEnterFrameX(param1:Event) : void
      {
         if(this.stage == null)
         {
            return;
         }
         ++this._frameCount;
         if(this._frameCount % this._cacheFrameInterval != 0)
         {
            return;
         }
         if(Boolean(this._mc))
         {
            this._mc.nextFrame();
         }
         this._frameCount = 0;
         if(this._playing)
         {
            this.refresh();
         }
         if(this._playing && ++this._currentFrame > this._bitmaps.length)
         {
            this._currentFrame = 1;
         }
      }
      
      private function onRemovedFromStageX(param1:Event) : void
      {
         this.dispose();
      }
      
      private function refresh() : void
      {
         var _loc1_:BitmapDataWrapper = null;
         var _loc2_:Boolean = false;
         var _loc3_:int = 0;
         if(this._currentFrame > 0)
         {
            if(this._bitmaps[this._currentFrame - 1] == null)
            {
               if(this._bitmapDatas != null && this._bitmapDatas[this._currentFrame - 1] != null)
               {
                  _loc1_ = this._bitmapDatas[this._currentFrame - 1];
               }
               else
               {
                  _loc1_ = captureFrame(this._mc,this._currentFrame,this._scale,this._bounds);
               }
               if(this._bitmapDatas != null && this._bitmapDatas[this._currentFrame - 1] == null)
               {
                  this._bitmapDatas[this._currentFrame - 1] = _loc1_;
               }
               if(this._bitmaps == null)
               {
                  return;
               }
               this._bitmaps[this._currentFrame - 1] = addChild(new Bitmap(_loc1_,"auto",this._smoothing)) as Bitmap;
               this._bitmaps[this._currentFrame - 1].x = _loc1_.x;
               this._bitmaps[this._currentFrame - 1].y = _loc1_.y;
            }
            _loc2_ = true;
            _loc3_ = 0;
            while(_loc3_ < this._bitmaps.length)
            {
               if(this._bitmaps[_loc3_] != null)
               {
                  this._bitmaps[_loc3_].visible = false;
               }
               else
               {
                  _loc2_ = false;
               }
               _loc3_++;
            }
            if(_loc2_ && this._mc != null)
            {
               DisplayUtil.stop(this._mc);
               this._mc = null;
            }
            this._bitmaps[this._currentFrame - 1].visible = true;
         }
      }
   }
}

