// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.panel.modaldialog
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.PixelSnapping;
   import flash.display.Sprite;
   import flash.filters.BlurFilter;
   import flash.geom.Matrix;
   import flash.system.System;
   import mmo.common.DisplayUtil;
   import mmo.loader.LoaderContainer;
   
   public class ModalDialogCopyStage
   {
      
      private static var _instance:ModalDialogCopyStage;
      
      private var backgroundCopyStage:Bitmap;
      
      public function ModalDialogCopyStage()
      {
         super();
      }
      
      public static function get instance() : ModalDialogCopyStage
      {
         if(_instance == null)
         {
            _instance = new ModalDialogCopyStage();
         }
         return _instance;
      }
      
      public static function applyBlur(param1:DisplayObject) : void
      {
         var _loc2_:BlurFilter = new BlurFilter(10,10);
         var _loc3_:Array = new Array();
         _loc3_.push(_loc2_);
         param1.filters = _loc3_;
      }
      
      public function updateBackgroundCopyStage() : void
      {
         try
         {
            this.backgroundCopyStage = LoaderContainer.copyStage();
         }
         catch(error:Error)
         {
         }
      }
      
      public function getCopyStage(param1:String, param2:ModalDialogContainer) : Sprite
      {
         var _loc5_:ModalDialogContainer = null;
         var _loc8_:int = 0;
         var _loc9_:ModalDialogContainer = null;
         var _loc10_:ModalDialogContainer = null;
         var _loc11_:DisplayObject = null;
         var _loc12_:Sprite = null;
         var _loc13_:Bitmap = null;
         var _loc3_:Array = ModalDialogManager.getInstance().mcArrayMap.getValue(param1);
         var _loc4_:Sprite = new Sprite();
         if(this.backgroundCopyStage != null)
         {
            _loc4_.addChild(this.backgroundCopyStage);
         }
         if(_loc3_ == null)
         {
            return _loc4_;
         }
         if(!param2.isGrayBackground)
         {
            _loc8_ = _loc3_.length - 1;
            while(_loc8_ >= 0)
            {
               _loc9_ = _loc3_[_loc8_];
               if(_loc9_.isGrayBackground)
               {
                  _loc5_ = _loc9_;
                  break;
               }
               _loc8_--;
            }
         }
         var _loc6_:int = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc10_ = _loc3_[_loc6_];
            if(_loc10_ == param2)
            {
               break;
            }
            _loc11_ = _loc10_.mov;
            if(_loc5_ == _loc10_)
            {
               _loc12_ = new Sprite();
               _loc12_.graphics.beginFill(0,0.6);
               _loc12_.graphics.drawRect(0,0,960,560);
               _loc12_.graphics.endFill();
               _loc4_.addChild(_loc12_);
            }
            if(_loc10_.bitmapCache != null)
            {
               _loc4_.addChild(_loc10_.bitmapCache);
            }
            else if(_loc11_.height > LoaderContainer.stageHeight || _loc11_.width > LoaderContainer.stageWidth)
            {
               _loc4_.addChild(_loc10_.bitmapCache = this.cacheAsBitmapFullScreen(_loc11_));
            }
            else
            {
               _loc13_ = DisplayUtil.cloneAsBitmap(_loc11_);
               if(_loc13_ != null)
               {
                  _loc13_.x += _loc10_.mov.x;
                  _loc13_.y += _loc10_.mov.y;
                  _loc4_.addChild(_loc10_.bitmapCache = _loc13_);
               }
            }
            _loc6_++;
         }
         var _loc7_:Sprite = new Sprite();
         _loc7_.addChild(this.cacheAsBitmapFullScreen(_loc4_));
         return _loc7_;
      }
      
      private function cacheAsBitmapFullScreen(param1:DisplayObject) : Bitmap
      {
         var bitmapData:BitmapData = null;
         var matrix:Matrix = null;
         var bitmap:Bitmap = null;
         var mov:DisplayObject = param1;
         try
         {
            bitmapData = new BitmapData(LoaderContainer.stageWidth,LoaderContainer.stageHeight,true,0);
            matrix = new Matrix();
            matrix.translate(mov.x,mov.y);
            matrix.scale(mov.scaleX,mov.scaleY);
            bitmapData.draw(mov,matrix);
            bitmap = new Bitmap(bitmapData,PixelSnapping.AUTO,false);
         }
         catch(error:ArgumentError)
         {
            throw new Error("ArgumentError: cacheAsBitmapFullScreen " + "total:" + System.totalMemory + "private:" + System.privateMemory + "free" + System.freeMemory);
         }
         catch(error:Error)
         {
            throw error;
         }
         return bitmap;
      }
   }
}

