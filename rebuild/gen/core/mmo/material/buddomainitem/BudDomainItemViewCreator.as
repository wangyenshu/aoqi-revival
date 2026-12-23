// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.buddomainitem
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class BudDomainItemViewCreator extends ViewCreatorBase
   {
      
      private static const VIEW_PREFIX:String = "mmo.buddomainitem.view";
      
      private static const VIEW_URL:String = "buddomainitem/view";
      
      public function BudDomainItemViewCreator()
      {
         super(MaterialTypes.BUDDOMAIN_ITEM);
      }
      
      override public function getClassName(param1:int) : String
      {
         return VIEW_PREFIX + param1;
      }
      
      override public function getFileName(param1:int) : String
      {
         return VIEW_URL + param1;
      }
   }
}

