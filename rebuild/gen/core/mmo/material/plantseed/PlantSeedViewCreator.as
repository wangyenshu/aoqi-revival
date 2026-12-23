// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.plantseed
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class PlantSeedViewCreator extends ViewCreatorBase
   {
      
      private static const VIEW_PREFIX:String = "mmo.plantseed.view";
      
      private static const VIEW_URL:String = "plantseed/view";
      
      public function PlantSeedViewCreator()
      {
         super(MaterialTypes.PLANT_SEED);
      }
      
      override public function getFileName(param1:int) : String
      {
         return VIEW_URL + param1;
      }
      
      override public function getClassName(param1:int) : String
      {
         return VIEW_PREFIX + param1;
      }
   }
}

