// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.petexppool
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class PetExpViewCreator extends ViewCreatorBase
   {
      
      private static const VIEW_PREFIX:String = "mmo.exp.view";
      
      private static const VIEW_URL:String = "petexppool/view";
      
      private var viewType:String;
      
      public function PetExpViewCreator()
      {
         super(MaterialTypes.TYPE_EXP);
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

