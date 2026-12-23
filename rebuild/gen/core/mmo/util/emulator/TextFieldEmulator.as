// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.GTextField;
   import com.fairygui.GTextInput;
   import flash.text.TextField;
   import flash.utils.getQualifiedClassName;
   
   public class TextFieldEmulator extends InteractiveObjectEmulator
   {
      
      public function TextFieldEmulator(param1:*)
      {
         super(param1);
         if(param1 is TextField || param1 is GTextField)
         {
            return;
         }
         throw new Error("nonsupport type " + getQualifiedClassName(param1) + " only support TextField and GTextField");
      }
      
      public function get text() : String
      {
         return this._source.text;
      }
      
      public function set text(param1:String) : void
      {
         this._source.text = param1;
      }
      
      public function get asTextField() : TextField
      {
         return this._source as TextField;
      }
      
      public function get restrict() : String
      {
         return _source.restrict;
      }
      
      public function set restrict(param1:String) : void
      {
         _source.restrict = param1;
      }
      
      public function get isGTextInput() : Boolean
      {
         return this._source is GTextInput;
      }
      
      public function get selectable() : Boolean
      {
         if(this.isGObject)
         {
            return this.isGTextInput && Boolean(this.asGObject.asTextInput.editable);
         }
         return this.asTextField.selectable;
      }
      
      public function get selectionBeginIndex() : int
      {
         if(this.isGObject)
         {
            return (this.asGObject.displayObject as TextField).selectionBeginIndex;
         }
         return this.asTextField.selectionBeginIndex;
      }
      
      public function get selectionEndIndex() : int
      {
         if(this.isGObject)
         {
            return (this.asGObject.displayObject as TextField).selectionEndIndex;
         }
         return this.asTextField.selectionEndIndex;
      }
      
      public function set selectable(param1:Boolean) : void
      {
         if(this.isGObject)
         {
            this.asGObject.asTextInput.editable = param1;
         }
         else
         {
            this.asTextField.selectable = param1;
         }
      }
      
      public function setSelection(param1:int, param2:int) : void
      {
         if(this.isGObject)
         {
            (this.asGObject.displayObject as TextField).setSelection(param1,param2);
         }
         else
         {
            this.asTextField.setSelection(param1,param2);
         }
      }
   }
}

