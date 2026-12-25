// The newbie quest's tip panels that survive: tasktips/tasktips0 (of 2014: 林林奇, "到道具店，找林林奇，
// 去买精灵球吧！", its GO to itemshopcopy) and tasktips/tasktips1 (a copy of May 2015 of the quest's
// tips of before its 2016 rewrite: TaskTips1 格兰特 to the 战术教室, TaskTips2 乐飞 "买到精灵球了吧！来
// 精灵中心，学习捕捉精灵吧！", TaskTips3 乐乐 to the 精灵医院). Each is shown as the quest service
// shows tips (a modal dialog); its GO button (btnGo…) takes the player to the scene given here, as a
// scene of one's own (loadTempScene, as TaskTipsHandler.loadFbHandler does): TaskTips3's button names
// the 精灵医院 of 2015 (hospital), the 2012 quest healed in its copy (hospitalcopy, where the 2014
// configuration puts 乐乐 and the 魔术之泉 as the walkthrough's picture shows them).
package mmo.revival.newbie2012
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;

   public class Tips2012
   {
      public function Tips2012()
      {
         super();
      }

      /** Shows class `cls` of tip file `file`; its GO button loads `scene`, then calls `then`. */
      public static function show(file:String, cls:String, scene:String, then:Function = null) : void
      {
         ResScheduler.getTempResource(file, function(panel:MovieClip, domain:ApplicationDomain):void
         {
            if(panel == null)
            {
               go(scene, then);
               return;
            }
            ModalDialogManager.getInstance().addModalDialog(panel);
            var pointer:Pointer2012 = null;
            for(var i:int = 0; i < panel.numChildren; i++)
            {
               var c:DisplayObject = panel.getChildAt(i);
               if(c != null && c.name.indexOf("btnGo") == 0)
               {
                  pointer = new Pointer2012("点击", "GO", "", true).pointAt(c);
               }
            }
            panel.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
            {
               var t:DisplayObject = e.target as DisplayObject;
               if(t == null || t.name.indexOf("btnGo") != 0)
               {
                  return;
               }
               if(pointer != null)
               {
                  pointer.remove();
               }
               ModalDialogManager.getInstance().removeModalDialog(panel);
               go(scene, then);
            });
         }, cls);
      }

      private static function go(scene:String, then:Function) : void
      {
         var here:String = SceneManager.getInstance().loadedSceneInfo != null ? SceneManager.getInstance().loadedSceneInfo.sceneName : "";
         if(here != scene)
         {
            SceneManager.getInstance().loadTempScene(scene, scene);
         }
         if(then != null)
         {
            then();
         }
      }
   }
}
