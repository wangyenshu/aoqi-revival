// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.helper.abstractscene
{
   public class AbstractSceneHelper implements IAbstractSceneHelper
   {
      
      private static var _instance:AbstractSceneHelper;
      
      public function AbstractSceneHelper()
      {
         super();
      }
      
      public static function getInstance() : IAbstractSceneHelper
      {
         if(_instance == null)
         {
            _instance = new AbstractSceneHelper();
         }
         return _instance;
      }
      
      public function getGridSize() : int
      {
         return 8;
      }
      
      public function getSceneWidth() : int
      {
         return 960;
      }
      
      public function getSceneHeight() : int
      {
         return 560;
      }
      
      public function isScrolledMap() : Boolean
      {
         return false;
      }
   }
}

