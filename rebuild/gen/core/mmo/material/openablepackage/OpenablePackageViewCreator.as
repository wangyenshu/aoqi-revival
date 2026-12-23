// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.openablepackage
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class OpenablePackageViewCreator extends ViewCreatorBase
   {
      
      public function OpenablePackageViewCreator()
      {
         super(MaterialTypes.TYPE_OPENABLE_PACK);
         this.viewPrefix = "mmo.openablepackage.view";
         this.viewUrl = "openablepackage/view/view";
      }
   }
}

