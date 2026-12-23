// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.guardstone
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class GuardStoneViewCreator extends ViewCreatorBase
   {
      
      private static const VIEW_URL_NAME:String = "guardstone/view";
      
      private static const VIEW_CLS_NAME:String = "mmo.guardstone.view";
      
      public function GuardStoneViewCreator()
      {
         super(MaterialTypes.GUARD_STONE);
      }
      
      override public function getFileName(param1:int) : String
      {
         return VIEW_URL_NAME;
      }
      
      override public function getClassName(param1:int) : String
      {
         return VIEW_CLS_NAME;
      }
   }
}

