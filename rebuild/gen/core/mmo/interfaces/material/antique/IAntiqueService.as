// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.antique
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IAntiqueService extends IMaterialService
   {
      
      function getAntiqueById(param1:int) : Antique;
      
      function getMyAntiqueById(param1:int) : UserAntique;
      
      function getMyAntiqueQuantityById(param1:int) : int;
   }
}

