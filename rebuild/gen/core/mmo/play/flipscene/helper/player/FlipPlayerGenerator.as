// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.flipscene.helper.player
{
   import mmo.play.player.sceneplayer.PlayerBase;
   import mmo.play.player.sceneplayer.ScenePlayer;
   import mmo.play.scene.helper.player.DefaultPlayerGenerator;
   import mmo.socketserver.data.User;
   
   public class FlipPlayerGenerator extends DefaultPlayerGenerator
   {
      
      public function FlipPlayerGenerator()
      {
         super();
      }
      
      override public function generatePlayer(param1:String, param2:User, param3:int, param4:int) : PlayerBase
      {
         return super.generatePlayer(param1,param2,param3,param4) as ScenePlayer;
      }
   }
}

