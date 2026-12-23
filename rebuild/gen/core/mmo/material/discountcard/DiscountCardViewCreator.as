// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.discountcard
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class DiscountCardViewCreator extends ViewCreatorBase
   {
      
      public function DiscountCardViewCreator()
      {
         super(MaterialTypes.DISCOUNT_CARD);
         this.viewPrefix = "mmo.discountcard.view";
         this.viewUrl = "discountcard/view";
      }
   }
}

