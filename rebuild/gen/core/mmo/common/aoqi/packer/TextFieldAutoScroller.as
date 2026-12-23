// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.packer
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import com.fairygui.GTextField;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.EventBinder;
   import mmo.util.emulator.SpriteEmulator;
   
   public class TextFieldAutoScroller
   {
      
      private static const ROLL_SPEED:Number = 0.5;
      
      private var _rollDirection:int = 1;
      
      private var _txt:*;
      
      private var _binder:EventBinder;
      
      private var _value:String;
      
      private var _isHtmlText:Boolean = false;
      
      private var _nowIndex:int;
      
      private var _frame:int = 0;
      
      private var _initWidth:Number;
      
      private var _initPt:Point;
      
      public function TextFieldAutoScroller(param1:*)
      {
         super();
         this._txt = param1;
         this._initPt = new Point(param1.x,param1.y);
         this._initWidth = param1.width;
      }
      
      public function setTxt(param1:String, param2:Boolean = false) : void
      {
         var _loc3_:Rectangle = null;
         if(this._value != param1)
         {
            this._nowIndex = 0;
         }
         this._value = param1;
         this._isHtmlText = param2;
         if(param2 && this._txt is TextField)
         {
            this._txt.htmlText = param1;
         }
         else
         {
            this._txt.text = param1;
         }
         DisplayUtil.removeChildByName(this._txt.parent,"$wrapTextContainer_" + this._txt.name);
         if(!this.checkIsNeed2Scroll())
         {
            this.stopScroll();
            if(Boolean(this._txt.parent) && this._txt.parent.name == "$wrapTextContainer_" + this._txt.name)
            {
               this._txt.x = 0;
            }
            else
            {
               this._txt.x = this._initPt.x;
            }
         }
         else
         {
            if(this._binder == null)
            {
               this._nowIndex = 0;
               this._binder = new EventBinder(this._txt);
            }
            _loc3_ = this._txt.scrollRect;
            this._txt.scrollRect = _loc3_;
            this._binder.bind(this._txt,Event.ENTER_FRAME,this.onScrollTxt);
         }
      }
      
      public function set htmlText(param1:String) : void
      {
         this.setTxt(param1,true);
      }
      
      private function onScrollTxt(param1:Event) : void
      {
         this._txt.scrollH += this._rollDirection;
         if(this._txt.scrollH >= this._txt.maxScrollH)
         {
            this._rollDirection = -1;
         }
         else if(this._txt.scrollH <= 0)
         {
            this._rollDirection = 1;
         }
      }
      
      private function stopScroll() : void
      {
         if(this._binder != null)
         {
            this._binder.unBindAll();
         }
      }
      
      private function setTextContent(param1:Event) : void
      {
         var _loc2_:String = null;
         ++this._frame;
         if(this._frame >= 12)
         {
            this._frame = 0;
            _loc2_ = this.getNowTextContent(this._value);
            if(this._isHtmlText && this._txt is TextField)
            {
               this._txt.htmlText = _loc2_;
            }
            else
            {
               this._txt.text = _loc2_;
            }
         }
      }
      
      private function getNowTextContent(param1:String) : String
      {
         var _loc2_:* = "";
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < param1.length)
         {
            _loc3_.push(param1.charAt(_loc4_));
            _loc4_++;
         }
         _loc3_.push(" ");
         _loc3_.push(" ");
         _loc3_.push(" ");
         var _loc5_:int = this._nowIndex;
         while(_loc5_ < this._nowIndex + 7)
         {
            _loc2_ += _loc3_[_loc5_ % _loc3_.length];
            _loc5_++;
         }
         ++this._nowIndex;
         if(this._nowIndex % _loc3_.length == 0)
         {
            this._nowIndex = 0;
         }
         return _loc2_;
      }
      
      private function setScrollRect() : void
      {
         this._txt.width = this._txt.textWidth + 10;
         var _loc1_:SpriteEmulator = new SpriteEmulator(this._txt.parent);
         var _loc2_:Rectangle = new Rectangle(0,0,this._initWidth,this._txt.height);
         this._txt.scrollRect = _loc2_;
         var _loc3_:Sprite = new Sprite();
         _loc3_.graphics.beginFill(16711680);
         _loc3_.graphics.drawRect(0,0,_loc2_.width,_loc2_.height);
         _loc3_.graphics.endFill();
         _loc3_.alpha = 0.2;
         _loc3_.x = this._txt.x;
         _loc3_.y = this._txt.y;
         _loc1_.addChild(_loc3_);
      }
      
      private function setMask() : void
      {
         var _loc2_:Rectangle = null;
         var _loc3_:* = undefined;
         var _loc1_:SpriteEmulator = new SpriteEmulator(this._txt.parent);
         if(this._txt is GTextField)
         {
            _loc3_ = new GComponent(new Sprite());
            _loc2_ = GObject(this._txt).displayObject.getRect(_loc1_.displayObject);
         }
         else
         {
            _loc3_ = new Sprite();
            _loc2_ = this._txt.getRect(_loc1_.displayObject);
         }
         var _loc4_:Sprite = new Sprite();
         _loc4_.graphics.beginFill(16711680);
         _loc4_.graphics.drawRect(0,0,_loc2_.width,_loc2_.height);
         _loc4_.graphics.endFill();
         _loc3_.x = this._txt.x;
         _loc3_.y = this._txt.y;
         this._txt.y = 0;
         _loc4_.x = 0;
         _loc4_.y = 0;
         if(this._txt is GTextField)
         {
            _loc3_.touchable = false;
            _loc3_.addChild(new GObject(_loc4_));
         }
         else
         {
            _loc3_.mouseEnabled = false;
            _loc3_.addChild(_loc4_);
         }
         _loc3_.addChild(this._txt);
         _loc3_.mask = _loc4_;
         _loc3_.name = "$wrapTextContainer_" + this._txt.name;
         _loc1_.addChild(_loc3_);
      }
      
      private function checkIsNeed2Scroll() : Boolean
      {
         return !this.checkWidthIsEnough() && this.checkIsSingleLine();
      }
      
      private function checkIsSingleLine() : Boolean
      {
         if(this._txt is GTextField)
         {
            return GTextField(this._txt).singleLine;
         }
         return !this._txt.multiline;
      }
      
      private function checkWidthIsEnough() : Boolean
      {
         if(this._txt == null)
         {
            return false;
         }
         if(this._txt is GTextField)
         {
            return this._initWidth >= GTextField(this._txt).textWidth + 10;
         }
         return this._initWidth >= this._txt.textWidth;
      }
      
      public function dispose() : void
      {
         this.stopScroll();
      }
   }
}

