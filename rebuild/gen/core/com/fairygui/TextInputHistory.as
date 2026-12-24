// LATER: decompiled from the live library_fairygui.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package com.fairygui
{
   import flash.events.Event;
   import flash.text.TextField;
   
   public class TextInputHistory
   {
      
      private static var _inst:TextInputHistory;
      
      private var _undoBuffer:Vector.<String>;
      
      private var _redoBuffer:Vector.<String>;
      
      private var _currentText:String;
      
      private var _textField:TextField;
      
      private var _lock:Boolean;
      
      public var maxHistoryLength:int = 5;
      
      public function TextInputHistory()
      {
         super();
         this._undoBuffer = new Vector.<String>();
         this._redoBuffer = new Vector.<String>();
      }
      
      public static function get inst() : TextInputHistory
      {
         if(_inst == null)
         {
            _inst = new TextInputHistory();
         }
         return _inst;
      }
      
      public function startRecord(param1:TextField) : void
      {
         this._undoBuffer.length = 0;
         this._redoBuffer.length = 0;
         this._textField = param1;
         this._lock = false;
         this._currentText = param1.text;
      }
      
      public function markChanged(param1:TextField) : void
      {
         if(this._textField != param1)
         {
            return;
         }
         if(this._lock)
         {
            return;
         }
         var _loc2_:String = this._textField.text;
         if(this._currentText == _loc2_)
         {
            return;
         }
         this._undoBuffer.push(this._currentText);
         if(this._undoBuffer.length > this.maxHistoryLength)
         {
            this._undoBuffer.splice(0,1);
         }
         this._currentText = _loc2_;
      }
      
      public function stopRecord(param1:TextField) : void
      {
         if(this._textField != param1)
         {
            return;
         }
         this._undoBuffer.length = 0;
         this._redoBuffer.length = 0;
         this._textField = null;
         this._currentText = null;
      }
      
      public function undo(param1:TextField) : void
      {
         if(this._textField != param1)
         {
            return;
         }
         if(this._undoBuffer.length == 0)
         {
            return;
         }
         var _loc2_:String = this._undoBuffer.pop();
         this._redoBuffer.push(this._currentText);
         this._lock = true;
         this._textField.text = _loc2_;
         this._currentText = _loc2_;
         this._lock = false;
         this._textField.dispatchEvent(new Event(Event.CHANGE));
      }
      
      public function redo(param1:TextField) : void
      {
         if(this._textField != param1)
         {
            return;
         }
         if(this._redoBuffer.length == 0)
         {
            return;
         }
         var _loc2_:String = this._redoBuffer.pop();
         this._undoBuffer.push(this._currentText);
         this._lock = true;
         this._textField.text = _loc2_;
         var _loc3_:int = _loc2_.length - this._currentText.length;
         if(_loc3_ > 0)
         {
            this._textField.setSelection(this._textField.caretIndex + _loc3_,this._textField.caretIndex + _loc3_);
         }
         this._currentText = _loc2_;
         this._lock = false;
         this._textField.dispatchEvent(new Event(Event.CHANGE));
      }
   }
}

