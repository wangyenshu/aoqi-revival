// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.factory
{
   import mmo.interfaces.battle.data.BattleResult;
   import mmo.interfaces.battle.entity.IBattle;
   
   public interface IBattleFactory
   {
      
      function buildBattle(param1:BattleResult) : IBattle;
   }
}

