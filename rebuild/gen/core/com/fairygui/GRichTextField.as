// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.text.HtmlElement;
   import com.fairygui.text.HtmlNode;
   import com.fairygui.text.IRichTextObjectFactory;
   import com.fairygui.text.LinkButton;
   import com.fairygui.text.RichTextObjectFactory;
   import com.fairygui.text.XMLIterator;
   import com.fairygui.utils.CharSize;
   import com.fairygui.utils.ToolSet;
   import com.fairygui.utils.UBBParser;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextLineMetrics;
   
   public class GRichTextField extends GTextField
   {
      
      public static var objectFactory:IRichTextObjectFactory = new RichTextObjectFactory();
      
      private static var _nodeCache:Vector.<HtmlNode> = new Vector.<HtmlNode>();
      
      private static var _elementCache:Vector.<HtmlElement> = new Vector.<HtmlElement>();
      
      private var _ALinkFormat:TextFormat;
      
      private var _AHoverFormat:TextFormat;
      
      private var _elements:Vector.<HtmlElement>;
      
      private var _nodes:Vector.<HtmlNode>;
      
      private var _objectsContainer:Sprite;
      
      private var _linkButtonCache:Vector.<LinkButton>;
      
      public function GRichTextField()
      {
         super();
         this._ALinkFormat = new TextFormat();
         this._ALinkFormat.underline = true;
         this._AHoverFormat = new TextFormat();
         this._AHoverFormat.underline = true;
         this._elements = new Vector.<HtmlElement>();
         this._nodes = new Vector.<HtmlNode>();
         this._linkButtonCache = new Vector.<LinkButton>();
      }
      
      public function get ALinkFormat() : TextFormat
      {
         return this._ALinkFormat;
      }
      
      public function set ALinkFormat(param1:TextFormat) : void
      {
         this._ALinkFormat = param1;
         render();
      }
      
      public function get AHoverFormat() : TextFormat
      {
         return this._AHoverFormat;
      }
      
      public function set AHoverFormat(param1:TextFormat) : void
      {
         this._AHoverFormat = param1;
      }
      
      override protected function createDisplayObject(param1:DisplayObject = null) : void
      {
         super.createDisplayObject(param1 || new TextField());
         _textField.mouseEnabled = true;
         _displayObject = new Sprite();
         this._objectsContainer = new Sprite();
         this._objectsContainer.mouseEnabled = false;
         var _loc2_:Sprite = _displayObject as Sprite;
         _loc2_.mouseEnabled = false;
         _loc2_.addChild(_textField);
         _loc2_.addChild(this._objectsContainer);
      }
      
      override protected function updateTextFieldText(param1:String) : void
      {
         var _loc2_:int = 0;
         var _loc4_:HtmlElement = null;
         this.destroyNodes();
         this.clearElements();
         _textField.htmlText = "";
         _textField.defaultTextFormat = _textFormat;
         if(!_text.length)
         {
            return;
         }
         if(_ubbEnabled)
         {
            param1 = UBBParser.inst.parse(param1);
         }
         _textField.text = this.parseHtml(param1);
         var _loc3_:int = int(this._elements.length);
         _loc2_ = 0;
         while(_loc2_ < _loc3_)
         {
            _loc4_ = this._elements[_loc2_];
            if(Boolean(_loc4_.textFormat) && _loc4_.end > _loc4_.start)
            {
               _textField.setTextFormat(_loc4_.textFormat,_loc4_.start,_loc4_.end);
            }
            _loc2_++;
         }
         this.createNodes();
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.adjustNodes();
      }
      
      override protected function doAlign() : void
      {
         super.doAlign();
         this._objectsContainer.y = _yOffset;
         if(this._objectsContainer.stage == null)
         {
            this._objectsContainer.addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage,false,0,true);
         }
         else
         {
            this.adjustNodes();
         }
      }
      
      override public function dispose() : void
      {
         this.destroyNodes();
         super.dispose();
      }
      
      private function parseHtml(param1:String) : String
      {
         var _loc4_:String = null;
         var _loc6_:TextFormat = null;
         var _loc7_:int = 0;
         var _loc8_:HtmlElement = null;
         var _loc10_:int = 0;
         var _loc11_:PackageItem = null;
         var _loc2_:int = 0;
         var _loc3_:Boolean = false;
         var _loc5_:String = "";
         var _loc9_:Boolean = false;
         XMLIterator.begin(param1,true);
         while(XMLIterator.nextTag())
         {
            if(_loc2_ == 0)
            {
               _loc4_ = XMLIterator.getText(_loc3_);
               if(_loc4_.length > 0)
               {
                  if(_loc9_ && _loc4_.charCodeAt(0) == 10)
                  {
                     _loc5_ += _loc4_.substr(1);
                  }
                  else
                  {
                     _loc5_ += _loc4_;
                  }
               }
            }
            _loc9_ = false;
            switch(XMLIterator.tagName)
            {
               case "b":
                  if(XMLIterator.tagType == XMLIterator.TAG_START)
                  {
                     _loc6_ = new TextFormat();
                     _loc6_.bold = true;
                     _loc8_ = this.createElement();
                     _loc8_.tag = XMLIterator.tagName;
                     _loc8_.start = _loc5_.length;
                     _loc8_.end = -1;
                     _loc8_.textFormat = _loc6_;
                  }
                  else if(XMLIterator.tagType == XMLIterator.TAG_END)
                  {
                     _loc8_ = this.findStartTag(XMLIterator.tagName);
                     if(Boolean(_loc8_))
                     {
                        _loc8_.end = _loc5_.length;
                     }
                  }
                  break;
               case "i":
                  if(XMLIterator.tagType == XMLIterator.TAG_START)
                  {
                     _loc8_ = this.createElement();
                     _loc8_.tag = XMLIterator.tagName;
                     _loc8_.start = _loc5_.length;
                     _loc8_.end = -1;
                     _loc6_ = new TextFormat();
                     _loc6_.italic = true;
                     _loc8_.textFormat = _loc6_;
                  }
                  else if(XMLIterator.tagType == XMLIterator.TAG_END)
                  {
                     _loc8_ = this.findStartTag(XMLIterator.tagName);
                     if(Boolean(_loc8_))
                     {
                        _loc8_.end = _loc5_.length;
                     }
                  }
                  break;
               case "u":
                  if(XMLIterator.tagType == XMLIterator.TAG_START)
                  {
                     _loc8_ = this.createElement();
                     _loc8_.tag = XMLIterator.tagName;
                     _loc8_.start = _loc5_.length;
                     _loc8_.end = -1;
                     _loc6_ = new TextFormat();
                     _loc6_.underline = true;
                     _loc8_.textFormat = _loc6_;
                  }
                  else if(XMLIterator.tagType == XMLIterator.TAG_END)
                  {
                     _loc8_ = this.findStartTag(XMLIterator.tagName);
                     if(Boolean(_loc8_))
                     {
                        _loc8_.end = _loc5_.length;
                     }
                  }
                  break;
               case "font":
                  if(XMLIterator.tagType == XMLIterator.TAG_START)
                  {
                     _loc8_ = this.createElement();
                     _loc8_.tag = XMLIterator.tagName;
                     _loc8_.start = _loc5_.length;
                     _loc8_.end = -1;
                     _loc6_ = new TextFormat();
                     _loc10_ = XMLIterator.getAttributeInt("size",-1);
                     if(_loc10_ > 0)
                     {
                        _loc6_.size = _loc10_;
                        if(_loc10_ > _maxFontSize)
                        {
                           _maxFontSize = _loc10_;
                        }
                     }
                     _loc4_ = XMLIterator.getAttribute("color");
                     if(Boolean(_loc4_))
                     {
                        _loc6_.color = ToolSet.convertFromHtmlColor(_loc4_);
                     }
                     _loc4_ = XMLIterator.getAttribute("align");
                     if(Boolean(_loc4_))
                     {
                        _loc6_.align = _loc4_;
                     }
                     _loc8_.textFormat = _loc6_;
                  }
                  else if(XMLIterator.tagType == XMLIterator.TAG_END)
                  {
                     _loc8_ = this.findStartTag(XMLIterator.tagName);
                     if(Boolean(_loc8_))
                     {
                        _loc8_.end = _loc5_.length;
                     }
                  }
                  break;
               case "br":
                  _loc5_ += "\n";
                  break;
               case "img":
                  if(XMLIterator.tagType == XMLIterator.TAG_START || XMLIterator.tagType == XMLIterator.TAG_VOID)
                  {
                     _loc4_ = XMLIterator.getAttribute("src");
                     if(Boolean(_loc4_))
                     {
                        _loc8_ = this.createElement();
                        _loc8_.tag = XMLIterator.tagName;
                        _loc8_.start = _loc5_.length;
                        _loc8_.end = _loc8_.start + 1;
                        _loc8_.text = _loc4_;
                        _loc11_ = UIPackage.getItemByURL(_loc4_);
                        if(Boolean(_loc11_))
                        {
                           _loc8_.width = _loc11_.width;
                           _loc8_.height = _loc11_.height;
                        }
                        _loc8_.width = XMLIterator.getAttributeInt("width",_loc8_.width);
                        _loc8_.height = XMLIterator.getAttributeInt("height",_loc8_.height);
                        _loc6_ = new TextFormat();
                        _loc6_.font = _textFormat.font;
                        _loc10_ = CharSize.getFontSizeByHeight(_loc8_.height,_loc6_.font);
                        _loc6_.size = _loc10_;
                        if(_loc10_ > _maxFontSize)
                        {
                           _maxFontSize = _loc10_;
                        }
                        _loc6_.bold = false;
                        _loc6_.italic = false;
                        _loc6_.letterSpacing = _loc8_.width + 4 - CharSize.getHolderWidth(_loc6_.font,int(_loc6_.size));
                        _loc8_.textFormat = _loc6_;
                        _loc5_ += "　";
                     }
                  }
                  break;
               case "a":
                  if(XMLIterator.tagType == XMLIterator.TAG_START)
                  {
                     _loc8_ = this.createElement();
                     _loc8_.tag = XMLIterator.tagName;
                     _loc8_.start = _loc5_.length;
                     _loc8_.end = -1;
                     _loc8_.text = XMLIterator.getAttribute("href");
                     _loc8_.textFormat = this._ALinkFormat;
                  }
                  else if(XMLIterator.tagType == XMLIterator.TAG_END)
                  {
                     _loc8_ = this.findStartTag(XMLIterator.tagName);
                     if(Boolean(_loc8_))
                     {
                        _loc8_.end = _loc5_.length;
                     }
                  }
                  break;
               case "p":
                  if(XMLIterator.tagType == XMLIterator.TAG_START)
                  {
                     if(Boolean(_loc5_.length) && _loc5_.charCodeAt(_loc5_.length - 1) != 10)
                     {
                        _loc5_ += "\n";
                     }
                     _loc4_ = XMLIterator.getAttribute("align");
                     if(_loc4_ == "center" || _loc4_ == "right")
                     {
                        _loc8_ = this.createElement();
                        _loc8_.tag = XMLIterator.tagName;
                        _loc8_.start = _loc5_.length;
                        _loc8_.end = -1;
                        _loc6_ = new TextFormat();
                        _loc6_.align = _loc4_;
                        _loc8_.textFormat = _loc6_;
                     }
                  }
                  else if(XMLIterator.tagType == XMLIterator.TAG_END)
                  {
                     _loc5_ += "\n";
                     _loc9_ = true;
                     _loc8_ = this.findStartTag(XMLIterator.tagName);
                     if(Boolean(_loc8_))
                     {
                        _loc8_.end = _loc5_.length;
                     }
                  }
                  break;
               case "ui":
               case "div":
               case "li":
                  if(XMLIterator.tagType == XMLIterator.TAG_START)
                  {
                     if(Boolean(_loc5_.length) && _loc5_.charCodeAt(_loc5_.length - 1) != 10)
                     {
                        _loc5_ += "\n";
                     }
                  }
                  else if(XMLIterator.tagType == XMLIterator.TAG_END)
                  {
                     _loc5_ += "\n";
                     _loc9_ = true;
                  }
                  break;
               case "html":
               case "body":
                  _loc3_ = true;
                  break;
               case "input":
               case "select":
               case "head":
               case "style":
               case "script":
               case "form":
                  if(XMLIterator.tagType == XMLIterator.TAG_START)
                  {
                     _loc2_++;
                  }
                  else if(XMLIterator.tagType == XMLIterator.TAG_END)
                  {
                     _loc2_--;
                  }
            }
         }
         if(_loc2_ == 0)
         {
            _loc4_ = XMLIterator.getText(_loc3_);
            if(_loc4_.length > 0)
            {
               if(_loc9_ && _loc4_.charCodeAt(0) == 10)
               {
                  _loc5_ += _loc4_.substr(1);
               }
               else
               {
                  _loc5_ += _loc4_;
               }
            }
         }
         return _loc5_;
      }
      
      private function createElement() : HtmlElement
      {
         var _loc1_:HtmlElement = null;
         if(Boolean(_elementCache.length))
         {
            _loc1_ = _elementCache.pop();
         }
         else
         {
            _loc1_ = new HtmlElement();
         }
         this._elements.push(_loc1_);
         return _loc1_;
      }
      
      private function createNodes() : void
      {
         var _loc3_:HtmlElement = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:HtmlNode = null;
         var _loc1_:int = int(this._elements.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._elements[_loc2_];
            if(_loc3_.tag == "a")
            {
               _loc4_ = _loc3_.start;
               _loc5_ = _loc3_.end - 1;
               if(_loc5_ < 0)
               {
                  return;
               }
               _loc6_ = _textField.getLineIndexOfChar(_loc4_);
               _loc7_ = _textField.getLineIndexOfChar(_loc5_);
               if(_loc6_ == _loc7_)
               {
                  this.createLinkButton(_loc4_,_loc5_,_loc3_);
               }
               else
               {
                  _loc8_ = _textField.getLineOffset(_loc6_);
                  this.createLinkButton(_loc4_,_loc8_ + _textField.getLineLength(_loc6_) - 1,_loc3_);
                  _loc9_ = _loc6_ + 1;
                  while(_loc9_ < _loc7_)
                  {
                     _loc8_ = _textField.getLineOffset(_loc9_);
                     this.createLinkButton(_loc8_,_loc8_ + _textField.getLineLength(_loc9_) - 1,_loc3_);
                     _loc9_++;
                  }
                  this.createLinkButton(_textField.getLineOffset(_loc7_),_loc5_,_loc3_);
               }
            }
            else if(_loc3_.tag == "img")
            {
               _loc10_ = this.createNode();
               _loc10_.charStart = _loc3_.start;
               _loc10_.charEnd = _loc3_.start;
               _loc10_.element = _loc3_;
            }
            _loc2_++;
         }
      }
      
      private function createNode() : HtmlNode
      {
         var _loc1_:HtmlNode = null;
         if(Boolean(_nodeCache.length))
         {
            _loc1_ = _nodeCache.pop();
         }
         else
         {
            _loc1_ = new HtmlNode();
         }
         this._nodes.push(_loc1_);
         return _loc1_;
      }
      
      private function createLinkButton(param1:int, param2:int, param3:HtmlElement) : void
      {
         param1 = this.skipLeftCR(param1,param2);
         param2 = this.skipRightCR(param1,param2);
         var _loc4_:HtmlNode = this.createNode();
         _loc4_.charStart = param1;
         _loc4_.charEnd = param2;
         _loc4_.element = param3;
      }
      
      private function clearElements() : void
      {
         var _loc3_:HtmlElement = null;
         var _loc1_:int = int(this._elements.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._elements[_loc2_];
            _loc3_.textFormat = null;
            _loc3_.text = null;
            _loc3_.tag = null;
            _elementCache.push(_loc3_);
            _loc2_++;
         }
         this._elements.length = 0;
      }
      
      private function destroyNodes() : void
      {
         var _loc3_:HtmlNode = null;
         var _loc1_:int = int(this._nodes.length);
         var _loc2_:int = 0;
         while(_loc2_ < _loc1_)
         {
            _loc3_ = this._nodes[_loc2_];
            if(_loc3_.displayObject != null)
            {
               if(_loc3_.displayObject.parent != null)
               {
                  this._objectsContainer.removeChild(_loc3_.displayObject);
               }
               if(_loc3_.element.tag == "a")
               {
                  this._linkButtonCache.push(_loc3_.displayObject);
               }
               else if(_loc3_.element.tag == "img")
               {
                  objectFactory.freeObject(_loc3_.displayObject);
               }
            }
            _loc3_.reset();
            _nodeCache.push(_loc3_);
            _loc2_++;
         }
         this._nodes.length = 0;
         this._objectsContainer.removeChildren();
      }
      
      private function adjustNodes() : void
      {
         var _loc2_:Rectangle = null;
         var _loc3_:Rectangle = null;
         var _loc4_:int = 0;
         var _loc6_:HtmlNode = null;
         var _loc7_:HtmlElement = null;
         var _loc8_:TextLineMetrics = null;
         var _loc9_:int = 0;
         var _loc10_:LinkButton = null;
         var _loc11_:TextLineMetrics = null;
         var _loc12_:DisplayObject = null;
         var _loc1_:int = int(this._nodes.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc1_)
         {
            _loc6_ = this._nodes[_loc5_];
            _loc7_ = _loc6_.element;
            if(_loc7_.tag == "a")
            {
               if(_loc6_.displayObject == null)
               {
                  if(Boolean(this._linkButtonCache.length))
                  {
                     _loc10_ = this._linkButtonCache.pop();
                  }
                  else
                  {
                     _loc10_ = new LinkButton();
                     _loc10_.addEventListener(MouseEvent.ROLL_OVER,this.onLinkRollOver);
                     _loc10_.addEventListener(MouseEvent.ROLL_OUT,this.onLinkRollOut);
                     _loc10_.addEventListener(MouseEvent.CLICK,this.onLinkClick);
                  }
                  _loc10_.owner = _loc6_;
                  _loc6_.displayObject = _loc10_;
               }
               _loc2_ = _textField.getCharBoundaries(_loc6_.charStart);
               if(_loc2_ == null)
               {
                  return;
               }
               _loc3_ = _textField.getCharBoundaries(_loc6_.charEnd);
               if(_loc3_ == null)
               {
                  return;
               }
               _loc4_ = _textField.getLineIndexOfChar(_loc6_.charStart);
               _loc8_ = _textField.getLineMetrics(_loc4_);
               _loc9_ = _loc3_.right - _loc2_.left;
               if(_loc2_.left + _loc9_ > _textField.width - 2)
               {
                  _loc9_ = _textField.width - _loc2_.left - 2;
               }
               _loc6_.displayObject.x = _loc2_.left;
               LinkButton(_loc6_.displayObject).setSize(_loc9_,_loc8_.height);
               if(_loc2_.top < _loc3_.top)
               {
                  _loc6_.topY = 0;
               }
               else
               {
                  _loc6_.topY = _loc3_.top - _loc2_.top;
               }
               _loc6_.displayObject.y = _loc2_.top + _loc6_.topY;
               if(this.isLineVisible(_loc4_))
               {
                  if(_loc6_.displayObject.parent == null)
                  {
                     this._objectsContainer.addChild(_loc6_.displayObject);
                  }
               }
               else if(Boolean(_loc6_.displayObject.parent))
               {
                  this._objectsContainer.removeChild(_loc6_.displayObject);
               }
            }
            else if(_loc7_.tag == "img")
            {
               if(_loc6_.displayObject == null)
               {
                  _loc12_ = objectFactory.createObject(_loc7_.text,_loc7_.width,_loc7_.height);
                  _loc6_.displayObject = _loc12_;
               }
               _loc2_ = _textField.getCharBoundaries(_loc6_.charStart);
               if(_loc2_ == null)
               {
                  return;
               }
               _loc4_ = _textField.getLineIndexOfChar(_loc6_.charStart);
               _loc11_ = _textField.getLineMetrics(_loc4_);
               if(_loc11_ == null)
               {
                  return;
               }
               _loc6_.displayObject.x = _loc2_.left + 2;
               if(_loc7_.height < _loc11_.ascent)
               {
                  _loc6_.displayObject.y = _loc2_.top + _loc11_.ascent - _loc7_.height;
               }
               else
               {
                  _loc6_.displayObject.y = _loc2_.bottom - _loc7_.height;
               }
               if(this.isLineVisible(_loc4_) && _loc6_.displayObject.x + _loc7_.width < _textField.width - 2)
               {
                  if(_loc6_.displayObject.parent == null)
                  {
                     this._objectsContainer.addChildAt(_loc6_.displayObject,this._objectsContainer.numChildren);
                  }
               }
               else if(Boolean(_loc6_.displayObject.parent))
               {
                  this._objectsContainer.removeChild(_loc6_.displayObject);
               }
            }
            _loc5_++;
         }
      }
      
      private function findStartTag(param1:String) : HtmlElement
      {
         var _loc4_:HtmlElement = null;
         var _loc2_:int = int(this._elements.length);
         var _loc3_:int = _loc2_ - 1;
         while(_loc3_ >= 0)
         {
            _loc4_ = this._elements[_loc3_];
            if(_loc4_.tag == param1 && _loc4_.end == -1)
            {
               return _loc4_;
            }
            _loc3_--;
         }
         return null;
      }
      
      private function isLineVisible(param1:int) : Boolean
      {
         return param1 >= _textField.scrollV - 1 && param1 <= _textField.bottomScrollV - 1;
      }
      
      private function skipLeftCR(param1:int, param2:int) : int
      {
         var _loc5_:String = null;
         var _loc3_:String = _textField.text;
         var _loc4_:int = param1;
         while(_loc4_ < param2)
         {
            _loc5_ = _loc3_.charAt(_loc4_);
            if(_loc5_ != "\r" && _loc5_ != "\n")
            {
               break;
            }
            _loc4_++;
         }
         return _loc4_;
      }
      
      private function skipRightCR(param1:int, param2:int) : int
      {
         var _loc5_:String = null;
         var _loc3_:String = _textField.text;
         var _loc4_:int = param2;
         while(_loc4_ > param1)
         {
            _loc5_ = _loc3_.charAt(_loc4_);
            if(_loc5_ != "\r" && _loc5_ != "\n")
            {
               break;
            }
            _loc4_--;
         }
         return _loc4_;
      }
      
      private function onLinkRollOver(param1:Event) : void
      {
         var _loc2_:HtmlNode = LinkButton(param1.currentTarget).owner;
         if(Boolean(this._AHoverFormat))
         {
            _textField.setTextFormat(this._AHoverFormat,_loc2_.element.start,_loc2_.element.end);
         }
      }
      
      private function onLinkRollOut(param1:Event) : void
      {
         var _loc2_:HtmlNode = LinkButton(param1.currentTarget).owner;
         if(!_loc2_.displayObject || !_loc2_.displayObject.stage)
         {
            return;
         }
         if(Boolean(this._AHoverFormat) && Boolean(this._ALinkFormat))
         {
            _textField.setTextFormat(this._ALinkFormat,_loc2_.element.start,_loc2_.element.end);
         }
      }
      
      private function onLinkClick(param1:Event) : void
      {
         param1.stopPropagation();
         var _loc2_:HtmlNode = LinkButton(param1.currentTarget).owner;
         var _loc3_:String = _loc2_.element.text;
         var _loc4_:int = _loc3_.indexOf("event:");
         if(_loc4_ == 0)
         {
            _loc3_ = _loc3_.substring(6);
            this.displayObject.dispatchEvent(new TextEvent(TextEvent.LINK,true,false,_loc3_));
         }
         else
         {
            navigateToURL(new URLRequest(_loc3_),"_blank");
         }
      }
      
      public function getCharIndexAtGlobalPoint(param1:Number, param2:Number) : int
      {
         var _loc3_:Point = globalToLocal(param1,param2);
         return _textField.getCharIndexAtPoint(_loc3_.x,_loc3_.y);
      }
      
      public function getCharBoundaries(param1:int) : Rectangle
      {
         return _textField.getCharBoundaries(param1);
      }
   }
}

