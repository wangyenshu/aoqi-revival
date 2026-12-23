// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.bigscene
{
   import mmo.play.bigscene.helper.bigabstractscene.BigAbstractSceneHelper;
   import mmo.play.player.PlayerManager;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.helper.abstractscene.IAbstractSceneHelper;
   
   public class BigSceneBase extends SceneBase
   {
      
      public function BigSceneBase(param1:int, param2:int, param3:int = 0, param4:int = 0, param5:Array = null)
      {
         super(param1,param2,param3,param4,param5);
      }
      
      override protected function getAbstractSceneHelper() : IAbstractSceneHelper
      {
         return new BigAbstractSceneHelper();
      }
      
      override protected function onJoinRoom() : void
      {
         super.onJoinRoom();
         this.setFocusedObject(PlayerManager.getInstance().myPlayer);
      }
   }
}

