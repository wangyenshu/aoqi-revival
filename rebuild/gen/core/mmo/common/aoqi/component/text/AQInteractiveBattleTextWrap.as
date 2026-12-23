// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.text
{
   import com.adobe.utils.StringUtil;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.utils.setTimeout;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.battleconfig.entry.IBattleEntry;
   import mmo.play.globalfunctions.forSvc;
   
   public class AQInteractiveBattleTextWrap implements IAQInteractiveBattleTextWrap
   {
      
      private var _sp:Sprite;
      
      private var _textField:TextField;
      
      private var _plainTexts:Array = [];
      
      private var _rawText:String = "";
      
      private var _plainText:String = "";
      
      private var _removingWords:Array = [];
      
      private var _htmlRanges:Array = [];
      
      private var _normalEntries:Array = [];
      
      private var _extraEntries:Array = [];
      
      private var _highlight:String = "#00FFFF";
      
      private var _overlapBtns:Array = [];
      
      public function AQInteractiveBattleTextWrap(param1:Sprite)
      {
         super();
         this._sp = param1;
         this._textField = this._sp["txt"];
      }
      
      private static function textToLines(param1:String) : Array
      {
         var _loc2_:RegExp = /<br\s*\/?>/gi;
         var _loc3_:String = param1.replace(_loc2_,"\n");
         var _loc4_:RegExp = /\r\n|\n|\r/g;
         return _loc3_.split(_loc4_);
      }
      
      private static function findNormalEntries(param1:Array) : Array
      {
         var entries:Array = null;
         var texts:Array = param1;
         entries = [];
         texts.forEach(function(param1:String, ... rest):void
         {
            var i:int = 0;
            var content:String = null;
            var e:IBattleEntry = null;
            var input:String = param1;
            var _:Array = rest;
            var pattern:RegExp = /\[([^\]]+)\]/g;
            var matches:Array = input.match(pattern);
            if(Boolean(matches) && matches.length > 0)
            {
               i = 0;
               while(i < matches.length)
               {
                  content = matches[i].substring(1,matches[i].length - 1);
                  e = matchNormalEntry(content);
                  if(Boolean(e) && entries.every(function(param1:IBattleEntry, ... rest):Boolean
                  {
                     return param1.name != e.name;
                  }))
                  {
                     entries.push(e);
                  }
                  i++;
               }
            }
         });
         return entries;
      }
      
      private static function matchNormalEntry(param1:String) : IBattleEntry
      {
         var _loc2_:IBattleConfig = forSvc(IBattleConfig);
         return _loc2_.getEntry(param1);
      }
      
      public function setHighlight(param1:String) : IAQInteractiveBattleTextWrap
      {
         this._highlight = param1;
         return this;
      }
      
      public function setTexts(param1:Array) : IAQInteractiveBattleTextWrap
      {
         this._rawText = param1.join("\n");
         return this;
      }
      
      public function setText(param1:String) : IAQInteractiveBattleTextWrap
      {
         this._rawText = param1;
         return this;
      }
      
      public function addRemovingWords(param1:String) : IAQInteractiveBattleTextWrap
      {
         this._removingWords.push(param1);
         return this;
      }
      
      public function setExtraEntries(param1:Array) : IAQInteractiveBattleTextWrap
      {
         this._extraEntries = param1.concat();
         return this;
      }
      
      public function setExtraEntriesConfigArr(param1:Array) : IAQInteractiveBattleTextWrap
      {
         var arr:Array = param1;
         return this.setExtraEntries(arr.map(function(param1:String, ... rest):IBattleEntry
         {
            return new BattleEntryStringLike(param1);
         }));
      }
      
      public function render(param1:Boolean = true) : IAQInteractiveBattleTextWrap
      {
         var measuredWidth:int;
         var autoDraw:Boolean = param1;
         this.removeExistingButtons();
         this.prepareText();
         this._normalEntries = findNormalEntries(this._plainTexts);
         this._textField.htmlText = this.decorate(this._plainText);
         measuredWidth = this._textField.textWidth;
         if(autoDraw)
         {
            setTimeout(function():void
            {
               if(Boolean(_textField))
               {
                  drawEntries();
               }
            },100);
         }
         return this;
      }
      
      private function prepareText() : void
      {
         this._htmlRanges = [];
         this._plainText = this.parseHtmlText(this._rawText);
         this._plainTexts = textToLines(this._plainText);
      }
      
      private function parseHtmlText(param1:String) : String
      {
         var _loc7_:Array = null;
         var _loc8_:String = null;
         var _loc9_:Array = null;
         var _loc10_:String = null;
         var _loc11_:Boolean = false;
         param1 = param1.replace(/\r\n|\r/g,"\n");
         var _loc2_:RegExp = /<[^>]*>/g;
         var _loc3_:String = "";
         var _loc4_:int = 0;
         var _loc5_:Object = this.createTextStyle();
         var _loc6_:Array = [];
         while(true)
         {
            _loc7_ = _loc2_.exec(param1);
            if(_loc7_ == null)
            {
               break;
            }
            _loc3_ = this.appendStyledText(_loc3_,param1.substring(_loc4_,_loc7_.index),_loc5_);
            _loc8_ = _loc7_[0];
            _loc9_ = _loc8_.match(/<\s*\/?\s*([a-z0-9]+)/i);
            if(Boolean(_loc9_))
            {
               _loc10_ = _loc9_[1].toLowerCase();
               _loc11_ = /^<\s*\//.test(_loc8_);
               if(!_loc11_ && _loc10_ == "br")
               {
                  _loc3_ += "\n";
               }
               else if(_loc11_)
               {
                  _loc5_ = this.restoreTextStyle(_loc10_,_loc6_,_loc5_);
               }
               else if(this.isStyledTag(_loc10_))
               {
                  _loc6_.push({
                     "name":_loc10_,
                     "style":_loc5_
                  });
                  _loc5_ = this.cloneTextStyle(_loc5_);
                  this.applyTagStyle(_loc5_,_loc10_,_loc8_);
               }
            }
            _loc4_ = _loc2_.lastIndex;
         }
         return this.appendStyledText(_loc3_,param1.substring(_loc4_),_loc5_);
      }
      
      private function appendStyledText(param1:String, param2:String, param3:Object) : String
      {
         var _loc6_:Object = null;
         var _loc4_:String = this.decodeHtmlEntities(param2);
         if(_loc4_.length == 0)
         {
            return param1;
         }
         var _loc5_:int = param1.length;
         param1 += _loc4_;
         if(this.hasTextStyle(param3))
         {
            _loc6_ = this._htmlRanges.length > 0 ? this._htmlRanges[this._htmlRanges.length - 1] : null;
            if(Boolean(_loc6_) && Boolean(_loc6_.end == _loc5_) && this.sameTextStyle(_loc6_,param3))
            {
               _loc6_.end = param1.length;
               _loc6_.text += _loc4_;
            }
            else
            {
               this._htmlRanges.push({
                  "start":_loc5_,
                  "end":param1.length,
                  "text":_loc4_,
                  "color":param3.color,
                  "underline":param3.underline,
                  "bold":param3.bold,
                  "italic":param3.italic
               });
            }
         }
         return param1;
      }
      
      private function createTextStyle() : Object
      {
         return {
            "color":null,
            "underline":false,
            "bold":false,
            "italic":false
         };
      }
      
      private function cloneTextStyle(param1:Object) : Object
      {
         return {
            "color":param1.color,
            "underline":param1.underline,
            "bold":param1.bold,
            "italic":param1.italic
         };
      }
      
      private function isStyledTag(param1:String) : Boolean
      {
         return param1 == "font" || param1 == "span" || param1 == "u" || param1 == "b" || param1 == "strong" || param1 == "i" || param1 == "em";
      }
      
      private function applyTagStyle(param1:Object, param2:String, param3:String) : void
      {
         var _loc4_:String = null;
         if(param2 == "font" || param2 == "span")
         {
            _loc4_ = this.extractColor(param3);
            if(Boolean(_loc4_))
            {
               param1.color = _loc4_;
            }
         }
         if(param2 == "u")
         {
            param1.underline = true;
         }
         if(param2 == "b" || param2 == "strong")
         {
            param1.bold = true;
         }
         if(param2 == "i" || param2 == "em")
         {
            param1.italic = true;
         }
      }
      
      private function restoreTextStyle(param1:String, param2:Array, param3:Object) : Object
      {
         var _loc5_:Object = null;
         var _loc4_:int = param2.length - 1;
         while(_loc4_ >= 0)
         {
            if(param2[_loc4_].name == param1)
            {
               _loc5_ = param2[_loc4_].style;
               param2.splice(_loc4_);
               return _loc5_;
            }
            _loc4_--;
         }
         return param3;
      }
      
      private function extractColor(param1:String) : String
      {
         var _loc2_:Array = param1.match(/\bcolor\s*=\s*["']([^"']+)["']/i);
         if(Boolean(_loc2_))
         {
            return _loc2_[1];
         }
         _loc2_ = param1.match(/\bcolor\s*=\s*([^\s>]+)/i);
         if(Boolean(_loc2_))
         {
            return _loc2_[1];
         }
         var _loc3_:Array = param1.match(/\bstyle\s*=\s*["']([^"']+)["']/i);
         if(Boolean(_loc3_))
         {
            _loc2_ = _loc3_[1].match(/(?:^|;)\s*color\s*:\s*([^;]+)/i);
            if(Boolean(_loc2_))
            {
               return _loc2_[1];
            }
         }
         return null;
      }
      
      private function hasTextStyle(param1:Object) : Boolean
      {
         return param1.color != null || Boolean(param1.underline) || Boolean(param1.bold) || Boolean(param1.italic);
      }
      
      private function sameTextStyle(param1:Object, param2:Object) : Boolean
      {
         return param1.color == param2.color && param1.underline == param2.underline && param1.bold == param2.bold && param1.italic == param2.italic;
      }
      
      private function decodeHtmlEntities(param1:String) : String
      {
         return param1.split("&lt;").join("<").split("&gt;").join(">").split("&quot;").join("\"").split("&#39;").join("\'").split("&apos;").join("\'").split("&amp;").join("&");
      }
      
      private function removeExistingButtons() : void
      {
         this._overlapBtns.forEach(function(param1:SimpleButton, ... rest):void
         {
            if(Boolean(param1) && Boolean(param1.parent))
            {
               param1.parent.removeChild(param1);
            }
         });
         this._overlapBtns = [];
      }
      
      public function drawEntries() : void
      {
         var allEntries:Array = [].concat(this._extraEntries).concat(this._normalEntries);
         allEntries.forEach(function(param1:IBattleEntry, ... rest):void
         {
            var fullName:String;
            var result:Array;
            var keyLength:int = 0;
            var entry:IBattleEntry = param1;
            var _:Array = rest;
            if(Boolean(StringUtil.isNullOrEmpty(entry.desc)) || wordPass(entry.name))
            {
               return;
            }
            fullName = entryStyle(entry.name);
            result = findAllPositions(_plainText,fullName,[]);
            keyLength = fullName.length;
            result.forEach(function(param1:int, ... rest):void
            {
               var _loc4_:int = 0;
               var _loc5_:Rectangle = null;
               var _loc6_:SimpleButton = null;
               var _loc3_:int = 0;
               while(_loc3_ < keyLength)
               {
                  _loc4_ = param1 + _loc3_;
                  _loc5_ = _textField.getCharBoundaries(_loc4_);
                  if(_loc5_ != null)
                  {
                     _loc6_ = addRect(_loc5_);
                     TipsManager.getInstance().addBattleEntryTips(_loc6_,entry);
                     _overlapBtns.push(_loc6_);
                  }
                  _loc3_++;
               }
            });
         });
      }
      
      internal function findAllPositions(param1:String, param2:String, param3:Array, param4:int = 0) : Array
      {
         var _loc6_:int = 0;
         var _loc5_:int = param1.indexOf(param2);
         if(_loc5_ == -1)
         {
            return param3;
         }
         _loc6_ = _loc5_ + param4;
         param3.push(_loc6_);
         return this.findAllPositions(param1.slice(_loc5_ + param2.length),param2,param3,_loc6_ + param2.length);
      }
      
      private function addRect(param1:Rectangle) : SimpleButton
      {
         var _loc2_:Sprite = new Sprite();
         _loc2_.graphics.beginFill(0,0.3);
         _loc2_.graphics.drawRect(0,0,param1.width,param1.height);
         _loc2_.graphics.endFill();
         var _loc3_:SimpleButton = new SimpleButton(null,null,null,_loc2_);
         _loc3_.x = this._textField.x + param1.x;
         _loc3_.y = this._textField.y + param1.y;
         this._sp.addChild(_loc3_);
         return _loc3_;
      }
      
      private function decorate(param1:String) : String
      {
         var _loc2_:String = this.maskHtmlRanges(param1);
         _loc2_ = this.decorateEntries(_loc2_);
         _loc2_ = this.restoreHtmlRanges(_loc2_);
         return _loc2_.replace(/\r\n|\n|\r/g,"<br>");
      }
      
      private function decorateEntries(param1:String) : String
      {
         var t:String = null;
         var text:String = param1;
         t = text;
         this._normalEntries.forEach(function(param1:IBattleEntry, ... rest):void
         {
            var _loc3_:String = entryStyle(param1.name);
            if(Boolean(StringUtil.isNullOrEmpty(param1.desc)) || wordPass(param1.name))
            {
               t = t.split(_loc3_).join(StringUtil.format("<font color=\'%s\'>%s</font>",_highlight,_loc3_));
            }
            else
            {
               t = t.split(_loc3_).join(StringUtil.format("<font color=\'%s\'><u>%s</u></font>",_highlight,_loc3_));
            }
         });
         this._extraEntries.forEach(function(param1:IBattleEntry, ... rest):void
         {
            var _loc3_:String = entryStyle(param1.name);
            if(Boolean(StringUtil.isNullOrEmpty(param1.desc)) || wordPass(param1.name))
            {
               t = t.split(_loc3_).join(StringUtil.format("<font color=\'%s\'>%s</font>",_highlight,_loc3_));
            }
            else
            {
               t = t.split(_loc3_).join(StringUtil.format("<font color=\'%s\'><u>%s</u></font>",_highlight,_loc3_));
            }
         });
         return t;
      }
      
      private function maskHtmlRanges(param1:String) : String
      {
         var _loc4_:Object = null;
         var _loc2_:String = param1;
         var _loc3_:int = this._htmlRanges.length - 1;
         while(_loc3_ >= 0)
         {
            _loc4_ = this._htmlRanges[_loc3_];
            _loc4_.token = "__AQ_HTML_RANGE_" + _loc3_ + "__";
            _loc2_ = _loc2_.substring(0,_loc4_.start) + _loc4_.token + _loc2_.substring(_loc4_.end);
            _loc3_--;
         }
         return _loc2_;
      }
      
      private function restoreHtmlRanges(param1:String) : String
      {
         var t:String = null;
         var text:String = param1;
         t = text;
         this._htmlRanges.forEach(function(param1:Object, ... rest):void
         {
            var _loc3_:String = wrapTextStyle(decorateEntries(param1.text),param1);
            t = t.split(param1.token).join(_loc3_);
         });
         return t;
      }
      
      private function wrapTextStyle(param1:String, param2:Object) : String
      {
         var _loc3_:String = param1;
         if(Boolean(param2.italic))
         {
            _loc3_ = "<i>" + _loc3_ + "</i>";
         }
         if(Boolean(param2.bold))
         {
            _loc3_ = "<b>" + _loc3_ + "</b>";
         }
         if(Boolean(param2.underline))
         {
            _loc3_ = "<u>" + _loc3_ + "</u>";
         }
         if(param2.color != null)
         {
            _loc3_ = StringUtil.format("<font color=\'%s\'>%s</font>",param2.color,_loc3_);
         }
         return _loc3_;
      }
      
      private function wordPass(param1:String) : Boolean
      {
         return this._removingWords.indexOf(param1) != -1;
      }
      
      private function entryStyle(param1:String) : String
      {
         return "[" + param1 + "]";
      }
   }
}

