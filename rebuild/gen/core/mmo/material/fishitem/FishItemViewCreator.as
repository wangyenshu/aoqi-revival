// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.fishitem
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class FishItemViewCreator extends ViewCreatorBase
   {
      
      private static const VIEW_PREFIX:String = "mmo.fishitem.view";
      
      private static const VIEW_URL:String = "fishitem/view";
      
      public function FishItemViewCreator()
      {
         super(MaterialTypes.FISH_ITEM);
      }
      
      override public function getClassName(param1:int) : String
      {
         return VIEW_PREFIX + param1;
      }
      
      override public function getFileName(param1:int) : String
      {
         return VIEW_URL + param1;
      }
   }
}

