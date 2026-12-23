// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.fish
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class FishViewCreator extends ViewCreatorBase
   {
      
      private static const VIEW_PREFIX:String = "mmo.fish.view";
      
      private static const VIEW_URL:String = "fish/view";
      
      public function FishViewCreator()
      {
         super(MaterialTypes.FISH);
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

