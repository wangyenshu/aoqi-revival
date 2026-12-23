// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.text
{
   public interface IAQInteractiveBattleTextWrap
   {
      
      function setHighlight(param1:String) : IAQInteractiveBattleTextWrap;
      
      function setTexts(param1:Array) : IAQInteractiveBattleTextWrap;
      
      function setText(param1:String) : IAQInteractiveBattleTextWrap;
      
      function addRemovingWords(param1:String) : IAQInteractiveBattleTextWrap;
      
      function setExtraEntries(param1:Array) : IAQInteractiveBattleTextWrap;
      
      function setExtraEntriesConfigArr(param1:Array) : IAQInteractiveBattleTextWrap;
      
      function render(param1:Boolean = true) : IAQInteractiveBattleTextWrap;
      
      function drawEntries() : void;
   }
}

