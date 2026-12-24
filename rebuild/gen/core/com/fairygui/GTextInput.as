// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import com.fairygui.utils.ToolSet;
   import com.fairygui.utils.UBBParser;
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.FocusEvent;
   import flash.events.KeyboardEvent;
   import flash.system.Capabilities;
   import flash.system.IME;
   import flash.text.TextFieldType;
   
   public class GTextInput extends GTextField
   {
      
      private var _changed:Boolean;
      
      private var _promptText:String;
      
      private var _password:Boolean;
      
      public var disableIME:Boolean;
      
      public function GTextInput()
      {
         super();
         this.focusable = true;
         _textField.wordWrap = true;
         _textField.addEventListener(KeyboardEvent.KEY_DOWN,this.__textChanged);
         _textField.addEventListener(Event.CHANGE,this.__textChanged);
         _textField.addEventListener(FocusEvent.FOCUS_IN,this.__focusIn);
         _textField.addEventListener(FocusEvent.FOCUS_OUT,this.__focusOut);
      }
      
      public function set maxLength(param1:int) : void
      {
         _textField.maxChars = param1;
      }
      
      public function get maxLength() : int
      {
         return _textField.maxChars;
      }
      
      public function set editable(param1:Boolean) : void
      {
         if(param1)
         {
            _textField.type = TextFieldType.INPUT;
            _textField.selectable = true;
         }
         else
         {
            _textField.type = TextFieldType.DYNAMIC;
            _textField.selectable = false;
         }
      }
      
      public function get editable() : Boolean
      {
         return _textField.type == TextFieldType.INPUT;
      }
      
      public function get promptText() : String
      {
         return this._promptText;
      }
      
      public function set promptText(param1:String) : void
      {
         this._promptText = param1;
         this.renderNow();
      }
      
      public function get restrict() : String
      {
         return _textField.restrict;
      }
      
      public function set restrict(param1:String) : void
      {
         _textField.restrict = param1;
      }
      
      public function get password() : Boolean
      {
         return this._password;
      }
      
      public function set password(param1:Boolean) : void
      {
         if(this._password != param1)
         {
            this._password = param1;
            this.render();
         }
      }
      
      override protected function createDisplayObject(param1:DisplayObject = null) : void
      {
         super.createDisplayObject(param1);
         _textField.type = TextFieldType.INPUT;
         _textField.selectable = true;
         _textField.mouseEnabled = true;
      }
      
      override public function get text() : String
      {
         if(this._changed)
         {
            this._changed = false;
            _text = _textField.text.replace(/\r\n/g,"\n");
            _text = _text.replace(/\r/g,"\n");
         }
         return _text;
      }
      
      override protected function updateAutoSize() : void
      {
      }
      
      override protected function render() : void
      {
         this.renderNow();
      }
      
      override protected function renderNow() : void
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         _loc1_ = this.width;
         if(_loc1_ != _textField.width)
         {
            _textField.width = _loc1_;
         }
         _loc2_ = this.height + _fontAdjustment + 1;
         if(_loc2_ != _textField.height)
         {
            _textField.height = _loc2_;
         }
         _yOffset = -_fontAdjustment;
         _textField.y = this.y + _yOffset;
         if(!_text && Boolean(this._promptText))
         {
            _textField.displayAsPassword = false;
            _textField.htmlText = UBBParser.inst.parse(ToolSet.encodeHTML(this._promptText));
         }
         else
         {
            _textField.displayAsPassword = this._password;
            _textField.text = _text;
         }
         this._changed = false;
      }
      
      override protected function handleSizeChanged() : void
      {
         _textField.width = this.width;
         _textField.height = this.height + _fontAdjustment;
      }
      
      override public function setup_beforeAdd(param1:XML, param2:String) : void
      {
         super.setup_beforeAdd(param1,param2);
         this._promptText = param1.@prompt;
         var _loc3_:String = param1.@maxLength;
         if(Boolean(_loc3_))
         {
            _textField.maxChars = parseInt(_loc3_);
         }
         _loc3_ = param1.@restrict;
         if(Boolean(_loc3_))
         {
            _textField.restrict = _loc3_;
         }
         this._password = param1.@password == "true";
      }
      
      override public function setup_afterAdd(param1:XML, param2:String) : void
      {
         super.setup_afterAdd(param1,param2);
         if(!_text)
         {
            if(Boolean(this._promptText))
            {
               _textField.displayAsPassword = false;
               _textField.htmlText = UBBParser.inst.parse(ToolSet.encodeHTML(this._promptText));
            }
         }
      }
      
      private function __textChanged(param1:Event) : void
      {
         this._changed = true;
         TextInputHistory.inst.markChanged(_textField);
      }
      
      private function __focusIn(param1:Event) : void
      {
         if(this.disableIME && Capabilities.hasIME)
         {
            IME.enabled = false;
         }
         if(!_text && Boolean(this._promptText))
         {
            _textField.displayAsPassword = this._password;
            _textField.text = "";
         }
         TextInputHistory.inst.startRecord(_textField);
      }
      
      private function __focusOut(param1:Event) : void
      {
         if(this.disableIME && Capabilities.hasIME)
         {
            IME.enabled = true;
         }
         _text = _textField.text;
         TextInputHistory.inst.stopRecord(_textField);
         this._changed = false;
         if(!_text && Boolean(this._promptText))
         {
            _textField.displayAsPassword = false;
            _textField.htmlText = UBBParser.inst.parse(ToolSet.encodeHTML(this._promptText));
         }
      }
   }
}

