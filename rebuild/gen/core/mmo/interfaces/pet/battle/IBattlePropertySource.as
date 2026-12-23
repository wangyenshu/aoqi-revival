// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.battle
{
   public interface IBattlePropertySource
   {
      
      function getValue(param1:PetBattlePropertyType, param2:Boolean = false) : Number;
      
      function addInto(param1:PetBattlePropertyType, param2:Number) : void;
      
      function doEach(param1:Function) : void;
   }
}

