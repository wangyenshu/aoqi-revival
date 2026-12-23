// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.flipscene
{
   import mmo.play.flipscene.helper.flip.FlipHelper;
   import mmo.play.flipscene.helper.player.FlipPlayerGenerator;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.helper.player.IPlayerGenerator;
   
   public class FlipSceneBase extends SceneBase
   {
      
      private var _flipHelper:FlipHelper;
      
      public function FlipSceneBase(param1:int, param2:int)
      {
         super(param1,param2);
      }
      
      public function get flipHelper() : FlipHelper
      {
         return this._flipHelper;
      }
      
      override public function getPlayerGenerator() : IPlayerGenerator
      {
         return new FlipPlayerGenerator();
      }
      
      override protected function onJoinRoom() : void
      {
         super.onJoinRoom();
         this._flipHelper = new FlipHelper();
         this._flipHelper.addLayer(this.backGround);
         this._flipHelper.addLayer(this.foreGround);
         this._flipHelper.addLayer(this.container);
         this.setMapArray();
         this._flipHelper.addLayer(this.getObstruction());
         this._flipHelper.activeFlip();
      }
      
      override protected function onLeaveRoom() : void
      {
         super.onLeaveRoom();
         this._flipHelper.dispose();
      }
   }
}

