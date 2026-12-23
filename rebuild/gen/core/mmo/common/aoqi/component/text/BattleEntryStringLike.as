// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.text
{
   import mmo.interfaces.battleconfig.entry.IBattleEntry;
   
   internal class BattleEntryStringLike implements IBattleEntry
   {
      
      private var _name:String;
      
      private var _desc:String;
      
      public function BattleEntryStringLike(param1:String)
      {
         super();
         if(param1.indexOf(":") > 0)
         {
            this._name = param1.split(":")[0];
            this._desc = param1.split(":")[1];
         }
         else
         {
            this._name = param1;
            this._desc = "";
         }
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
   }
}

