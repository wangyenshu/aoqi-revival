// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.plant
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class PlantViewCreator extends ViewCreatorBase
   {
      
      private static const VIEW_PREFIX:String = "mmo.plant.";
      
      private static const VIEW_URL:String = "plantview/view";
      
      private var viewType:String;
      
      public function PlantViewCreator(param1:String = "view")
      {
         super(MaterialTypes.PLANT);
         this.viewType = param1;
      }
      
      override public function getClassName(param1:int) : String
      {
         return VIEW_PREFIX + this.viewType + param1;
      }
      
      override public function getFileName(param1:int) : String
      {
         return VIEW_URL + param1;
      }
   }
}

