// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.clothes
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class ClothesViewCreator extends ViewCreatorBase
   {
      
      public function ClothesViewCreator()
      {
         super(MaterialTypes.CLOTHES);
         this.viewPrefix = "axxxxxx0_A";
         this.viewUrl = "skinicon/axxxxxx";
      }
      
      override public function getClassName(param1:int) : String
      {
         return viewPrefix.replace("xxxxxx",this.getReplaceString(param1));
      }
      
      override public function getFileName(param1:int) : String
      {
         return viewUrl.replace("xxxxxx",this.getReplaceString(param1));
      }
      
      private function getReplaceString(param1:int) : String
      {
         var _loc2_:String = param1.toString();
         var _loc3_:int = 6 - _loc2_.length;
         var _loc4_:String = "";
         var _loc5_:* = 0;
         while(_loc5_ < _loc3_)
         {
            _loc4_ += "0";
            _loc5_++;
         }
         return _loc4_ + _loc2_;
      }
   }
}

