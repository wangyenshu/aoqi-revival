// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.command.loadfb
{
   import mmo.play.scene.SceneInfo;
   import mmo.play.scene.command.loadscene.DownloadSceneCommand;
   
   public class DownloadFBCommand extends DownloadSceneCommand
   {
      
      private var userName:String;
      
      public function DownloadFBCommand()
      {
         super();
      }
      
      override protected function getSceneDesc(param1:String) : void
      {
         var _loc2_:SceneInfo = this._content["SceneInfo"] as SceneInfo;
         this.onGetSceneDesc("正在进入" + _loc2_.sceneDesc + "……");
      }
   }
}

