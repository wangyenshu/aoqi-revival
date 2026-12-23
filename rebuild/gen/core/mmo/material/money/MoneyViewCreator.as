// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.money
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class MoneyViewCreator extends ViewCreatorBase
   {
      
      public function MoneyViewCreator()
      {
         super(MaterialTypes.MONEY);
         this.viewPrefix = "mmo.money.view";
         this.viewUrl = "money/view";
      }
   }
}

