// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips
{
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import mmo.common.utils.tips.commands.ShowEntryTipsCommand;
   
   public class TipsInfoFocusedBattleEntry extends TipsInfoFocused
   {
      
      private var _name:String;
      
      private var _desc:String;
      
      private var _complex:Boolean;
      
      public function TipsInfoFocusedBattleEntry(param1:InteractiveObject, param2:String, param3:String, param4:Boolean)
      {
         super(param1,new Sprite(),0,0);
         this._name = param2;
         this._desc = param3;
         this._complex = param4;
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
      
      public function get complex() : Boolean
      {
         return this._complex;
      }
      
      public function get resNormalClassName() : String
      {
         return "mmo.common.utils.tips.EntryTipsView_Res";
      }
      
      public function get resSmallClassName() : String
      {
         return "mmo.common.utils.tips.EntryTipsView_Small_Res";
      }
      
      public function setTips(param1:InteractiveObject) : void
      {
         _tips = param1;
      }
      
      override public function get showTipsCommand() : Class
      {
         return ShowEntryTipsCommand;
      }
   }
}

