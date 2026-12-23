// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.antique
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class AntiqueCreator extends ViewCreatorBase
   {
      
      public function AntiqueCreator()
      {
         super(MaterialTypes.ANTIQUE);
         this.viewPrefix = "mmo.antique.view";
         this.viewUrl = "antiqueview/view";
      }
   }
}

