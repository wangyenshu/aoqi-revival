// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.flower
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class FlowerViewCreator extends ViewCreatorBase
   {
      
      public function FlowerViewCreator()
      {
         super(MaterialTypes.FLOWER_ITEM);
         this.viewPrefix = "mmo.flower.view";
         this.viewUrl = "flowerview/view";
      }
   }
}

