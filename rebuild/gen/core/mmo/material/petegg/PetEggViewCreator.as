// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.petegg
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class PetEggViewCreator extends ViewCreatorBase
   {
      
      public function PetEggViewCreator()
      {
         super(MaterialTypes.PET_EGG);
         this.viewPrefix = "mmo.pet.egg";
         this.viewUrl = "petegg/egg";
      }
   }
}

