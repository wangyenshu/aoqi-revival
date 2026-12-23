// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.petfbscene
{
   import mmo.play.bigscene.BigSceneBase;
   import mmo.play.scene.helper.abstractscene.IAbstractSceneHelper;
   
   public class PetFBSceneBase extends BigSceneBase
   {
      
      public function PetFBSceneBase(param1:int, param2:int)
      {
         super(param1,param2);
      }
      
      override protected function getAbstractSceneHelper() : IAbstractSceneHelper
      {
         return new PetFBSceneHelper();
      }
   }
}

