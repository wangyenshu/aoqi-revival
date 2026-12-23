// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.bigscene.helper.bigabstractscene
{
   import mmo.config.ConfigReader;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.helper.abstractscene.AbstractSceneHelper;
   
   public class BigAbstractSceneHelper extends AbstractSceneHelper
   {
      
      public function BigAbstractSceneHelper()
      {
         super();
      }
      
      override public function getSceneWidth() : int
      {
         var _loc1_:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
         return ConfigReader.instance.getBigScene(_loc1_).width;
      }
      
      override public function getSceneHeight() : int
      {
         var _loc1_:String = SceneManager.getInstance().loadedSceneInfo.sceneName;
         return ConfigReader.instance.getBigScene(_loc1_).height;
      }
      
      override public function isScrolledMap() : Boolean
      {
         return true;
      }
   }
}

