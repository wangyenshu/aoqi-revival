// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.display.MovieClip;
   import com.fairygui.utils.ToolSet;
   import flash.display.DisplayObject;
   import flash.geom.ColorTransform;
   import flash.geom.Rectangle;
   
   public class GMovieClip extends GObject
   {
      
      private var _movieClip:MovieClip;
      
      private var _color:uint;
      
      public function GMovieClip()
      {
         super();
         this._color = 16777215;
      }
      
      override protected function createDisplayObject(param1:DisplayObject = null) : void
      {
         super.createDisplayObject(param1 || new MovieClip());
         this._movieClip = _displayObject as MovieClip;
         this._movieClip.mouseEnabled = false;
         this._movieClip.mouseChildren = false;
      }
      
      public function gotoAndStop(param1:int) : void
      {
         this.playing = false;
         this.frame = param1;
      }
      
      public function gotoAndPlay(param1:int, param2:Function = null) : void
      {
         this.setPlaySettings(param1,-1,1,-1,param2);
         this.playing = true;
      }
      
      public function play() : void
      {
         this.setPlaySettings(this.frame);
         this.playing = true;
      }
      
      final public function get playing() : Boolean
      {
         return this._movieClip.playing;
      }
      
      final public function set playing(param1:Boolean) : void
      {
         if(this._movieClip.playing != param1)
         {
            this._movieClip.playing = param1;
            updateGear(5);
         }
      }
      
      final public function get frame() : int
      {
         return this._movieClip.frame;
      }
      
      public function set frame(param1:int) : void
      {
         if(this._movieClip.frame != param1)
         {
            this._movieClip.frame = param1;
            updateGear(5);
         }
      }
      
      final public function get timeScale() : Number
      {
         return this._movieClip.timeScale;
      }
      
      public function set timeScale(param1:Number) : void
      {
         this._movieClip.timeScale = param1;
      }
      
      public function rewind() : void
      {
         this._movieClip.rewind();
      }
      
      public function syncStatus(param1:GMovieClip) : void
      {
         this._movieClip.syncStatus(param1._movieClip);
      }
      
      public function advance(param1:int) : void
      {
         this._movieClip.advance(param1);
      }
      
      public function setPlaySettings(param1:int = 0, param2:int = -1, param3:int = 0, param4:int = -1, param5:Function = null) : void
      {
         this._movieClip.setPlaySettings(param1,param2,param3,param4,param5);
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
         var _loc1_:ColorTransform = this._movieClip.transform.colorTransform;
         _loc1_.redMultiplier = (this._color >> 16 & 0xFF) / 255;
         _loc1_.greenMultiplier = (this._color >> 8 & 0xFF) / 255;
         _loc1_.blueMultiplier = (this._color & 0xFF) / 255;
         this._movieClip.transform.colorTransform = _loc1_;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
      
      override public function constructFromResource() : void
      {
         var _loc1_:PackageItem = packageItem.getBranch();
         sourceWidth = _loc1_.width;
         sourceHeight = _loc1_.height;
         initWidth = sourceWidth;
         initHeight = sourceHeight;
         setSize(sourceWidth,sourceHeight);
         _loc1_ = _loc1_.getHighResolution();
         if(_loc1_.loaded)
         {
            this.__movieClipLoaded(_loc1_);
         }
         else
         {
            _loc1_.owner.addItemCallback(_loc1_,this.__movieClipLoaded);
         }
      }
      
      private function __movieClipLoaded(param1:PackageItem) : void
      {
         this._movieClip.interval = param1.interval;
         this._movieClip.swing = param1.swing;
         this._movieClip.repeatDelay = param1.repeatDelay;
         this._movieClip.frames = param1.frames;
         this._movieClip.boundsRect = new Rectangle(0,0,sourceWidth,sourceHeight);
         this._movieClip.smoothing = param1.smoothing;
         this.handleSizeChanged();
      }
      
      override protected function handleSizeChanged() : void
      {
         this.handleScaleChanged();
      }
      
      override protected function handleScaleChanged() : void
      {
         if(_displayObject == null)
         {
            return;
         }
         if(Boolean(this._movieClip.boundsRect))
         {
            _displayObject.scaleX = _width / this._movieClip.boundsRect.width * _scaleX;
            _displayObject.scaleY = _height / this._movieClip.boundsRect.height * _scaleY;
         }
         else
         {
            _displayObject.scaleX = _scaleX;
            _displayObject.scaleY = _scaleY;
         }
      }
      
      override public function getProp(param1:int) : *
      {
         switch(param1)
         {
            case ObjectPropID.Color:
               return this.color;
            case ObjectPropID.Playing:
               return this.playing;
            case ObjectPropID.Frame:
               return this.frame;
            case ObjectPropID.TimeScale:
               return this.timeScale;
            default:
               return super.getProp(param1);
         }
      }
      
      override public function setProp(param1:int, param2:*) : void
      {
         switch(param1)
         {
            case ObjectPropID.Color:
               this.color = param2;
               break;
            case ObjectPropID.Playing:
               this.playing = param2;
               break;
            case ObjectPropID.Frame:
               this.frame = param2;
               break;
            case ObjectPropID.TimeScale:
               this.timeScale = param2;
               break;
            case ObjectPropID.DeltaTime:
               this.advance(param2);
               break;
            default:
               super.setProp(param1,param2);
         }
      }
      
      override public function setup_beforeAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         super.setup_beforeAdd(param1,param2);
         _loc3_ = param1.@frame;
         if(Boolean(_loc3_))
         {
            this._movieClip.frame = parseInt(_loc3_);
         }
         _loc3_ = param1.@playing;
         this._movieClip.playing = _loc3_ != "false";
         _loc3_ = param1.@color;
         if(Boolean(_loc3_))
         {
            this.color = ToolSet.convertFromHtmlColor(_loc3_);
         }
      }
   }
}

