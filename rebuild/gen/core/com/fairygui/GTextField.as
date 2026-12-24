// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.text.BMGlyph;
   import com.fairygui.text.BitmapFont;
   import com.fairygui.utils.CharSize;
   import com.fairygui.utils.FontUtils;
   import com.fairygui.utils.GTimers;
   import com.fairygui.utils.ToolSet;
   import com.fairygui.utils.UBBParser;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.filters.DropShadowFilter;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   
   public class GTextField extends GObject
   {
      
      private static const GUTTER_X:int = 2;
      
      private static const GUTTER_Y:int = 2;
      
      private static const FONT_SIZE_MIN:int = 12;
      
      protected var _ubbEnabled:Boolean;
      
      protected var _autoSize:int;
      
      protected var _widthAutoSize:Boolean;
      
      protected var _heightAutoSize:Boolean;
      
      protected var _textFormat:TextFormat;
      
      protected var _text:String;
      
      protected var _font:String;
      
      protected var _fontSize:int;
      
      protected var _align:int;
      
      protected var _verticalAlign:int;
      
      protected var _color:uint;
      
      protected var _leading:int;
      
      protected var _letterSpacing:int;
      
      protected var _underline:Boolean;
      
      protected var _bold:Boolean;
      
      protected var _italic:Boolean;
      
      protected var _singleLine:Boolean;
      
      protected var _stroke:int;
      
      protected var _strokeColor:uint;
      
      protected var _shadowOffset:Point;
      
      protected var _textFilters:Array;
      
      protected var _templateVars:Object;
      
      protected var _textField:TextField;
      
      protected var _bitmap:Bitmap;
      
      protected var _bitmapData:BitmapData;
      
      protected var _updatingSize:Boolean;
      
      protected var _requireRender:Boolean;
      
      protected var _sizeDirty:Boolean;
      
      protected var _textWidth:int;
      
      protected var _textHeight:int;
      
      protected var _fontAdjustment:int;
      
      protected var _maxFontSize:int;
      
      protected var _bitmapFont:BitmapFont;
      
      protected var _lines:Vector.<LineInfo>;
      
      private var _needBitmap:Array = [];
      
      public function GTextField()
      {
         super();
         this._textFormat = new TextFormat();
         this._fontSize = 12;
         this._color = 0;
         this._align = AlignType.Left;
         this._verticalAlign = VertAlignType.Top;
         this._text = "";
         this._leading = 3;
         this._autoSize = AutoSizeType.Both;
         this._widthAutoSize = true;
         this._heightAutoSize = true;
         this.updateAutoSize();
      }
      
      override protected function createDisplayObject(param1:DisplayObject = null) : void
      {
         super.createDisplayObject(param1 || new TextField());
         this._textField = _displayObject as TextField;
         this._textField.mouseEnabled = false;
         this._textField.selectable = false;
         this._textField.multiline = true;
         this._textField.width = 10;
         this._textField.height = 1;
      }
      
      private function switchBitmapMode(param1:Boolean) : void
      {
         if(param1 && this.displayObject == this._textField)
         {
            if(this._bitmap == null)
            {
               this._bitmap = new Bitmap();
            }
            switchDisplayObject(this._bitmap);
         }
         else if(!param1 && this.displayObject == this._bitmap)
         {
            switchDisplayObject(this._textField);
         }
      }
      
      override public function dispose() : void
      {
         var _loc1_:BMGlyph = null;
         super.dispose();
         if(Boolean(this._bitmapData))
         {
            this._bitmapData.dispose();
            this._bitmapData = null;
         }
         for each(_loc1_ in this._needBitmap)
         {
            _loc1_.imageItem.removeCallback(this.onImageLoaded);
         }
         this._needBitmap = null;
         this._requireRender = false;
         this._bitmapFont = null;
      }
      
      override public function set text(param1:String) : void
      {
         this._text = param1;
         if(this._text == null)
         {
            this._text = "";
         }
         updateGear(6);
         this._textFormat.size = this._fontSize;
         if(Boolean(parent) && parent._underConstruct)
         {
            this.renderNow();
         }
         else
         {
            this.render();
         }
      }
      
      public function get fullText() : String
      {
         return this._textField.text;
      }
      
      public function get scrollRect() : Rectangle
      {
         return this._textField.scrollRect;
      }
      
      public function set scrollRect(param1:Rectangle) : void
      {
         this._textField.scrollRect = param1;
      }
      
      public function get scrollH() : int
      {
         return this._textField.scrollH;
      }
      
      public function set scrollH(param1:int) : void
      {
         this._textField.scrollH = param1;
      }
      
      public function get maxScrollH() : int
      {
         return this._textField.maxScrollH;
      }
      
      override public function get text() : String
      {
         return this._text;
      }
      
      final public function get font() : String
      {
         return this._font;
      }
      
      public function set font(param1:String) : void
      {
         if(this._font != param1)
         {
            this._font = param1;
            this.updateTextFormat();
         }
      }
      
      final public function get fontSize() : int
      {
         return this._fontSize;
      }
      
      public function set fontSize(param1:int) : void
      {
         if(param1 < 0)
         {
            return;
         }
         if(this._fontSize != param1)
         {
            this._fontSize = param1;
            this.updateTextFormat();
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
            this.updateTextFormat();
         }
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
            this.updateTextFormat();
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
            this.doAlign();
         }
      }
      
      final public function get leading() : int
      {
         return this._leading;
      }
      
      public function set leading(param1:int) : void
      {
         if(this._leading != param1)
         {
            this._leading = param1;
            this.updateTextFormat();
         }
      }
      
      final public function get letterSpacing() : int
      {
         return this._letterSpacing;
      }
      
      public function set letterSpacing(param1:int) : void
      {
         if(this._letterSpacing != param1)
         {
            this._letterSpacing = param1;
            this.updateTextFormat();
         }
      }
      
      final public function get underline() : Boolean
      {
         return this._underline;
      }
      
      public function set underline(param1:Boolean) : void
      {
         if(this._underline != param1)
         {
            this._underline = param1;
            this.updateTextFormat();
         }
      }
      
      final public function get bold() : Boolean
      {
         return this._bold;
      }
      
      public function set bold(param1:Boolean) : void
      {
         if(this._bold != param1)
         {
            this._bold = param1;
            this.updateTextFormat();
         }
      }
      
      final public function get italic() : Boolean
      {
         return this._italic;
      }
      
      public function set italic(param1:Boolean) : void
      {
         if(this._italic != param1)
         {
            this._italic = param1;
            this.updateTextFormat();
         }
      }
      
      public function get singleLine() : Boolean
      {
         return this._singleLine;
      }
      
      public function set singleLine(param1:Boolean) : void
      {
         if(this._singleLine != param1)
         {
            this._singleLine = param1;
            this._textField.multiline = !this._singleLine;
            if(!this._widthAutoSize)
            {
               this._textField.wordWrap = !this._singleLine;
            }
            if(!_underConstruct)
            {
               this.render();
            }
         }
      }
      
      final public function get stroke() : int
      {
         return this._stroke;
      }
      
      public function set stroke(param1:int) : void
      {
         if(this._stroke != param1)
         {
            this._stroke = param1;
            this.updateTextFilters();
         }
      }
      
      final public function get strokeColor() : uint
      {
         return this._strokeColor;
      }
      
      public function set strokeColor(param1:uint) : void
      {
         if(this._strokeColor != param1)
         {
            this._strokeColor = param1;
            this.updateTextFilters();
            updateGear(4);
         }
      }
      
      final public function get shadowOffset() : Point
      {
         return this._shadowOffset;
      }
      
      public function set shadowOffset(param1:Point) : void
      {
         this._shadowOffset = param1;
         this.updateTextFilters();
      }
      
      private function updateTextFilters() : void
      {
         if(Boolean(this._stroke) && this._shadowOffset != null)
         {
            this._textFilters = [new DropShadowFilter(this._stroke,45,this._strokeColor,1,1,1,5,1),new DropShadowFilter(this._stroke,222,this._strokeColor,1,1,1,5,1),new DropShadowFilter(Math.sqrt(Math.pow(this._shadowOffset.x,2) + Math.pow(this._shadowOffset.y,2)),Math.atan2(this._shadowOffset.y,this._shadowOffset.x) * ToolSet.RAD_TO_DEG,this._strokeColor,1,1,2)];
         }
         else if(Boolean(this._stroke))
         {
            this._textFilters = [new DropShadowFilter(this._stroke,45,this._strokeColor,1,1,1,5,1),new DropShadowFilter(this._stroke,222,this._strokeColor,1,1,1,5,1)];
         }
         else if(this._shadowOffset != null)
         {
            this._textFilters = [new DropShadowFilter(Math.sqrt(Math.pow(this._shadowOffset.x,2) + Math.pow(this._shadowOffset.y,2)),Math.atan2(this._shadowOffset.y,this._shadowOffset.x) * ToolSet.RAD_TO_DEG,this._strokeColor,1,1,2)];
         }
         else
         {
            this._textFilters = null;
         }
         this._textField.filters = this._textFilters;
      }
      
      public function set ubbEnabled(param1:Boolean) : void
      {
         if(this._ubbEnabled != param1)
         {
            this._ubbEnabled = param1;
            this.render();
         }
      }
      
      final public function get ubbEnabled() : Boolean
      {
         return this._ubbEnabled;
      }
      
      public function set autoSize(param1:int) : void
      {
         if(this._autoSize != param1)
         {
            this._autoSize = param1;
            this._widthAutoSize = param1 == AutoSizeType.Both;
            this._heightAutoSize = param1 == AutoSizeType.Both || param1 == AutoSizeType.Height;
            this.updateAutoSize();
            this.render();
         }
      }
      
      final public function get autoSize() : int
      {
         return this._autoSize;
      }
      
      public function get textWidth() : int
      {
         if(this._requireRender)
         {
            this.renderNow();
         }
         return this._textWidth;
      }
      
      override public function ensureSizeCorrect() : void
      {
         if(this._sizeDirty && this._requireRender)
         {
            this.renderNow();
         }
      }
      
      protected function updateTextFormat() : void
      {
         var _loc1_:Object = null;
         this._textFormat.size = this._fontSize;
         if(ToolSet.startsWith(this._font,"ui://") && !(this is GRichTextField))
         {
            this._bitmapFont = UIPackage.getBitmapFontByURL(this._font);
            this._fontAdjustment = 0;
         }
         else
         {
            this._bitmapFont = null;
            if(Boolean(this._font))
            {
               this._textFormat.font = UIConfig.fontNameMap[this._font] || this._font;
            }
            else
            {
               this._textFormat.font = UIConfig.fontNameMap[UIConfig.defaultFont];
            }
            _loc1_ = CharSize.getSize(int(this._textFormat.size),this._textFormat.font,this._bold);
            this._fontAdjustment = _loc1_.yIndent;
         }
         if(this.grayed)
         {
            this._textFormat.color = 11184810;
         }
         else
         {
            this._textFormat.color = this._color;
         }
         this._textFormat.align = AlignType.toString(this._align);
         this._textFormat.leading = this._leading - this._fontAdjustment;
         this._textFormat.letterSpacing = this._letterSpacing;
         this._textFormat.bold = this._bold;
         this._textFormat.underline = this._underline;
         this._textFormat.italic = this._italic;
         this._textField.defaultTextFormat = this._textFormat;
         this._textField.embedFonts = FontUtils.isEmbeddedFont(this._textFormat);
         if(!_underConstruct)
         {
            this.render();
         }
      }
      
      protected function updateAutoSize() : void
      {
         if(this._widthAutoSize)
         {
            this._textField.autoSize = TextFieldAutoSize.LEFT;
            this._textField.wordWrap = false;
         }
         else
         {
            this._textField.autoSize = TextFieldAutoSize.NONE;
            this._textField.wordWrap = !this._singleLine;
         }
      }
      
      protected function render() : void
      {
         if(!this._requireRender)
         {
            this._requireRender = true;
            GTimers.inst.add(0,1,this.__render);
         }
         if(!this._sizeDirty && (this._widthAutoSize || this._heightAutoSize))
         {
            this._sizeDirty = true;
            _dispatcher.dispatch(this,GObject.SIZE_DELAY_CHANGE);
         }
      }
      
      private function __render() : void
      {
         if(this._requireRender)
         {
            this.renderNow();
         }
      }
      
      protected function updateTextFieldText(param1:String) : void
      {
         if(this._ubbEnabled)
         {
            this._textField.htmlText = UBBParser.inst.parse(ToolSet.encodeHTML(param1));
            this._maxFontSize = Math.max(this._maxFontSize,UBBParser.inst.maxFontSize);
         }
         else
         {
            this._textField.text = param1;
         }
      }
      
      protected function renderNow() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         this._requireRender = false;
         this._sizeDirty = false;
         if(this._bitmapFont != null)
         {
            this.renderWithBitmapFont();
            return;
         }
         this.switchBitmapMode(false);
         _loc1_ = _width;
         if(_loc1_ != this._textField.width)
         {
            this._textField.width = _loc1_;
         }
         _loc2_ = Math.max(_height,int(this._textFormat.size));
         if(_loc2_ != this._textField.height)
         {
            this._textField.height = _loc2_;
         }
         this._textField.defaultTextFormat = this._textFormat;
         this._maxFontSize = int(this._textFormat.size);
         var _loc3_:String = this._text;
         if(this._templateVars != null)
         {
            _loc3_ = this.parseTemplate(_loc3_);
         }
         var _loc4_:Boolean = this._textField.visible;
         this._textField.visible = false;
         this.updateTextFieldText(_loc3_);
         this._textWidth = Math.ceil(this._textField.textWidth);
         if(this._textWidth > 0)
         {
            this._textWidth += 5;
         }
         this._textHeight = Math.ceil(this._textField.textHeight);
         if(this._textHeight > 0)
         {
            if(this._textField.numLines == 1)
            {
               this._textHeight = CharSize.getSize(this._maxFontSize,this._textFormat.font,this._textFormat.bold).height;
            }
            this._textHeight += 4;
         }
         if(this._autoSize == AutoSizeType.Shrink && (this._textHeight > _height || this._textWidth > _width))
         {
            if(this._textFormat.size > FONT_SIZE_MIN)
            {
               this._textFormat.size = int(this._textFormat.size) - 1;
               this.render();
               return;
            }
         }
         this._textField.visible = _loc4_;
         if(this._widthAutoSize)
         {
            _loc1_ = this._textWidth;
         }
         else
         {
            _loc1_ = _width;
         }
         if(this._heightAutoSize)
         {
            _loc2_ = this._textHeight;
         }
         else
         {
            _loc2_ = _height;
         }
         if(maxHeight > 0 && _loc2_ > maxHeight)
         {
            _loc2_ = maxHeight;
         }
         if(this._textHeight > _loc2_)
         {
            this._textHeight = _loc2_;
         }
         this._textField.height = this._textHeight + this._fontAdjustment + 3;
         if(this._widthAutoSize || this._heightAutoSize)
         {
            this._updatingSize = true;
            if(Boolean(_parent && _parent._underConstruct) && Boolean(_rawWidth == _loc1_) && _rawHeight == _loc2_)
            {
               _dispatcher.dispatch(this,SIZE_CHANGED);
            }
            else
            {
               setSize(_loc1_,_loc2_);
            }
            this._updatingSize = false;
         }
         this.doAlign();
      }
      
      private function renderWithBitmapFont() : void
      {
         var _loc15_:LineInfo = null;
         var _loc22_:int = 0;
         var _loc23_:int = 0;
         var _loc25_:int = 0;
         var _loc26_:int = 0;
         var _loc29_:String = null;
         var _loc30_:int = 0;
         var _loc31_:BMGlyph = null;
         var _loc32_:int = 0;
         var _loc33_:int = 0;
         this.switchBitmapMode(true);
         if(!this._lines)
         {
            this._lines = new Vector.<LineInfo>();
         }
         else
         {
            LineInfo.returnList(this._lines);
         }
         var _loc1_:int = this._letterSpacing;
         var _loc2_:int = this._leading - 1;
         var _loc3_:int = this.width - GUTTER_X * 2;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:String = "";
         var _loc14_:int = GUTTER_Y;
         var _loc16_:Boolean = !this._widthAutoSize && !this._singleLine;
         var _loc17_:Number = this._bitmapFont.resizable ? this._fontSize / this._bitmapFont.size : 1;
         this._textWidth = 0;
         this._textHeight = 0;
         var _loc18_:String = this._text;
         if(this._templateVars != null)
         {
            _loc18_ = this.parseTemplate(_loc18_);
         }
         var _loc19_:int = _loc18_.length;
         var _loc20_:int = 0;
         while(_loc20_ < _loc19_)
         {
            _loc29_ = _loc18_.charAt(_loc20_);
            _loc30_ = _loc29_.charCodeAt(0);
            if(_loc30_ == 10)
            {
               _loc13_ += _loc29_;
               _loc15_ = LineInfo.borrow();
               _loc15_.width = _loc4_;
               if(_loc6_ == 0)
               {
                  if(_loc12_ == 0)
                  {
                     _loc12_ = this._fontSize;
                  }
                  if(_loc5_ == 0)
                  {
                     _loc5_ = _loc12_;
                  }
                  _loc6_ = _loc5_;
               }
               _loc15_.height = _loc5_;
               _loc12_ = _loc5_;
               _loc15_.textHeight = _loc6_;
               _loc15_.text = _loc13_;
               _loc15_.y = _loc14_;
               _loc14_ += _loc15_.height + _loc2_;
               if(_loc15_.width > this._textWidth)
               {
                  this._textWidth = _loc15_.width;
               }
               this._lines.push(_loc15_);
               _loc13_ = "";
               _loc4_ = 0;
               _loc5_ = 0;
               _loc6_ = 0;
               _loc9_ = 0;
               _loc10_ = 0;
               _loc11_ = 0;
            }
            else
            {
               if(_loc30_ >= 65 && _loc30_ <= 90 || _loc30_ >= 97 && _loc30_ <= 122)
               {
                  if(_loc9_ == 0)
                  {
                     _loc10_ = _loc4_;
                  }
                  _loc9_++;
               }
               else
               {
                  if(_loc9_ > 0)
                  {
                     _loc11_ = _loc4_;
                  }
                  _loc9_ = 0;
               }
               if(_loc30_ == 32)
               {
                  _loc7_ = Math.ceil(this._fontSize / 2);
                  _loc8_ = this._fontSize;
               }
               else
               {
                  _loc31_ = this._bitmapFont.glyphs[_loc29_];
                  if(Boolean(_loc31_))
                  {
                     _loc7_ = Math.ceil(_loc31_.advance * _loc17_);
                     _loc8_ = Math.ceil(_loc31_.lineHeight * _loc17_);
                  }
                  else
                  {
                     _loc7_ = 0;
                     _loc8_ = 0;
                  }
               }
               if(_loc8_ > _loc6_)
               {
                  _loc6_ = _loc8_;
               }
               if(_loc8_ > _loc5_)
               {
                  _loc5_ = _loc8_;
               }
               if(_loc4_ != 0)
               {
                  _loc4_ += _loc1_;
               }
               _loc4_ += _loc7_;
               if(!_loc16_ || _loc4_ <= _loc3_)
               {
                  _loc13_ += _loc29_;
               }
               else
               {
                  _loc15_ = LineInfo.borrow();
                  _loc15_.height = _loc5_;
                  _loc15_.textHeight = _loc6_;
                  if(_loc13_.length == 0)
                  {
                     _loc15_.text = _loc29_;
                  }
                  else if(_loc9_ > 0 && _loc11_ > 0)
                  {
                     _loc13_ += _loc29_;
                     _loc32_ = _loc13_.length - _loc9_;
                     _loc15_.text = ToolSet.trimRight(_loc13_.substr(0,_loc32_));
                     _loc15_.width = _loc11_;
                     _loc13_ = _loc13_.substr(_loc32_);
                     _loc4_ -= _loc10_;
                  }
                  else
                  {
                     _loc15_.text = _loc13_;
                     _loc15_.width = _loc4_ - (_loc7_ + _loc1_);
                     _loc13_ = _loc29_;
                     _loc4_ = _loc7_;
                     _loc5_ = _loc8_;
                     _loc6_ = _loc8_;
                  }
                  _loc15_.y = _loc14_;
                  _loc14_ += _loc15_.height + _loc2_;
                  if(_loc15_.width > this._textWidth)
                  {
                     this._textWidth = _loc15_.width;
                  }
                  _loc9_ = 0;
                  _loc10_ = 0;
                  _loc11_ = 0;
                  this._lines.push(_loc15_);
               }
            }
            _loc20_++;
         }
         if(_loc13_.length > 0)
         {
            _loc15_ = LineInfo.borrow();
            _loc15_.width = _loc4_;
            if(_loc5_ == 0)
            {
               _loc5_ = _loc12_;
            }
            if(_loc6_ == 0)
            {
               _loc6_ = _loc5_;
            }
            _loc15_.height = _loc5_;
            _loc15_.textHeight = _loc6_;
            _loc15_.text = _loc13_;
            _loc15_.y = _loc14_;
            if(_loc15_.width > this._textWidth)
            {
               this._textWidth = _loc15_.width;
            }
            this._lines.push(_loc15_);
         }
         if(this._textWidth > 0)
         {
            this._textWidth += GUTTER_X * 2;
         }
         var _loc21_:int = int(this._lines.length);
         if(_loc21_ == 0)
         {
            this._textHeight = 0;
         }
         else
         {
            _loc15_ = this._lines[this._lines.length - 1];
            this._textHeight = _loc15_.y + _loc15_.height + GUTTER_Y;
         }
         if(this._widthAutoSize)
         {
            _loc22_ = this._textWidth;
         }
         else
         {
            _loc22_ = _width;
         }
         if(this._heightAutoSize)
         {
            _loc23_ = this._textHeight;
         }
         else
         {
            _loc23_ = _height;
         }
         if(maxHeight > 0 && _loc23_ > maxHeight)
         {
            _loc23_ = maxHeight;
         }
         if(this._widthAutoSize || this._heightAutoSize)
         {
            this._updatingSize = true;
            if(Boolean(_parent && _parent._underConstruct) && Boolean(_rawWidth == _loc22_) && _rawHeight == _loc23_)
            {
               _dispatcher.dispatch(this,SIZE_CHANGED);
            }
            else
            {
               setSize(_loc22_,_loc23_);
            }
            this._updatingSize = false;
         }
         this.doAlign();
         if(this._bitmapData != null)
         {
            this._bitmapData.dispose();
         }
         if(_loc22_ == 0 || _loc23_ == 0)
         {
            return;
         }
         this._bitmapData = new BitmapData(_loc22_,_loc23_,true,0);
         var _loc24_:int = GUTTER_X;
         _loc3_ = this.width - GUTTER_X * 2;
         var _loc27_:int = int(this._lines.length);
         this._needBitmap = [];
         var _loc28_:int = 0;
         while(_loc28_ < _loc27_)
         {
            _loc15_ = this._lines[_loc28_];
            _loc24_ = GUTTER_X;
            if(this._align == AlignType.Center)
            {
               _loc25_ = (_loc3_ - _loc15_.width) / 2;
            }
            else if(this._align == AlignType.Right)
            {
               _loc25_ = _loc3_ - _loc15_.width;
            }
            else
            {
               _loc25_ = 0;
            }
            _loc19_ = _loc15_.text.length;
            _loc33_ = 0;
            while(_loc33_ < _loc19_)
            {
               _loc29_ = _loc15_.text.charAt(_loc33_);
               _loc30_ = _loc29_.charCodeAt(0);
               if(_loc30_ != 10)
               {
                  if(_loc30_ == 32)
                  {
                     _loc24_ += this._letterSpacing + Math.ceil(this._fontSize / 2);
                  }
                  else
                  {
                     _loc31_ = this._bitmapFont.glyphs[_loc29_];
                     if(_loc31_ != null)
                     {
                        if(!_loc31_.imageItem.loaded)
                        {
                           this._needBitmap.push(_loc31_);
                           _loc31_.imageItem.addCallback(this.onImageLoaded);
                        }
                        _loc26_ = (_loc15_.height + _loc15_.textHeight) / 2 - Math.ceil(_loc31_.lineHeight * _loc17_);
                        this._bitmapFont.draw(this._bitmapData,_loc31_,_loc24_ + _loc25_,_loc15_.y + _loc26_,this._color,_loc17_);
                        _loc24_ += _loc1_ + Math.ceil(_loc31_.advance * _loc17_);
                     }
                     else
                     {
                        _loc24_ += _loc1_;
                     }
                  }
               }
               _loc33_++;
            }
            _loc28_++;
         }
         this._bitmap.bitmapData = this._bitmapData;
         this._bitmap.smoothing = true;
      }
      
      private function onImageLoaded(param1:*) : void
      {
         var _loc2_:BMGlyph = null;
         for each(_loc2_ in this._needBitmap)
         {
            if(!_loc2_.imageItem.loaded)
            {
               return;
            }
            _loc2_.imageItem.removeCallback(this.onImageLoaded);
         }
         this._needBitmap = [];
         this.updateTextFormat();
      }
      
      protected function parseTemplate(param1:String) : String
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc2_:int = 0;
         var _loc7_:String = "";
         while(true)
         {
            _loc3_ = param1.indexOf("{",_loc2_);
            if(_loc3_ == -1)
            {
               break;
            }
            if(_loc3_ > 0 && param1.charCodeAt(_loc3_ - 1) == 92)
            {
               _loc7_ += param1.substring(_loc2_,_loc3_ - 1);
               _loc7_ += "{";
               _loc2_ = _loc3_ + 1;
            }
            else
            {
               _loc7_ += param1.substring(_loc2_,_loc3_);
               _loc2_ = _loc3_;
               _loc3_ = param1.indexOf("}",_loc2_);
               if(_loc3_ == -1)
               {
                  break;
               }
               if(_loc3_ == _loc2_ + 1)
               {
                  _loc7_ += param1.substr(_loc2_,2);
                  _loc2_ = _loc3_ + 1;
               }
               else
               {
                  _loc5_ = param1.substring(_loc2_ + 1,_loc3_);
                  _loc4_ = _loc5_.indexOf("=");
                  if(_loc4_ != -1)
                  {
                     _loc6_ = this._templateVars[_loc5_.substring(0,_loc4_)];
                     if(_loc6_ == null)
                     {
                        _loc7_ += _loc5_.substring(_loc4_ + 1);
                     }
                     else
                     {
                        _loc7_ += _loc6_;
                     }
                  }
                  else
                  {
                     _loc6_ = this._templateVars[_loc5_];
                     if(_loc6_ != null)
                     {
                        _loc7_ += _loc6_;
                     }
                  }
                  _loc2_ = _loc3_ + 1;
               }
            }
         }
         if(_loc2_ < param1.length)
         {
            _loc7_ += param1.substr(_loc2_);
         }
         return _loc7_;
      }
      
      public function get templateVars() : Object
      {
         return this._templateVars;
      }
      
      public function set templateVars(param1:Object) : void
      {
         if(this._templateVars == null && param1 == null)
         {
            return;
         }
         this._templateVars = param1;
         this.flushVars();
      }
      
      public function setVar(param1:String, param2:String) : GTextField
      {
         if(!this._templateVars)
         {
            this._templateVars = {};
         }
         this._templateVars[param1] = param2;
         return this;
      }
      
      public function flushVars() : void
      {
         this.render();
      }
      
      override protected function handleSizeChanged() : void
      {
         if(!this._updatingSize)
         {
            if(!this._widthAutoSize)
            {
               this.render();
            }
            else
            {
               this.doAlign();
            }
         }
      }
      
      override protected function handleGrayedChanged() : void
      {
         if(Boolean(this._bitmapFont))
         {
            super.handleGrayedChanged();
         }
         this.updateTextFormat();
      }
      
      protected function doAlign() : void
      {
         var _loc1_:Number = NaN;
         if(this._verticalAlign == VertAlignType.Top)
         {
            _yOffset = 0;
         }
         else
         {
            if(this._textHeight == 0)
            {
               _loc1_ = this.height - int(this._textFormat.size);
            }
            else
            {
               _loc1_ = this.height - this._textHeight;
            }
            if(this._verticalAlign == VertAlignType.Middle)
            {
               _yOffset = int(_loc1_ / 2);
            }
            else
            {
               _yOffset = int(_loc1_);
            }
         }
         _yOffset -= this._fontAdjustment;
         if(Boolean(displayObject))
         {
            displayObject.y = this.y + _yOffset;
         }
      }
      
      override public function getProp(param1:int) : *
      {
         switch(param1)
         {
            case ObjectPropID.Color:
               return this.color;
            case ObjectPropID.OutlineColor:
               return this.strokeColor;
            case ObjectPropID.FontSize:
               return this.fontSize;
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
            case ObjectPropID.OutlineColor:
               this.strokeColor = param2;
               break;
            case ObjectPropID.FontSize:
               this.fontSize = param2;
               break;
            default:
               super.setProp(param1,param2);
         }
      }
      
      override public function setup_beforeAdd(param1:XML, param2:String) : void
      {
         var _loc3_:String = null;
         var _loc4_:Array = null;
         super.setup_beforeAdd(param1,param2);
         _loc3_ = param1.@font;
         if(Boolean(_loc3_))
         {
            this._font = transformUrl(_loc3_,param2);
         }
         _loc3_ = param1.@fontSize;
         if(Boolean(_loc3_))
         {
            this._fontSize = parseInt(_loc3_);
         }
         _loc3_ = param1.@color;
         if(Boolean(_loc3_))
         {
            this._color = ToolSet.convertFromHtmlColor(_loc3_);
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
         _loc3_ = param1.@leading;
         if(Boolean(_loc3_))
         {
            this._leading = parseInt(_loc3_);
         }
         else
         {
            this._leading = 3;
         }
         _loc3_ = param1.@letterSpacing;
         if(Boolean(_loc3_))
         {
            this._letterSpacing = parseInt(_loc3_);
         }
         this._ubbEnabled = param1.@ubb == "true";
         _loc3_ = param1.@autoSize;
         if(Boolean(_loc3_))
         {
            this._autoSize = AutoSizeType.parse(_loc3_);
            this._widthAutoSize = this._autoSize == AutoSizeType.Both;
            this._heightAutoSize = this._autoSize == AutoSizeType.Both || this._autoSize == AutoSizeType.Height;
            this.updateAutoSize();
         }
         this._underline = param1.@underline == "true";
         this._italic = param1.@italic == "true";
         this._bold = param1.@bold == "true";
         this.singleLine = param1.@singleLine == "true";
         _loc3_ = param1.@strokeColor;
         if(Boolean(_loc3_))
         {
            this._strokeColor = ToolSet.convertFromHtmlColor(_loc3_);
            _loc3_ = param1.@strokeSize;
            if(Boolean(_loc3_))
            {
               this._stroke = parseInt(_loc3_);
            }
            else
            {
               this._stroke = 1;
            }
         }
         _loc3_ = param1.@shadowColor;
         if(Boolean(_loc3_))
         {
            if(!this._stroke)
            {
               this._strokeColor = ToolSet.convertFromHtmlColor(_loc3_);
            }
            _loc3_ = param1.@shadowOffset;
            if(Boolean(_loc3_))
            {
               _loc4_ = _loc3_.split(",");
               this._shadowOffset = new Point(parseFloat(_loc4_[0]),parseFloat(_loc4_[1]));
            }
         }
         if(Boolean(this._stroke) || this._shadowOffset != null)
         {
            this.updateTextFilters();
         }
         if(param1.@vars == "true")
         {
            this._templateVars = {};
         }
      }
      
      override public function setup_afterAdd(param1:XML, param2:String) : void
      {
         super.setup_afterAdd(param1,param2);
         this.updateTextFormat();
         var _loc3_:String = param1.@text;
         if(Boolean(_loc3_))
         {
            this.text = _loc3_;
         }
         this._sizeDirty = false;
      }
   }
}

class LineInfo
{
   
   private static var pool:Array = [];
   
   public var width:int;
   
   public var height:int;
   
   public var textHeight:int;
   
   public var text:String;
   
   public var y:int;
   
   public function LineInfo()
   {
      super();
   }
   
   public static function borrow() : LineInfo
   {
      var _loc1_:LineInfo = null;
      if(Boolean(pool.length))
      {
         _loc1_ = pool.pop();
         _loc1_.width = 0;
         _loc1_.height = 0;
         _loc1_.textHeight = 0;
         _loc1_.text = null;
         _loc1_.y = 0;
         return _loc1_;
      }
      return new LineInfo();
   }
   
   public static function returns(param1:LineInfo) : void
   {
      pool.push(param1);
   }
   
   public static function returnList(param1:Vector.<LineInfo>) : void
   {
      var _loc2_:LineInfo = null;
      for each(_loc2_ in param1)
      {
         pool.push(_loc2_);
      }
      param1.length = 0;
   }
}
