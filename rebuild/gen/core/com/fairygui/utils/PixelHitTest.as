// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.utils
{
   import flash.display.Graphics;
   import flash.display.Shape;
   import flash.display.Sprite;
   
   public class PixelHitTest
   {
      
      private var _data:PixelHitTestData;
      
      public var offsetX:int;
      
      public var offsetY:int;
      
      private var _shape:Shape;
      
      public function PixelHitTest(param1:PixelHitTestData, param2:int = 0, param3:int = 0)
      {
         super();
         this._data = param1;
         this.offsetX = param2;
         this.offsetY = param3;
      }
      
      public function createHitAreaSprite() : Sprite
      {
         var _loc2_:Graphics = null;
         var _loc3_:Vector.<int> = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         if(this._shape == null)
         {
            this._shape = new Shape();
            _loc2_ = this._shape.graphics;
            _loc2_.beginFill(0,0);
            _loc2_.lineStyle(0,0,0);
            _loc3_ = this._data.pixels;
            _loc4_ = int(_loc3_.length);
            _loc5_ = this._data.pixelWidth;
            _loc6_ = 0;
            while(_loc6_ < _loc4_)
            {
               _loc7_ = _loc3_[_loc6_];
               _loc8_ = 0;
               while(_loc8_ < 8)
               {
                  if((_loc7_ >> _loc8_ & 1) == 1)
                  {
                     _loc9_ = _loc6_ * 8 + _loc8_;
                     _loc2_.drawRect(_loc9_ % _loc5_,int(_loc9_ / _loc5_),1,1);
                  }
                  _loc8_++;
               }
               _loc6_++;
            }
            _loc2_.endFill();
         }
         var _loc1_:Sprite = new Sprite();
         _loc1_.mouseEnabled = false;
         _loc1_.x = this.offsetX;
         _loc1_.y = this.offsetY;
         _loc1_.graphics.copyFrom(this._shape.graphics);
         _loc1_.scaleX = _loc1_.scaleY = this._data.scale;
         return _loc1_;
      }
   }
}

