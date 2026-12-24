// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.display.FillUtils;
   import com.fairygui.utils.ToolSet;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Graphics;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.ColorTransform;
   import flash.geom.Matrix;
   
   public class GImage extends GObject
   {
      
      private var _bmdSource:BitmapData;
      
      private var _content:Bitmap;
      
      private var _color:uint;
      
      private var _flip:int;
      
      private var _fillMethod:String;
      
      private var _fillOrigin:int;
      
      private var _fillAmount:Number;
      
      private var _fillClockwise:Boolean;
      
      private var _mask:Sprite;
      
      private var _contentItem:PackageItem;
      
      public function GImage()
      {
         super();
         this._color = 16777215;
      }
      
      public function get color() : uint
      {
         return this._color;
      }
      
      public function set color(param1:uint) : void
      {
         if(this._color != param1)
         {
            this._color = param1;
            updateGear(4);
            this.applyColor();
         }
      }
      
      private function applyColor() : void
      {
         var _loc1_:ColorTransform = this._content.transform.colorTransform;
         _loc1_.redMultiplier = (this._color >> 16 & 0xFF) / 255;
         _loc1_.greenMultiplier = (this._color >> 8 & 0xFF) / 255;
         _loc1_.blueMultiplier = (this._color & 0xFF) / 255;
         this._content.transform.colorTransform = _loc1_;
      }
      
      public function get flip() : int
      {
         return this._flip;
      }
      
      public function set flip(param1:int) : void
      {
         if(this._flip != param1)
         {
            this._flip = param1;
            this.updateBitmap();
         }
      }
      
      public function get fillMethod() : String
      {
         return this._fillMethod;
      }
      
      public function set fillMethod(param1:String) : *
      {
         if(this._fillMethod != param1)
         {
            this._fillMethod = param1;
            if(this._fillMethod != FillMethod.None)
            {
               if(!this._mask)
               {
                  this._mask = new Sprite();
                  this._mask.mouseEnabled = false;
               }
            }
            else if(Boolean(this._content.mask))
            {
               this._mask.graphics.clear();
               this._content.mask = null;
            }
         }
      }
      
      public function get fillOrigin() : int
      {
         return this._fillOrigin;
      }
      
      public function set fillOrigin(param1:int) : *
      {
         this._fillOrigin = param1;
      }
      
      public function get fillClockwise() : Boolean
      {
         return this._fillClockwise;
      }
      
      public function set fillClockwise(param1:Boolean) : *
      {
         this._fillClockwise = param1;
      }
      
      public function get fillAmount() : Number
      {
         return this._fillAmount;
      }
      
      public function set fillAmount(param1:Number) : *
      {
         if(this._fillAmount != param1)
         {
            this._fillAmount = param1;
            if(this._fillMethod != FillMethod.None)
            {
               this.handleMaskChanged();
            }
         }
      }
      
      public function get texture() : BitmapData
      {
         return this._bmdSource;
      }
      
      public function set texture(param1:BitmapData) : void
      {
         this._bmdSource = param1;
         this.handleSizeChanged();
      }
      
      override protected function createDisplayObject(param1:DisplayObject = null) : void
      {
         super.createDisplayObject(param1 || new Bitmap());
         this._content = _displayObject as Bitmap;
         this._content.addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
      }
      
      override public function dispose() : void
      {
         if(Boolean(this._contentItem) && !this._contentItem.loaded)
         {
            this._contentItem.owner.removeItemCallback(this._contentItem,this.__imageLoaded);
         }
         if(this._content.bitmapData != null && this._content.bitmapData != this._bmdSource)
         {
            this._content.bitmapData.dispose();
            this._content.bitmapData = null;
         }
         this._content.removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         super.dispose();
      }
      
      override public function constructFromResource() : void
      {
         this._contentItem = packageItem.getBranch();
         sourceWidth = this._contentItem.width;
         sourceHeight = this._contentItem.height;
         initWidth = sourceWidth;
         initHeight = sourceHeight;
         setSize(sourceWidth,sourceHeight);
         this._contentItem = this._contentItem.getHighResolution();
         if(this._contentItem.loaded)
         {
            this.__imageLoaded(this._contentItem);
         }
         else
         {
            this._contentItem.owner.addItemCallback(this._contentItem,this.__imageLoaded);
         }
      }
      
      private function __imageLoaded(param1:PackageItem) : void
      {
         if(this._bmdSource != null)
         {
            return;
         }
         this._bmdSource = param1.image;
         this._content.bitmapData = this._bmdSource;
         this._content.smoothing = this._contentItem.smoothing;
         this.handleSizeChanged();
      }
      
      override protected function handlePositionChanged() : void
      {
         super.handlePositionChanged();
         this.handleMaskChanged();
      }
      
      override protected function handleSizeChanged() : void
      {
         this.updateBitmap();
         this.handleScaleChanged();
      }
      
      override protected function handleScaleChanged() : void
      {
         if(Boolean(this._contentItem && this._contentItem.scale9Grid == null) && Boolean(!this._contentItem.scaleByTile) && Boolean(this._bmdSource))
         {
            _displayObject.scaleX = _width / this._bmdSource.width * _scaleX;
            _displayObject.scaleY = _height / this._bmdSource.height * _scaleY;
         }
         else
         {
            _displayObject.scaleX = _scaleX;
            _displayObject.scaleY = _scaleY;
         }
         this.handleMaskChanged();
      }
      
      private function handleMaskChanged() : void
      {
         var _loc1_:Number = this._content.width;
         var _loc2_:Number = this._content.height;
         if(_loc1_ == 0 || _loc2_ == 0 || !this._mask)
         {
            return;
         }
         var _loc3_:Graphics = this._mask.graphics;
         _loc3_.clear();
         var _loc4_:Array = FillUtils.fillImage(_loc1_,_loc2_,this._fillMethod,this._fillOrigin,this._fillClockwise,this._fillAmount);
         if(_loc4_ == null || _loc4_.length < 2)
         {
            return;
         }
         _loc3_.moveTo(_loc4_[0],_loc4_[1]);
         _loc3_.beginFill(0);
         var _loc5_:int = 1;
         while(_loc5_ < _loc4_.length / 2)
         {
            _loc3_.lineTo(_loc4_[_loc5_ * 2],_loc4_[_loc5_ * 2 + 1]);
            _loc5_++;
         }
         _loc3_.lineTo(_loc4_[0],_loc4_[1]);
         _loc3_.endFill();
         this._mask.x = this._content.x;
         this._mask.y = this._content.y;
         this._content.mask = this._mask;
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this._content.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         if(Boolean(this._mask))
         {
            this._content.parent.addChild(this._mask);
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this._content.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         if(Boolean(this._mask) && Boolean(this._mask.parent))
         {
            this._mask.parent.removeChild(this._mask);
         }
      }
      
      private function updateBitmap() : void
      {
         var _loc7_:Matrix = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:BitmapData = null;
         if(this._bmdSource == null)
         {
            return;
         }
         var _loc1_:BitmapData = this._bmdSource;
         var _loc2_:Number = this._contentItem.width / sourceWidth;
         var _loc3_:Number = this._contentItem.height / sourceHeight;
         var _loc4_:int = _width * _loc2_;
         var _loc5_:int = _height * _loc3_;
         if(_loc4_ <= 0 || _loc5_ <= 0)
         {
            _loc1_ = null;
         }
         else if(this._bmdSource == this._contentItem.image && (this._bmdSource.width != _loc4_ || this._bmdSource.height != _loc5_))
         {
            if(this._contentItem.scale9Grid != null)
            {
               _loc1_ = ToolSet.scaleBitmapWith9Grid(this._bmdSource,this._contentItem.scale9Grid,_loc4_,_loc5_,this._contentItem.smoothing,this._contentItem.tileGridIndice);
            }
            else if(this._contentItem.scaleByTile)
            {
               _loc1_ = ToolSet.tileBitmap(this._bmdSource,this._bmdSource.rect,_loc4_,_loc5_);
            }
         }
         if(_loc1_ != null && this._flip != FlipType.None)
         {
            _loc7_ = new Matrix();
            _loc8_ = 1;
            _loc9_ = 1;
            if(this._flip == FlipType.Both)
            {
               _loc7_.scale(-1,-1);
               _loc7_.translate(_loc1_.width,_loc1_.height);
            }
            else if(this._flip == FlipType.Horizontal)
            {
               _loc7_.scale(-1,1);
               _loc7_.translate(_loc1_.width,0);
            }
            else
            {
               _loc7_.scale(1,-1);
               _loc7_.translate(0,_loc1_.height);
            }
            _loc10_ = new BitmapData(_loc1_.width,_loc1_.height,_loc1_.transparent,0);
            _loc10_.draw(_loc1_,_loc7_,null,null,null,this._contentItem.smoothing);
            if(_loc1_ != this._bmdSource)
            {
               _loc1_.dispose();
            }
            _loc1_ = _loc10_;
         }
         var _loc6_:BitmapData = this._content.bitmapData;
         if(_loc6_ != _loc1_)
         {
            this._content.bitmapData = _loc1_;
            this._content.smoothing = this._contentItem.smoothing;
         }
         this._content.width = _width;
         this._content.height = _height;
      }
      
      override public function getProp(param1:int) : *
      {
         if(param1 == ObjectPropID.Color)
         {
            return this.color;
         }
         return super.getProp(param1);
      }
      
      override public function setProp(param1:int, param2:*) : void
      {
         if(param1 == ObjectPropID.Color)
         {
            this.color = param2;
         }
         else
         {
            super.setProp(param1,param2);
         }
      }
      
      override public function setup_beforeAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         super.setup_beforeAdd(param1,param2);
         _loc3_ = param1.@color;
         if(Boolean(_loc3_))
         {
            this.color = ToolSet.convertFromHtmlColor(_loc3_);
         }
         _loc3_ = param1.@flip;
         if(Boolean(_loc3_))
         {
            this.flip = FlipType.parse(_loc3_);
         }
         _loc3_ = param1.@fillMethod;
         if(Boolean(_loc3_))
         {
            this.fillMethod = _loc3_;
            _loc3_ = param1.@fillOrigin;
            if(Boolean(_loc3_))
            {
               this.fillOrigin = parseInt(_loc3_);
            }
            this.fillClockwise = param1.@fillClockwise != "false";
            _loc3_ = param1.@fillAmount;
            if(Boolean(_loc3_))
            {
               this.fillAmount = parseFloat(_loc3_);
            }
         }
         else
         {
            this.fillMethod = FillMethod.None;
         }
      }
   }
}

