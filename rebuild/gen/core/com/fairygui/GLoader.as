// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.display.MovieClip;
   import com.fairygui.utils.ToolSet;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.Loader;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.geom.ColorTransform;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   
   public class GLoader extends GObject
   {
      
      private static var _errorSignPool:GObjectPool = new GObjectPool();
      
      private var _url:String;
      
      private var _align:int;
      
      private var _verticalAlign:int;
      
      private var _autoSize:Boolean;
      
      private var _fill:int;
      
      private var _shrinkOnly:Boolean;
      
      private var _showErrorSign:Boolean;
      
      private var _playing:Boolean;
      
      private var _frame:int;
      
      private var _color:uint;
      
      private var _contentItem:PackageItem;
      
      private var _contentSourceWidth:int;
      
      private var _contentSourceHeight:int;
      
      private var _contentWidth:int;
      
      private var _contentHeight:int;
      
      private var _container:Sprite;
      
      private var _content:DisplayObject;
      
      private var _errorSign:GObject;
      
      private var _content2:GComponent;
      
      private var _updatingLayout:Boolean;
      
      private var _loading:int;
      
      private var _externalLoader:Loader;
      
      private var _initExternalURLBeforeLoadSuccess:String;
      
      public function GLoader()
      {
         super();
         this._playing = true;
         this._url = "";
         this._align = AlignType.Left;
         this._verticalAlign = VertAlignType.Top;
         this._showErrorSign = true;
         this._color = 16777215;
      }
      
      override protected function createDisplayObject(param1:DisplayObject = null) : void
      {
         super.createDisplayObject(param1 || new Sprite());
         this._container = _displayObject as Sprite;
      }
      
      override public function dispose() : void
      {
         if(this._contentItem != null)
         {
            if(this._loading == 1)
            {
               this._contentItem.owner.removeItemCallback(this._contentItem,this.__imageLoaded);
            }
            else if(this._loading == 2)
            {
               this._contentItem.owner.removeItemCallback(this._contentItem,this.__movieClipLoaded);
            }
         }
         else if(this._content != null)
         {
            this.freeExternal(this._content);
         }
         if(this._content2 != null)
         {
            this._content2.dispose();
         }
         super.dispose();
      }
      
      final public function get url() : String
      {
         return this._url;
      }
      
      public function set url(param1:String) : void
      {
         if(this._url == param1)
         {
            return;
         }
         this._url = param1;
         this.loadContent();
         updateGear(7);
      }
      
      override public function get icon() : String
      {
         return this._url;
      }
      
      override public function set icon(param1:String) : void
      {
         this.url = param1;
      }
      
      final public function get align() : int
      {
         return this._align;
      }
      
      public function set align(param1:int) : void
      {
         if(this._align != param1)
         {
            this._align = param1;
            this.updateLayout();
         }
      }
      
      final public function get verticalAlign() : int
      {
         return this._verticalAlign;
      }
      
      public function set verticalAlign(param1:int) : void
      {
         if(this._verticalAlign != param1)
         {
            this._verticalAlign = param1;
            this.updateLayout();
         }
      }
      
      final public function get fill() : int
      {
         return this._fill;
      }
      
      public function set fill(param1:int) : void
      {
         if(this._fill != param1)
         {
            this._fill = param1;
            this.updateLayout();
         }
      }
      
      final public function get shrinkOnly() : Boolean
      {
         return this._shrinkOnly;
      }
      
      public function set shrinkOnly(param1:Boolean) : void
      {
         if(this._shrinkOnly != param1)
         {
            this._shrinkOnly = param1;
            this.updateLayout();
         }
      }
      
      final public function get autoSize() : Boolean
      {
         return this._autoSize;
      }
      
      public function set autoSize(param1:Boolean) : void
      {
         if(this._autoSize != param1)
         {
            this._autoSize = param1;
            this.updateLayout();
         }
      }
      
      final public function get playing() : Boolean
      {
         return this._playing;
      }
      
      public function set playing(param1:Boolean) : void
      {
         if(this._playing != param1)
         {
            this._playing = param1;
            if(this._content is com.fairygui.display.MovieClip)
            {
               com.fairygui.display.MovieClip(this._content).playing = param1;
            }
            else if(this._content is flash.display.MovieClip)
            {
               flash.display.MovieClip(this._content).stop();
            }
            updateGear(5);
         }
      }
      
      final public function get frame() : int
      {
         return this._frame;
      }
      
      public function set frame(param1:int) : void
      {
         if(this._frame != param1)
         {
            this._frame = param1;
            if(this._content is com.fairygui.display.MovieClip)
            {
               com.fairygui.display.MovieClip(this._content).frame = param1;
            }
            else if(this._content is flash.display.MovieClip)
            {
               if(this._playing)
               {
                  flash.display.MovieClip(this._content).gotoAndPlay(this._frame + 1);
               }
               else
               {
                  flash.display.MovieClip(this._content).gotoAndStop(this._frame + 1);
               }
            }
            updateGear(5);
         }
      }
      
      final public function get color() : uint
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
         var _loc1_:ColorTransform = this._container.transform.colorTransform;
         _loc1_.redMultiplier = (this._color >> 16 & 0xFF) / 255;
         _loc1_.greenMultiplier = (this._color >> 8 & 0xFF) / 255;
         _loc1_.blueMultiplier = (this._color & 0xFF) / 255;
         this._container.transform.colorTransform = _loc1_;
      }
      
      final public function get showErrorSign() : Boolean
      {
         return this._showErrorSign;
      }
      
      public function set showErrorSign(param1:Boolean) : void
      {
         this._showErrorSign = param1;
      }
      
      public function get texture() : BitmapData
      {
         if(this._content is Bitmap)
         {
            return Bitmap(this._content).bitmapData;
         }
         return null;
      }
      
      public function set texture(param1:BitmapData) : void
      {
         this.url = null;
         if(!(this._content is Bitmap))
         {
            this._content = new Bitmap();
            this._container.addChild(this._content);
         }
         else
         {
            this._container.addChild(this._content);
         }
         Bitmap(this._content).bitmapData = param1;
         this._contentSourceWidth = param1.width;
         this._contentSourceHeight = param1.height;
         this.updateLayout();
      }
      
      public function get component() : GComponent
      {
         return this._content2;
      }
      
      protected function loadContent() : void
      {
         this.clearContent();
         if(!this._url)
         {
            return;
         }
         if(ToolSet.startsWith(this._url,"ui://"))
         {
            this.loadFromPackage(this._url);
         }
         else
         {
            this.loadExternal();
         }
      }
      
      protected function loadFromPackage(param1:String) : void
      {
         var _loc2_:GObject = null;
         this._contentItem = UIPackage.getItemByURL(param1);
         if(this._contentItem != null)
         {
            this._contentItem = this._contentItem.getBranch();
            this._contentSourceWidth = this._contentItem.width;
            this._contentSourceHeight = this._contentItem.height;
            if(this._autoSize)
            {
               this.setSize(this._contentSourceWidth,this._contentSourceHeight);
            }
            this._contentItem = this._contentItem.getHighResolution();
            if(this._contentItem.type == PackageItemType.Image)
            {
               if(this._contentItem.loaded)
               {
                  this.__imageLoaded(this._contentItem);
               }
               else
               {
                  this._loading = 1;
                  this._contentItem.owner.addItemCallback(this._contentItem,this.__imageLoaded);
               }
            }
            else if(this._contentItem.type == PackageItemType.MovieClip)
            {
               if(this._contentItem.loaded)
               {
                  this.__movieClipLoaded(this._contentItem);
               }
               else
               {
                  this._loading = 2;
                  this._contentItem.owner.addItemCallback(this._contentItem,this.__movieClipLoaded);
               }
            }
            else if(this._contentItem.type == PackageItemType.Swf)
            {
               this._loading = 2;
               this._contentItem.owner.addItemCallback(this._contentItem,this.__swfLoaded);
            }
            else if(this._contentItem.type == PackageItemType.Component)
            {
               _loc2_ = UIPackage.createObjectFromURL(param1);
               if(!_loc2_)
               {
                  this.setErrorState();
               }
               else if(!(_loc2_ is GComponent))
               {
                  _loc2_.dispose();
                  this.setErrorState();
               }
               else
               {
                  this._content2 = _loc2_.asCom;
                  this._container.addChild(this._content2.displayObject);
                  this.updateLayout();
               }
            }
            else
            {
               this.setErrorState();
            }
         }
         else
         {
            this.setErrorState();
         }
      }
      
      private function __imageLoaded(param1:PackageItem) : void
      {
         this._loading = 0;
         if(param1.image == null)
         {
            this.setErrorState();
         }
         else
         {
            if(!(this._content is Bitmap))
            {
               this._content = new Bitmap();
               this._container.addChild(this._content);
            }
            else
            {
               this._container.addChild(this._content);
            }
            Bitmap(this._content).bitmapData = param1.image;
            Bitmap(this._content).smoothing = param1.smoothing;
            this.updateLayout();
         }
      }
      
      private function __movieClipLoaded(param1:PackageItem) : void
      {
         this._loading = 0;
         if(!(this._content is com.fairygui.display.MovieClip))
         {
            this._content = new com.fairygui.display.MovieClip();
            this._container.addChild(this._content);
         }
         else
         {
            this._container.addChild(this._content);
         }
         com.fairygui.display.MovieClip(this._content).interval = param1.interval;
         com.fairygui.display.MovieClip(this._content).frames = param1.frames;
         com.fairygui.display.MovieClip(this._content).repeatDelay = param1.repeatDelay;
         com.fairygui.display.MovieClip(this._content).swing = param1.swing;
         com.fairygui.display.MovieClip(this._content).boundsRect = new Rectangle(0,0,param1.width,param1.height);
         this.updateLayout();
      }
      
      private function __swfLoaded(param1:DisplayObject) : void
      {
         var content:DisplayObject = param1;
         this._loading = 0;
         if(Boolean(this._content))
         {
            this._container.removeChild(this._content);
         }
         this._content = DisplayObject(content);
         if(Boolean(this._content))
         {
            try
            {
               this._container.addChild(this._content);
            }
            catch(e:Error)
            {
               _content = null;
            }
         }
         if(Boolean(this._content) && this._content is flash.display.MovieClip)
         {
            if(this._playing)
            {
               flash.display.MovieClip(this._content).gotoAndPlay(this._frame + 1);
            }
            else
            {
               flash.display.MovieClip(this._content).gotoAndStop(this._frame + 1);
            }
         }
         this.updateLayout();
      }
      
      protected function loadExternal() : void
      {
         if(!this._externalLoader)
         {
            this._externalLoader = new Loader();
            this._externalLoader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.__externalLoadCompleted);
            this._externalLoader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.__externalLoadFailed);
         }
         this._initExternalURLBeforeLoadSuccess = this._url;
         this._externalLoader.load(new URLRequest(this.url));
      }
      
      protected function freeExternal(param1:DisplayObject) : void
      {
      }
      
      final protected function onExternalLoadSuccess(param1:DisplayObject) : void
      {
         this._content = param1;
         this._container.addChild(this._content);
         if(Boolean(param1.loaderInfo) && param1.loaderInfo != displayObject.loaderInfo)
         {
            this._contentSourceWidth = param1.loaderInfo.width;
            this._contentSourceHeight = param1.loaderInfo.height;
         }
         else
         {
            this._contentSourceWidth = param1.width;
            this._contentSourceHeight = param1.height;
         }
         this.updateLayout();
      }
      
      final protected function onExternalLoadFailed() : void
      {
         this.setErrorState();
      }
      
      private function __externalLoadCompleted(param1:Event) : void
      {
         if(this._initExternalURLBeforeLoadSuccess == this._url)
         {
            this.onExternalLoadSuccess(this._externalLoader.content);
         }
         this._initExternalURLBeforeLoadSuccess = null;
      }
      
      private function __externalLoadFailed(param1:Event) : void
      {
         this.onExternalLoadFailed();
      }
      
      private function setErrorState() : void
      {
         if(!this._showErrorSign)
         {
            return;
         }
         if(this._errorSign == null)
         {
            if(UIConfig.loaderErrorSign != null)
            {
               this._errorSign = _errorSignPool.getObject(UIConfig.loaderErrorSign);
            }
         }
         if(this._errorSign != null)
         {
            this._errorSign.setSize(this.width,this.height);
            this._container.addChild(this._errorSign.displayObject);
         }
      }
      
      private function clearErrorState() : void
      {
         if(this._errorSign != null)
         {
            this._container.removeChild(this._errorSign.displayObject);
            _errorSignPool.returnObject(this._errorSign);
            this._errorSign = null;
         }
      }
      
      private function updateLayout() : void
      {
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         if(this._content2 == null && this._content == null)
         {
            if(this._autoSize)
            {
               this._updatingLayout = true;
               this.setSize(50,30);
               this._updatingLayout = false;
            }
            return;
         }
         this._contentWidth = this._contentSourceWidth;
         this._contentHeight = this._contentSourceHeight;
         var _loc1_:Number = 1;
         var _loc2_:Number = 1;
         if(this._autoSize)
         {
            this._updatingLayout = true;
            if(this._contentWidth == 0)
            {
               this._contentWidth = 50;
            }
            if(this._contentHeight == 0)
            {
               this._contentHeight = 30;
            }
            this.setSize(this._contentWidth,this._contentHeight);
            this._updatingLayout = false;
            if(_width == this._contentWidth && _height == this._contentHeight)
            {
               if(this._content2 != null)
               {
                  this._content2.setXY(0,0);
                  this._content2.setScale(_loc1_,_loc2_);
               }
               else
               {
                  this._content.x = 0;
                  this._content.y = 0;
                  if(this._content is Bitmap)
                  {
                     _loc1_ = this._contentSourceWidth / this._content.width;
                     _loc2_ = this._contentSourceHeight / this._content.height;
                  }
                  this._content.scaleX = _loc1_;
                  this._content.scaleY = _loc2_;
               }
               return;
            }
         }
         if(this._fill != LoaderFillType.None)
         {
            _loc1_ = _width / this._contentSourceWidth;
            _loc2_ = _height / this._contentSourceHeight;
            if(_loc1_ != 1 || _loc2_ != 1)
            {
               if(this._fill == LoaderFillType.ScaleMatchHeight)
               {
                  _loc1_ = _loc2_;
               }
               else if(this._fill == LoaderFillType.ScaleMatchWidth)
               {
                  _loc2_ = _loc1_;
               }
               else if(this._fill == LoaderFillType.Scale)
               {
                  if(_loc1_ > _loc2_)
                  {
                     _loc1_ = _loc2_;
                  }
                  else
                  {
                     _loc2_ = _loc1_;
                  }
               }
               else if(this._fill == LoaderFillType.ScaleNoBorder)
               {
                  if(_loc1_ > _loc2_)
                  {
                     _loc2_ = _loc1_;
                  }
                  else
                  {
                     _loc1_ = _loc2_;
                  }
               }
               if(this._shrinkOnly)
               {
                  if(_loc1_ > 1)
                  {
                     _loc1_ = 1;
                  }
                  if(_loc2_ > 1)
                  {
                     _loc2_ = 1;
                  }
               }
               this._contentWidth = this._contentSourceWidth * _loc1_;
               this._contentHeight = this._contentSourceHeight * _loc2_;
            }
         }
         if(this._content2 != null)
         {
            this._content2.setScale(_loc1_,_loc2_);
         }
         else if(Boolean(this._contentItem) && this._contentItem.type == PackageItemType.Image)
         {
            this.resizeImage();
         }
         else
         {
            this._content.scaleX = _loc1_;
            this._content.scaleY = _loc2_;
         }
         if(this._align == AlignType.Center)
         {
            _loc3_ = int((this.width - this._contentWidth) / 2);
         }
         else if(this._align == AlignType.Right)
         {
            _loc3_ = this.width - this._contentWidth;
         }
         else
         {
            _loc3_ = 0;
         }
         if(this._verticalAlign == VertAlignType.Middle)
         {
            _loc4_ = int((this.height - this._contentHeight) / 2);
         }
         else if(this._verticalAlign == VertAlignType.Bottom)
         {
            _loc4_ = this.height - this._contentHeight;
         }
         else
         {
            _loc4_ = 0;
         }
         if(this._content2 != null)
         {
            this._content2.setXY(_loc3_,_loc4_);
         }
         else
         {
            this._content.x = _loc3_;
            this._content.y = _loc4_;
         }
      }
      
      private function clearContent() : void
      {
         this.clearErrorState();
         if(this._content != null && this._content.parent != null)
         {
            this._container.removeChild(this._content);
         }
         if(this._content2 != null)
         {
            this._container.removeChild(this._content2.displayObject);
            this._content2.dispose();
            this._content2 = null;
         }
         if(this._contentItem != null)
         {
            if(this._loading == 1)
            {
               this._contentItem.owner.removeItemCallback(this._contentItem,this.__imageLoaded);
            }
            else if(this._loading == 2)
            {
               this._contentItem.owner.removeItemCallback(this._contentItem,this.__movieClipLoaded);
            }
         }
         else if(this._content != null)
         {
            this.freeExternal(this._content);
         }
         this._contentItem = null;
         this._loading = 0;
      }
      
      override protected function handleSizeChanged() : void
      {
         if(!this._updatingLayout)
         {
            this.updateLayout();
         }
      }
      
      private function resizeImage() : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:BitmapData = null;
         var _loc7_:BitmapData = null;
         var _loc1_:BitmapData = this._contentItem.image;
         if(_loc1_ == null)
         {
            return;
         }
         if(this._contentItem.scale9Grid != null || this._contentItem.scaleByTile)
         {
            this._content.scaleX = 1;
            this._content.scaleY = 1;
            _loc2_ = this._contentItem.width / this._contentSourceWidth;
            _loc3_ = this._contentItem.height / this._contentSourceHeight;
            _loc4_ = this._contentWidth * _loc2_;
            _loc5_ = this._contentHeight * _loc3_;
            _loc6_ = Bitmap(this._content).bitmapData;
            if(_loc1_.width == _loc4_ && _loc1_.height == _loc5_)
            {
               _loc7_ = _loc1_;
            }
            else if(_loc4_ == 0 || _loc5_ == 0)
            {
               _loc7_ = null;
            }
            else if(this._contentItem.scale9Grid != null)
            {
               _loc7_ = ToolSet.scaleBitmapWith9Grid(_loc1_,this._contentItem.scale9Grid,_loc4_,_loc5_,this._contentItem.smoothing,this._contentItem.tileGridIndice);
            }
            else
            {
               _loc7_ = ToolSet.tileBitmap(_loc1_,_loc1_.rect,_loc4_,_loc5_);
            }
            if(_loc6_ != _loc7_)
            {
               if(Boolean(_loc6_) && _loc6_ != _loc1_)
               {
                  _loc6_.dispose();
               }
               Bitmap(this._content).bitmapData = _loc7_;
            }
            Bitmap(this._content).width = this._contentWidth;
            Bitmap(this._content).height = this._contentHeight;
         }
         else
         {
            this._content.scaleX = this._contentWidth / _loc1_.width;
            this._content.scaleY = this._contentHeight / _loc1_.height;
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
               if(this._content is com.fairygui.display.MovieClip)
               {
                  return com.fairygui.display.MovieClip(this._content).timeScale;
               }
               return 1;
               break;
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
               if(this._content is com.fairygui.display.MovieClip)
               {
                  com.fairygui.display.MovieClip(this._content).timeScale = param2;
               }
               break;
            case ObjectPropID.DeltaTime:
               if(this._content is com.fairygui.display.MovieClip)
               {
                  com.fairygui.display.MovieClip(this._content).advance(param2);
               }
               break;
            default:
               super.setProp(param1,param2);
         }
      }
      
      override public function setup_beforeAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         super.setup_beforeAdd(param1,param2);
         _loc3_ = param1.@url;
         if(Boolean(_loc3_))
         {
            this._url = transformUrl(_loc3_,param2);
         }
         _loc3_ = param1.@align;
         if(Boolean(_loc3_))
         {
            this._align = AlignType.parse(_loc3_);
         }
         _loc3_ = param1.@vAlign;
         if(Boolean(_loc3_))
         {
            this._verticalAlign = VertAlignType.parse(_loc3_);
         }
         _loc3_ = param1.@fill;
         if(Boolean(_loc3_))
         {
            this._fill = LoaderFillType.parse(_loc3_);
         }
         this._shrinkOnly = param1.@shrinkOnly == "true";
         this._autoSize = param1.@autoSize == "true";
         _loc3_ = param1.@errorSign;
         if(Boolean(_loc3_))
         {
            this._showErrorSign = _loc3_ == "true";
         }
         this._playing = param1.@playing != "false";
         _loc3_ = param1.@color;
         if(Boolean(_loc3_))
         {
            this.color = ToolSet.convertFromHtmlColor(_loc3_);
         }
         if(Boolean(this._url))
         {
            this.loadContent();
         }
      }
   }
}

