// REVIVAL: the battle's message box. The live battle module (rebuilt from its decompiled copy,
// tools/data/module-patches.json) shows the battle's lines in an fl.controls.TextArea, a Flash
// component no library of the 2014 client (nor of the live one) holds: a text field with the few
// members of TextArea the module uses (no scroll bar: the newest line is kept in view).
package mmo.revival
{
   import flash.text.TextField;
   import flash.text.TextFormat;

   public class BattleTextArea extends TextField
   {
      public function BattleTextArea()
      {
         super();
         this.multiline = true;
         this.wordWrap = true;
         this.selectable = false;
         this.defaultTextFormat = new TextFormat("SimSun", 12, 0xFFFFFF);
      }

      public function get textField() : TextField
      {
         return this;
      }

      public function set editable(param1:Boolean) : void
      {
         this.type = param1 ? "input" : "dynamic";
      }

      public function setStyle(param1:String, param2:*) : void
      {
      }

      public function get verticalScrollPosition() : int
      {
         return this.scrollV;
      }

      public function set verticalScrollPosition(param1:int) : void
      {
         this.scrollV = param1;
      }

      public function get maxVerticalScrollPosition() : int
      {
         return this.maxScrollV;
      }
   }
}
