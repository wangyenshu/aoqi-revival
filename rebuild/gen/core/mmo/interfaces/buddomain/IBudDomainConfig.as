// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buddomain
{
   import mmo.interfaces.IService;
   
   public interface IBudDomainConfig extends IService
   {
      
      function getGrowingPetDefine(param1:int) : BudDomainGrowingPetDefine;
      
      function getMaturePetDefine(param1:int, param2:int) : BudDomainMaturePetDefine;
      
      function getExpandDefine(param1:int) : BudDomainExpandDefine;
      
      function getLevelDefine(param1:int) : BudDomainLevelDefine;
      
      function getAllLevelDefine() : Object;
      
      function getAllExpandDefine() : Object;
      
      function getAllGrowingPetDefine() : Object;
      
      function getAllMaturePetDefine() : Object;
   }
}

