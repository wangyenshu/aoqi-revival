// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.petfbscene
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.petfb.IPetFbService;
   import mmo.play.scene.helper.abstractscene.AbstractSceneHelper;
   
   public class PetFBSceneHelper extends AbstractSceneHelper
   {
      
      internal var petfbService:IPetFbService = ServiceContainer.getService(IPetFbService) as IPetFbService;
      
      public function PetFBSceneHelper()
      {
         super();
         this.petfbService.initListeners();
      }
      
      override public function getSceneWidth() : int
      {
         return this.petfbService.fbSceneWidth;
      }
      
      override public function getSceneHeight() : int
      {
         return this.petfbService.fbSceneHeight;
      }
      
      override public function isScrolledMap() : Boolean
      {
         return true;
      }
   }
}

