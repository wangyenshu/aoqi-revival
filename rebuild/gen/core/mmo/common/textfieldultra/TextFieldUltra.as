// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.textfieldultra
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.face.IFaceService;
   import mmo.region.Translator;
   
   public class TextFieldUltra extends Sprite implements IDispose
   {
      
      public static const DYNAMIC:String = "dynamic";
      
      public static const INPUT:String = "input";
      
      private static const ADJUST_TYPE_INSERT:String = "adjust_type_insert";
      
      private static const ADJUST_TYPE_CHANGE:String = "adjust_type_change";
      
      private const PLACEHOLDER:String = "　";
      
      private const PLACEHOLDER_FONT:String = "宋体";
      
      private const PLACEHOLDER_COLOR:uint = 16777215;
      
      private var textField_:TextField;
      
      private var defaultTextFormat_:TextFormat;
      
      private var length_:int;
      
      private var spriteContainer_:Sprite;
      
      private var selectBegin:int;
      
      private var selectEnd:int;
      
      private var scrollV:int;
      
      private var spriteMask:Shape;
      
      private var replacing:Boolean;
      
      public var textFormat:Dictionary;
      
      public var spriteVspace:int;
      
      public var spriteHspace:int;
      
      public var autoScroll:Boolean;
      
      public var autoScrollV:int = 0;
      
      public function TextFieldUltra(param1:Number, param2:Number, param3:String = "dynamic")
      {
         super();
         this.initTextField(param1,param2);
         addChild(this.textField_);
         this.spriteContainer_ = new Sprite();
         addChild(this.spriteContainer_);
         this.textFormat = new Dictionary();
         this.scrollV = 1;
         this.spriteHspace = this.spriteVspace = 1;
         this.type = param3;
         this.spriteMask = this.createSpritesMask(this.textField_.x,this.textField_.y,this.textField_.width,this.textField_.height);
         addChild(this.spriteMask);
         this.spriteContainer_.mask = this.spriteMask;
      }
      
      public function appendText(param1:String, param2:Array = null, param3:TextFormat = null, param4:Boolean = true) : void
      {
         var i:int = 0;
         var len:int = 0;
         var index:int = 0;
         var container:Sprite = null;
         var faceSvc:IFaceService = null;
         var face:DisplayObject = null;
         var text:String = param1;
         var resource:Array = param2;
         var format:TextFormat = param3;
         var autoWordWrap:Boolean = param4;
         text = Translator.translate(text);
         this._appendPureText(text,format,autoWordWrap);
         if(resource != null)
         {
            i = 0;
            len = int(resource.length);
            while(i < len)
            {
               index = int(resource[i].index);
               if(index < 0)
               {
                  index = text.length;
               }
               else if(autoWordWrap)
               {
                  index -= 1;
               }
               index += this.textField_.length - text.length;
               if(index >= this.textField_.length)
               {
                  index = this.textField_.length;
                  if(autoWordWrap)
                  {
                     index -= 1;
                  }
               }
               container = new Sprite();
               faceSvc = IFaceService(ServiceContainer.getService(IFaceService));
               face = faceSvc.getFace(resource[i].src,function(param1:int, param2:MovieClip):*
               {
                  param2.play();
               });
               face.scaleX = 1.5;
               face.scaleY = 1.5;
               container.addChild(face);
               this.scrollText();
               this.addSprite(container,index,face.width,face.height);
               i++;
            }
         }
         this.scrollText();
      }
      
      public function appendHtmlText(param1:String, param2:TextFormat = null, param3:Boolean = true) : void
      {
         if(!param1)
         {
            return;
         }
         this.recoverDefaultTextFormat();
         param1 = Translator.translate(param1);
         var _loc4_:String = param1;
         if(param3)
         {
            _loc4_ += "\n";
         }
         _loc4_ = _loc4_.split("\r").join("\n");
         var _loc5_:int = this.textField_.length - 1;
         var _loc6_:String = this.textField_.htmlText;
         _loc6_ += _loc4_;
         this.textField_.htmlText = _loc6_;
         if(Boolean(param2))
         {
            try
            {
               this.textField_.setTextFormat(param2,_loc5_,this.textField_.length - 1);
            }
            catch(e:*)
            {
            }
         }
         this.scrollText();
      }
      
      public function _appendPureText(param1:String, param2:TextFormat = null, param3:Boolean = true) : void
      {
         this.recoverDefaultTextFormat();
         param1 = Translator.translate(param1);
         var _loc4_:String = param1;
         if(param3)
         {
            _loc4_ += "\n";
         }
         _loc4_ = _loc4_.split("\r").join("\n");
         var _loc5_:int = this.textField_.length - 1;
         this.textField_.appendText(_loc4_);
         if(Boolean(param2) && this.textField_.length > 0)
         {
            this.textField_.setTextFormat(param2,_loc5_,this.textField_.length);
         }
      }
      
      public function appendSerializedText(param1:String, param2:Boolean = true, param3:TextFormat = null) : void
      {
         var _loc7_:Array = null;
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         var _loc10_:Array = null;
         param1 = Translator.translate(param1);
         var _loc4_:String = param1.substring(0,param1.lastIndexOf("||"));
         var _loc5_:String = param1.substr(param1.lastIndexOf("||") + 2);
         var _loc6_:Array = _loc5_.split("$");
         if(_loc6_ == null)
         {
            return;
         }
         if(_loc6_[0].length > 0)
         {
            _loc7_ = _loc6_[0].split(";");
            if(_loc7_ == null)
            {
               return;
            }
            _loc8_ = [];
            _loc9_ = 0;
            while(_loc9_ < _loc7_.length)
            {
               if(_loc7_[_loc9_].length != 0)
               {
                  _loc10_ = _loc7_[_loc9_].split(",");
                  if(_loc10_ == null || _loc10_.length != 2)
                  {
                     return;
                  }
                  _loc8_.push({
                     "index":int(_loc10_[1]),
                     "src":_loc10_[0]
                  });
               }
               _loc9_++;
            }
         }
         this.appendText(_loc4_,_loc8_,param3,param2);
      }
      
      public function addSprite(param1:*, param2:int = -1, param3:Number = -1, param4:Number = -1) : void
      {
         var _loc5_:Class = null;
         var _loc6_:DisplayObject = null;
         if(param1 is String)
         {
            _loc5_ = Class(ApplicationDomain.currentDomain.getDefinition(param1));
            _loc6_ = DisplayObject(new _loc5_());
         }
         else if(param1 is Class)
         {
            _loc5_ = param1;
            _loc6_ = DisplayObject(new _loc5_());
         }
         else
         {
            _loc6_ = param1;
         }
         if(param3 > 0)
         {
            _loc6_.width = param3;
         }
         if(param4 > 0)
         {
            _loc6_.height = param4;
         }
         if(param2 == -1)
         {
            param2 = this.textField_.caretIndex;
         }
         if(param2 > this.textField_.length)
         {
            param2 = this.textField_.length;
         }
         var _loc7_:TextFormat = this.getPlaceholderFormat(_loc6_.width + 10,_loc6_.height);
         this.replacing = true;
         var _loc8_:int = this.textField_.scrollV;
         this.textField_.replaceText(param2,param2,this.PLACEHOLDER);
         this.textField_.setTextFormat(_loc7_,param2,param2 + 1);
         this.textField_.scrollV = _loc8_;
         this.replacing = false;
         this.spriteContainer_.addChild(_loc6_);
         _loc6_.name = String(param2);
         ++this.length_;
         this.adjustSprites(param2,1,ADJUST_TYPE_INSERT);
         this.recoverDefaultTextFormat();
         this.setCaretIndex(param2 + 1);
      }
      
      public function setTextFormat(param1:TextFormat, param2:int = -1, param3:int = -1) : void
      {
         if(param3 < 0)
         {
            param3 = param2 < 0 ? this.textField_.text.length : int(param2 + 1);
         }
         if(param2 < 0)
         {
            param2 = 0;
         }
         if(param3 <= param2)
         {
            return;
         }
         this.textField_.setTextFormat(param1,param2,param3);
         this.recoverPlaceholderFormat(param2,param3);
         this.textFormat[{
            "begin":param2,
            "end":param3
         }] = param1;
         this.adjustCoordinate(param2,this.textField_.text.length - 1);
      }
      
      public function clear() : void
      {
         this.textField_.text = "";
         this.length_ = 0;
         this.scrollV = 1;
         this.recoverDefaultTextFormat();
         this.textFormat = new Dictionary();
         this.spriteContainer_.y = 0;
         while(this.spriteContainer_.numChildren > 0)
         {
            this.spriteContainer_.removeChildAt(0);
         }
      }
      
      public function dispose() : void
      {
         while(this.numChildren > 0)
         {
            this.removeChildAt(0);
         }
         this.defaultTextFormat_ = null;
         this.spriteContainer_ = null;
         this.spriteMask = null;
         this.textFormat = null;
         if(this.textField_ != null)
         {
            this.textField_.removeEventListener(Event.SCROLL,this.onScroll);
            this.textField_.removeEventListener(Event.CHANGE,this.onChange);
            this.textField_.removeEventListener(TextEvent.TEXT_INPUT,this.onTextInput);
            this.textField_.removeEventListener(MouseEvent.MOUSE_UP,this.onSelection);
            this.textField_.removeEventListener(MouseEvent.MOUSE_OUT,this.onSelection);
            this.textField_ = null;
         }
      }
      
      public function scrollText() : void
      {
         if(this.autoScroll)
         {
            this.textField_.scrollV = this.textField_.maxScrollV;
         }
         else
         {
            this.textField_.scrollV = this.autoScrollV;
         }
      }
      
      private function onScroll(param1:Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Number = NaN;
         var _loc6_:int = 0;
         if(!this.replacing)
         {
            _loc2_ = this.textField_.scrollV > this.scrollV ? 1 : -1;
            _loc3_ = _loc2_ > 0 ? int(this.textField_.scrollV - 2) : int(this.scrollV - 2);
            _loc4_ = _loc2_ > 0 ? int(this.scrollV - 2) : int(this.textField_.scrollV - 2);
            _loc5_ = 0;
            _loc6_ = _loc3_;
            while(_loc6_ > _loc4_ && _loc6_ < this.textField_.numLines)
            {
               _loc5_ += this.textField_.getLineMetrics(_loc6_).height;
               _loc6_--;
            }
            this.spriteContainer_.y -= _loc2_ * _loc5_;
         }
         if(this.replacing)
         {
            return;
         }
         this.scrollV = this.textField_.scrollV;
      }
      
      private function onSelection(param1:MouseEvent) : void
      {
         this.selectBegin = this.textField_.selectionBeginIndex;
         this.selectEnd = this.textField_.selectionEndIndex;
      }
      
      private function onTextInput(param1:Event) : void
      {
         this.recoverDefaultTextFormat();
      }
      
      private function onChange(param1:Event) : void
      {
         var _loc2_:int = this.textField_.length - this.length_;
         this.length_ = this.textField_.length;
         if(_loc2_ < 0)
         {
            this.checkSpriteExist(this.textField_.caretIndex,_loc2_);
            this.adjustSprites(this.textField_.caretIndex,_loc2_,ADJUST_TYPE_CHANGE);
         }
         else
         {
            this.adjustSprites(this.textField_.caretIndex - _loc2_ + 1,_loc2_,ADJUST_TYPE_CHANGE);
         }
      }
      
      private function checkSpriteExist(param1:int, param2:int) : void
      {
         var _loc6_:DisplayObject = null;
         var _loc7_:int = 0;
         var _loc3_:int = param1 + param2 + 1;
         var _loc4_:int = param1 + 1;
         if(param2 < -1 && this.selectBegin != this.selectEnd)
         {
            _loc3_ = this.selectBegin;
            _loc4_ = this.selectEnd;
         }
         var _loc5_:int = _loc3_;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = this.spriteContainer_.getChildByName(String(_loc5_)) as DisplayObject;
            if(Boolean(_loc6_))
            {
               _loc7_ = this.spriteContainer_.getChildIndex(_loc6_);
               this.spriteContainer_.removeChild(_loc6_);
            }
            _loc5_++;
         }
      }
      
      private function adjustSprites(param1:int, param2:int = 0, param3:String = "adjust_type_change") : void
      {
         var _loc7_:int = 0;
         var _loc8_:DisplayObject = null;
         var _loc9_:Rectangle = null;
         var _loc4_:Boolean = true;
         var _loc5_:int = 0;
         var _loc6_:int = this.numSprite;
         while(_loc5_ < _loc6_)
         {
            _loc7_ = this.getSpriteIndexAt(_loc5_);
            if(_loc7_ >= param1 - 1)
            {
               if(_loc7_ == param1 && param3 == ADJUST_TYPE_CHANGE)
               {
                  _loc7_ += param2;
               }
               else if(!(_loc7_ == param1 - 1 && param3 == ADJUST_TYPE_CHANGE && param2 < 0))
               {
                  if(_loc7_ == param1 - 1 && param3 == ADJUST_TYPE_CHANGE && param2 > 0)
                  {
                     _loc7_ += param2;
                  }
                  else if(_loc7_ == param1 - 1 && param3 == ADJUST_TYPE_INSERT)
                  {
                     _loc7_ = _loc7_;
                  }
                  else if(_loc7_ == param1 && param3 == ADJUST_TYPE_INSERT)
                  {
                     if(_loc4_ && this.textField_.text.charAt(param1 + 1) == this.PLACEHOLDER)
                     {
                        _loc7_ += param2;
                        _loc4_ = false;
                     }
                     else
                     {
                        _loc4_ = true;
                     }
                  }
                  else if(_loc7_ != param1)
                  {
                     _loc7_ += param2;
                  }
               }
            }
            _loc8_ = DisplayObject(this.spriteContainer_.getChildAt(_loc5_));
            _loc9_ = this.getCharBoundaries(_loc7_);
            if(Boolean(_loc8_) && Boolean(_loc9_))
            {
               _loc8_.name = String(_loc7_);
               this.setSpriteCoordinate(_loc8_,_loc9_);
            }
            _loc5_++;
         }
      }
      
      private function recoverPlaceholderFormat(param1:int, param2:int) : void
      {
         var _loc4_:DisplayObject = null;
         var _loc5_:TextFormat = null;
         var _loc3_:int = param1;
         while(_loc3_ < param2)
         {
            if(this.textField_.text.charAt(_loc3_) == this.PLACEHOLDER)
            {
               _loc4_ = this.spriteContainer_.getChildByName(String(_loc3_)) as DisplayObject;
               if(_loc4_)
               {
                  _loc5_ = this.getPlaceholderFormat(_loc4_.width,_loc4_.height);
                  this.textField_.setTextFormat(_loc5_,_loc3_);
               }
            }
            _loc3_++;
         }
      }
      
      private function getPlaceholderFormat(param1:Number, param2:Number) : TextFormat
      {
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.size = param2 + 2 * this.spriteVspace;
         _loc3_.letterSpacing = param1 - param2 - 2 * this.spriteVspace + 2 * this.spriteHspace;
         return _loc3_;
      }
      
      private function recoverDefaultTextFormat() : void
      {
         if(Boolean(this.defaultTextFormat_))
         {
            this.defaultTextFormat = this.defaultTextFormat_;
         }
      }
      
      private function adjustCoordinate(param1:int = -1, param2:int = -1) : void
      {
         var _loc5_:DisplayObject = null;
         var _loc6_:int = 0;
         var _loc7_:Rectangle = null;
         var _loc3_:int = 0;
         var _loc4_:int = this.spriteContainer_.numChildren;
         while(_loc3_ < _loc4_)
         {
            _loc5_ = this.spriteContainer_.getChildAt(_loc3_) as DisplayObject;
            _loc6_ = int(_loc5_.name);
            if(param1 <= _loc6_ && param2 >= _loc6_)
            {
               _loc7_ = this.getCharBoundaries(_loc6_);
               if(Boolean(_loc7_))
               {
                  this.setSpriteCoordinate(_loc5_,_loc7_);
               }
            }
            _loc3_++;
         }
      }
      
      private function setSpriteCoordinate(param1:DisplayObject, param2:Rectangle) : void
      {
         var _loc3_:Point = DisplayUtil.localToLocal(this.textField_,this.spriteContainer_,new Point(param2.left,param2.top));
         param1.x = this.spriteContainer_.x + _loc3_.x + this.spriteHspace;
         param1.y = _loc3_.y + param2.height - param1.height - this.spriteVspace;
      }
      
      public function getCharBoundaries(param1:int) : Rectangle
      {
         return this.textField_.getCharBoundaries(param1);
      }
      
      public function applyTextFormat(param1:Dictionary, param2:int = 0) : void
      {
         var _loc3_:Object = null;
         for(_loc3_ in param1)
         {
            this.setTextFormat(param1[_loc3_],_loc3_.begin + param2,_loc3_.end + param2);
         }
      }
      
      public function setCaretIndex(param1:int) : void
      {
         this.textField_.setSelection(param1,param1);
      }
      
      private function initTextField(param1:Number, param2:Number) : void
      {
         this.textField_ = new TextField();
         this.textField_.width = param1;
         this.textField_.height = param2;
         this.textField_.multiline = true;
         this.textField_.wordWrap = true;
         this.textField_.restrict = "^" + this.PLACEHOLDER;
      }
      
      private function createSpritesMask(param1:Number, param2:Number, param3:Number, param4:Number) : Shape
      {
         var _loc5_:Shape = new Shape();
         _loc5_.graphics.beginFill(16711680);
         _loc5_.graphics.drawRect(param1,param2,param3,param4);
         _loc5_.graphics.endFill();
         return _loc5_;
      }
      
      public function resize(param1:Number, param2:Number) : void
      {
         this.textField_.width = this.spriteMask.width = param1;
         this.textField_.height = this.spriteMask.height = param2;
         this.adjustCoordinate(0,this.textField_.length);
      }
      
      public function replace(param1:String, param2:String, param3:int, param4:int) : void
      {
         param1 = param1.split(this.PLACEHOLDER).join("");
         param2 = param2.split(this.PLACEHOLDER).join("");
         this.textField_.text = this.textField_.text.substring(0,param3) + this.textField_.text.substring(param3,param4).split(param1).join(param2) + this.textField_.text.substring(param4);
         this.length_ += param2.length - param1.length;
         this.recoverPlaceholderFormat(0,this.length);
      }
      
      public function get textfield() : TextField
      {
         return this.textField_;
      }
      
      public function get length() : int
      {
         return this.textField_.text.length;
      }
      
      public function get textLength() : int
      {
         return this.text.length;
      }
      
      public function get text() : String
      {
         return this.textField_.text.split(this.PLACEHOLDER).join("");
      }
      
      public function set text(param1:String) : void
      {
         param1 = param1.split(this.PLACEHOLDER).join("");
         param1 = Translator.translate(param1);
         this.textField_.text = param1;
      }
      
      public function get serializedText() : String
      {
         var _loc5_:DisplayObjectContainer = null;
         var _loc6_:DisplayObject = null;
         var _loc7_:String = null;
         var _loc1_:String = this.text + "||";
         var _loc2_:int = this.numSprite;
         var _loc3_:Array = new Array();
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = this.getSpriteAt(_loc4_) as DisplayObjectContainer;
            _loc6_ = _loc5_.getChildAt(0);
            _loc3_.push({
               "index":int(_loc5_.name),
               "src":_loc6_
            });
            _loc4_++;
         }
         _loc3_.sortOn("index",[Array.NUMERIC]);
         _loc4_ = 0;
         while(_loc4_ < _loc2_)
         {
            _loc6_ = DisplayObject(_loc3_[_loc4_].src);
            _loc7_ = getQualifiedClassName(_loc6_).split("mmo.faceservice::face")[1];
            _loc1_ += _loc7_ + "," + String(_loc3_[_loc4_].index - _loc4_) + ";";
            _loc4_++;
         }
         return _loc1_ + "$";
      }
      
      public function isSprite(param1:int) : Boolean
      {
         if(param1 < 0 || param1 >= this.length)
         {
            return false;
         }
         return this.textField_.text.charAt(param1) == this.PLACEHOLDER;
      }
      
      public function get numSprite() : int
      {
         return this.spriteContainer_.numChildren;
      }
      
      public function getSpriteIndexAt(param1:int) : int
      {
         var _loc2_:DisplayObject = this.getSpriteAt(param1);
         if(Boolean(_loc2_))
         {
            return int(_loc2_.name);
         }
         return -1;
      }
      
      public function getSpriteAt(param1:int) : DisplayObject
      {
         if(param1 >= this.numSprite)
         {
            return null;
         }
         return this.spriteContainer_.getChildAt(param1) as DisplayObject;
      }
      
      public function getSpriteByName(param1:String) : DisplayObject
      {
         return this.spriteContainer_.getChildByName(param1) as DisplayObject;
      }
      
      public function removeSpriteByName(param1:String) : void
      {
         var _loc2_:DisplayObject = this.getSpriteByName(param1);
         if(Boolean(_loc2_))
         {
            this.spriteContainer_.removeChild(_loc2_);
         }
      }
      
      public function get defaultTextFormat() : TextFormat
      {
         return this.defaultTextFormat_;
      }
      
      public function set defaultTextFormat(param1:TextFormat) : void
      {
         if(param1.letterSpacing == null)
         {
            param1.letterSpacing = 0;
         }
         this.defaultTextFormat_ = param1;
         this.textField_.defaultTextFormat = param1;
      }
      
      public function get type() : String
      {
         return this.textField_.type;
      }
      
      public function set type(param1:String) : void
      {
         this.textField_.type = param1;
         this.textField_.addEventListener(Event.SCROLL,this.onScroll);
         if(param1 == INPUT)
         {
            this.textField_.addEventListener(Event.CHANGE,this.onChange);
            this.textField_.addEventListener(TextEvent.TEXT_INPUT,this.onTextInput);
            this.textField_.addEventListener(MouseEvent.MOUSE_UP,this.onSelection);
            this.textField_.addEventListener(MouseEvent.MOUSE_OUT,this.onSelection);
         }
      }
      
      public function set selectable(param1:Boolean) : void
      {
         this.textField_.selectable = param1;
      }
      
      public function get selectable() : Boolean
      {
         return this.textField_.selectable;
      }
      
      public function getTextField() : TextField
      {
         return this.textField_;
      }
      
      public function get spriteContainer() : Sprite
      {
         return this.spriteContainer_;
      }
   }
}

