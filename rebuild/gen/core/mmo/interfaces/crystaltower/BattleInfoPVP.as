// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.crystaltower
{
   public class BattleInfoPVP extends BattleInfo
   {
      
      public var attackerName:String;
      
      public var defenderName:String;
      
      public function BattleInfoPVP(param1:int, param2:String, param3:String)
      {
         super(param1);
         this.attackerName = param2;
         this.defenderName = param3;
      }
   }
}

