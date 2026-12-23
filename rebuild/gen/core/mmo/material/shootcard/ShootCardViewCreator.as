// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.shootcard
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class ShootCardViewCreator extends ViewCreatorBase
   {
      
      public function ShootCardViewCreator()
      {
         super(MaterialTypes.SHOOT_CARD);
         this.viewPrefix = "mmo.shootcard.view";
         this.viewUrl = "shootcard/card";
      }
   }
}

