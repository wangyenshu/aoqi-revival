// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.data.progression
{
   import mmo.interfaces.pet.battle.IBattlePropertySource;
   
   public interface IPetProgression
   {
      
      function get effective() : Boolean;
      
      function getBattleProperty() : IBattlePropertySource;
      
      function getBattlePower() : int;
      
      function getBattlePowerMax() : int;
   }
}

