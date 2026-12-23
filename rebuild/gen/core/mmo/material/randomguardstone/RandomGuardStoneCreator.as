// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.randomguardstone
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class RandomGuardStoneCreator extends ViewCreatorBase
   {
      
      public function RandomGuardStoneCreator()
      {
         super(MaterialTypes.RANDOM_GUARD_STONE);
         this.viewPrefix = "mmo.randomguardstone.view";
         this.viewUrl = "randomguardstone/view";
      }
   }
}

