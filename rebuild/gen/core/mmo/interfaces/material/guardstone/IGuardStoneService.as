// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.guardstone
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IGuardStoneService extends IMaterialService
   {
      
      function getGuardStoneById(param1:int) : GuardStone;
      
      function getMyGuardStoneById(param1:int) : UserGuardStone;
      
      function getMyGuardStone() : Array;
   }
}

