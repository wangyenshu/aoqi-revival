// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.nnamecard
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class NNameCardCreator extends ViewCreatorBase
   {
      
      public function NNameCardCreator()
      {
         super(MaterialTypes.NICKNAMECARD);
         this.viewPrefix = "mmo.nicknamecard.view";
         this.viewUrl = "nicknamecard/view/nicknamecard";
      }
   }
}

