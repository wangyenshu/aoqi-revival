// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.data
{
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import mmo.common.DisplayUtil;
   import mmo.region.Translator;
   
   public class ChoiceTextField
   {
      
      private var choiceSprite:Sprite;
      
      private var _txtField:TextField;
      
      private var _txt:String;
      
      private var _callback:Function;
      
      private var _choiceId:int;
      
      private var _txtSp:Sprite;
      
      public function ChoiceTextField(param1:String, param2:int, param3:Function = null, param4:int = 1)
      {
         super();
         this.choiceSprite = new Sprite();
         this._txtField = new TextField();
         this._txt = param1;
         this._callback = param3;
         this._choiceId = param2;
         this.initTxtField();
         var _loc5_:Sprite = ChoiceType.getTypeSprite(param4);
         this.choiceSprite.addChild(_loc5_);
         DisplayUtil.scaleDisplay(_loc5_,24,24);
         DisplayUtil.middleDisplay(_loc5_,24,24);
         this.choiceSprite.addChild(this._txtField);
         this.addSprite();
      }
      
      public function get textField() : TextField
      {
         return this._txtField;
      }
      
      private function initTxtField() : void
      {
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.bold = true;
         _loc1_.color = 16737792;
         _loc1_.size = 14;
         this._txtField.defaultTextFormat = _loc1_;
         this._txtField.mouseWheelEnabled = false;
         this._txtField.wordWrap = true;
         this._txtField.autoSize = TextFieldAutoSize.LEFT;
         this._txtField.multiline = false;
         this._txtField.selectable = false;
         this._txtField.x = 25;
         this._txtField.width = 430;
         this._txtField.htmlText = Translator.translate(this._txt);
         this._txtField.width = this._txtField.textWidth + 5;
      }
      
      private function addSprite() : void
      {
         this._txtSp = new Sprite();
         this._txtSp.x = this._txtField.x;
         this._txtSp.y = this._txtField.y;
         this._txtSp.graphics.beginFill(16777215,0);
         this._txtSp.graphics.drawRect(0,0,this._txtField.width,this._txtField.height);
         this._txtSp.graphics.endFill();
         this.choiceSprite.addChild(this._txtSp);
         this._txtSp.addEventListener(MouseEvent.CLICK,this.onClickSp);
         this._txtSp.addEventListener(MouseEvent.ROLL_OVER,this.onRollOver);
         this._txtSp.buttonMode = true;
      }
      
      private function onRollOver(param1:MouseEvent) : void
      {
         this._txtSp.removeEventListener(MouseEvent.ROLL_OVER,this.onRollOver);
         this._txtSp.addEventListener(MouseEvent.ROLL_OUT,this.onRollOut);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.underline = true;
         this._txtField.setTextFormat(_loc2_);
      }
      
      private function onRollOut(param1:MouseEvent) : void
      {
         this._txtSp.removeEventListener(MouseEvent.ROLL_OUT,this.onRollOut);
         this._txtSp.addEventListener(MouseEvent.ROLL_OVER,this.onRollOver);
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.underline = false;
         this._txtField.setTextFormat(_loc2_);
      }
      
      private function onClickSp(param1:MouseEvent) : void
      {
         if(this._callback != null)
         {
            this._callback.apply(null,[this._choiceId]);
         }
      }
      
      public function get textfieldSprite() : Sprite
      {
         return this.choiceSprite;
      }
      
      public function dispose() : void
      {
         this._txtSp.removeEventListener(MouseEvent.ROLL_OVER,this.onRollOver);
         this._txtSp.removeEventListener(MouseEvent.ROLL_OUT,this.onRollOut);
         this._txtSp.removeEventListener(MouseEvent.CLICK,this.onClickSp);
      }
   }
}

