// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.moodcard
{
   import flash.utils.getDefinitionByName;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.mood.IMoodCardService;
   import mmo.interfaces.material.mood.MoodCard;
   
   public class MoodCardService extends AbstractMaterialService implements IMoodCardService
   {
      
      public function MoodCardService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initItems();
      }
      
      private function initItems() : void
      {
         var _loc1_:String = "mmo.materialdata.MoodCardData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
         this.onInited();
      }
      
      public function getMoodCardById(param1:int) : MoodCard
      {
         return this.getMaterialById(param1) as MoodCard;
      }
   }
}

