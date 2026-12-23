// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.buddomainitem
{
   import mmo.interfaces.material.IMaterialService;
   
   public interface IBudDomainItemService extends IMaterialService
   {
      
      function getItemById(param1:int) : BudDomainItem;
      
      function getMyItemById(param1:int) : UserBudDomainItem;
   }
}

