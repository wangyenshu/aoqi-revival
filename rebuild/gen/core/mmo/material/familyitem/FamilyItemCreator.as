// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.familyitem
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class FamilyItemCreator extends ViewCreatorBase
   {
      
      public function FamilyItemCreator()
      {
         super(MaterialTypes.TYPE_STARGOD);
         this.viewPrefix = "mmo.familyitem.view";
         this.viewUrl = "familyitemicon/view";
      }
   }
}

