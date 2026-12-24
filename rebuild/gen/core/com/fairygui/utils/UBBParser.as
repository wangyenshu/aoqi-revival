// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui.utils
{
   public class UBBParser
   {
      
      public static var inst:UBBParser = new UBBParser();
      
      private var _text:String;
      
      private var _readPos:int;
      
      protected var _handlers:Object;
      
      public var smallFontSize:int = 12;
      
      public var normalFontSize:int = 14;
      
      public var largeFontSize:int = 16;
      
      public var defaultImgWidth:int = 0;
      
      public var defaultImgHeight:int = 0;
      
      public var maxFontSize:int = 0;
      
      public var unrecognizedTags:Object = {};
      
      public function UBBParser()
      {
         super();
         this._handlers = {};
         this._handlers["url"] = this.onTag_URL;
         this._handlers["img"] = this.onTag_IMG;
         this._handlers["b"] = this.onTag_Simple;
         this._handlers["i"] = this.onTag_Simple;
         this._handlers["u"] = this.onTag_Simple;
         this._handlers["sup"] = this.onTag_Simple;
         this._handlers["sub"] = this.onTag_Simple;
         this._handlers["color"] = this.onTag_COLOR;
         this._handlers["font"] = this.onTag_FONT;
         this._handlers["size"] = this.onTag_SIZE;
         this._handlers["align"] = this.onTag_ALIGN;
      }
      
      protected function onTag_URL(param1:String, param2:Boolean, param3:String) : String
      {
         var _loc4_:String = null;
         if(!param2)
         {
            if(param3 != null)
            {
               return "<a href=\"" + param3 + "\" target=\"_blank\">";
            }
            _loc4_ = this.getTagText();
            return "<a href=\"" + _loc4_ + "\" target=\"_blank\">";
         }
         return "</a>";
      }
      
      protected function onTag_IMG(param1:String, param2:Boolean, param3:String) : String
      {
         var _loc4_:String = null;
         if(!param2)
         {
            _loc4_ = this.getTagText(true);
            if(!_loc4_)
            {
               return null;
            }
            if(Boolean(this.defaultImgWidth))
            {
               return "<img src=\"" + _loc4_ + "\" width=\"" + this.defaultImgWidth + "\" height=\"" + this.defaultImgHeight + "\"/>";
            }
            return "<img src=\"" + _loc4_ + "\"/>";
         }
         return null;
      }
      
      protected function onTag_Simple(param1:String, param2:Boolean, param3:String) : String
      {
         return param2 ? "</" + param1 + ">" : "<" + param1 + ">";
      }
      
      protected function onTag_COLOR(param1:String, param2:Boolean, param3:String) : String
      {
         if(!param2)
         {
            return "<font color=\"" + param3 + "\">";
         }
         return "</font>";
      }
      
      protected function onTag_FONT(param1:String, param2:Boolean, param3:String) : String
      {
         if(!param2)
         {
            return "<font face=\"" + param3 + "\">";
         }
         return "</font>";
      }
      
      protected function onTag_ALIGN(param1:String, param2:Boolean, param3:String) : String
      {
         if(!param2)
         {
            return "<p align=\"" + param3 + "\">";
         }
         return "</p>";
      }
      
      protected function onTag_SIZE(param1:String, param2:Boolean, param3:String) : String
      {
         var _loc4_:int = 0;
         if(!param2)
         {
            if(param3 == "normal")
            {
               _loc4_ = this.normalFontSize;
            }
            else if(param3 == "small")
            {
               _loc4_ = this.smallFontSize;
            }
            else if(param3 == "large")
            {
               _loc4_ = this.largeFontSize;
            }
            else if(Boolean(param3.length) && param3.charAt(0) == "+")
            {
               _loc4_ = this.smallFontSize + int(param3.substr(1));
            }
            else if(Boolean(param3.length) && param3.charAt(0) == "-")
            {
               _loc4_ = this.smallFontSize - int(param3.substr(1));
            }
            else
            {
               _loc4_ = parseInt(param3);
            }
            if(_loc4_ > this.maxFontSize)
            {
               this.maxFontSize = _loc4_;
            }
            return "<font size=\"" + _loc4_ + "\">";
         }
         return "</font>";
      }
      
      protected function getTagText(param1:Boolean = false) : String
      {
         var _loc3_:int = 0;
         var _loc2_:int = this._readPos;
         var _loc4_:String = "";
         while(true)
         {
            _loc3_ = this._text.indexOf("[",_loc2_);
            if(_loc3_ == -1)
            {
               break;
            }
            if(this._text.charCodeAt(_loc3_ - 1) != 92)
            {
               _loc4_ += this._text.substring(_loc2_,_loc3_);
               break;
            }
            _loc4_ += this._text.substring(_loc2_,_loc3_ - 1);
            _loc4_ += "[";
            _loc2_ = _loc3_ + 1;
         }
         if(_loc3_ == -1)
         {
            return null;
         }
         if(param1)
         {
            this._readPos = _loc3_;
         }
         return _loc4_;
      }
      
      public function parse(param1:String, param2:Boolean = false) : String
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Boolean = false;
         var _loc7_:String = null;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:Function = null;
         this._text = param1;
         this.maxFontSize = 0;
         var _loc3_:int = 0;
         var _loc11_:String = "";
         while(true)
         {
            _loc4_ = this._text.indexOf("[",_loc3_);
            if(_loc4_ == -1)
            {
               break;
            }
            if(_loc4_ > 0 && this._text.charCodeAt(_loc4_ - 1) == 92)
            {
               _loc11_ += this._text.substring(_loc3_,_loc4_ - 1);
               _loc11_ += "[";
               _loc3_ = _loc4_ + 1;
            }
            else
            {
               _loc11_ += this._text.substring(_loc3_,_loc4_);
               _loc3_ = _loc4_;
               _loc4_ = this._text.indexOf("]",_loc3_);
               if(_loc4_ == -1)
               {
                  break;
               }
               _loc6_ = this._text.charAt(_loc3_ + 1) == "/";
               _loc7_ = this._text.substring(_loc6_ ? _loc3_ + 2 : _loc3_ + 1,_loc4_);
               this._readPos = _loc4_ + 1;
               _loc8_ = null;
               _loc9_ = null;
               _loc5_ = _loc7_.indexOf("=");
               if(_loc5_ != -1)
               {
                  _loc8_ = _loc7_.substring(_loc5_ + 1);
                  _loc7_ = _loc7_.substring(0,_loc5_);
               }
               _loc7_ = _loc7_.toLowerCase();
               _loc10_ = this._handlers[_loc7_];
               if(_loc10_ != null)
               {
                  _loc9_ = _loc10_(_loc7_,_loc6_,_loc8_);
                  if(_loc9_ != null && !param2)
                  {
                     _loc11_ += _loc9_;
                  }
               }
               else if(!this.unrecognizedTags[_loc7_])
               {
                  _loc11_ += this._text.substring(_loc3_,this._readPos);
               }
               _loc3_ = this._readPos;
            }
         }
         if(_loc3_ < this._text.length)
         {
            _loc11_ += this._text.substr(_loc3_);
         }
         this._text = null;
         return _loc11_;
      }
   }
}

