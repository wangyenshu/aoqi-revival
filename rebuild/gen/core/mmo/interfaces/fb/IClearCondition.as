// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.fb
{
   public interface IClearCondition
   {
      
      function handleFbEvent(param1:Object) : Boolean;
      
      function get isClear() : Boolean;
      
      function handleResetPet() : void;
      
      function get isKillAll() : Boolean;
      
      function hasPet(param1:int) : Boolean;
   }
}

