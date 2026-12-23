// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.pack
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class PackViewCreator extends ViewCreatorBase
   {
      
      public function PackViewCreator()
      {
         super(MaterialTypes.TYPE_PACK);
         this.viewPrefix = "mmo.pack.view";
         this.viewUrl = "packview/view";
      }
   }
}

