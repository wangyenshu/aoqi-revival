// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.fossil
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IFossilService extends IMaterialService
   {
      
      function getFossilById(param1:int) : Fossil;
      
      function getMyFossilById(param1:int) : UserFossil;
      
      function getMyFossilQuantityById(param1:int) : int;
   }
}

