// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.masteritem
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class MasterItemCreator extends ViewCreatorBase
   {
      
      public function MasterItemCreator()
      {
         super(MaterialTypes.TYPE_STARGOD);
         this.viewPrefix = "mmo.masteritem.view";
         this.viewUrl = "masteritem/view";
      }
   }
}

