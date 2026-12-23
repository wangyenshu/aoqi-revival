// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.fossil
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class FossilCreator extends ViewCreatorBase
   {
      
      public function FossilCreator()
      {
         super(MaterialTypes.FOSSIL);
         this.viewPrefix = "mmo.fossil.view";
         this.viewUrl = "fossil/view";
      }
   }
}

