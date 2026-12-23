// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.item
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class ItemViewCreator extends ViewCreatorBase
   {
      
      public function ItemViewCreator()
      {
         super(MaterialTypes.ITEM);
         this.viewPrefix = "mmo.item.view";
         this.viewUrl = "item/view";
      }
   }
}

