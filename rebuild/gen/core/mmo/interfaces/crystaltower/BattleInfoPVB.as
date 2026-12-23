// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.crystaltower
{
   public class BattleInfoPVB extends BattleInfo
   {
      
      public var attackerName:String;
      
      public var defenseTowerId:int;
      
      public function BattleInfoPVB(param1:int, param2:String, param3:int)
      {
         super(param1);
         this.attackerName = param2;
         this.defenseTowerId = param3;
      }
   }
}

