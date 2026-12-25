// REVIVAL: the 魔术之泉 of the 精灵医院's copy (hospitalcopy, the newbie quest's hospital: the 2014
// configuration runs the magic spring's script there, interactext/magicspring). The script is a copy
// of 2017, whose button (ClickObject, added to the scene's foreground where it is drawn) lies over the
// spring of the later 精灵医院; the copy of the scene keeps the older room, with the spring in the
// middle (the 2012 walkthrough's picture: "点击进行 补血" over it), so the button lay over a shelf and the
// spring took no click. In that scene the button is moved onto the spring. play/BootLoader installs it.
package mmo.revival
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.events.Event;
   import flash.geom.Rectangle;
   import flash.utils.getQualifiedClassName;
   import mmo.loader.LoaderContainer;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;

   public class MagicSpring2014
   {
      /** The middle of hospitalcopy's spring (its orb and basin), in the scene's coordinates. */
      private static const SPRING_X:Number = 490;
      private static const SPRING_Y:Number = 250;

      private static var installed:Boolean = false;

      public function MagicSpring2014()
      {
         super();
      }

      public static function install() : void
      {
         if(installed)
         {
            return;
         }
         installed = true;
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED, onScene);
      }

      private static function onScene(e:SceneManagerEvent) : void
      {
         try
         {
            if(SceneManager.getInstance().loadedSceneInfo.sceneName != "hospitalcopy")
            {
               return;
            }
            var layer:DisplayObjectContainer = SceneManager.getInstance().loadedSceneInfo.scene.foreGround as DisplayObjectContainer;
         }
         catch(err:Error)
         {
            return;
         }
         // the scene's scripts start after it opens: the button comes a little later
         var tries:int = 0;
         var stage:* = LoaderContainer.instance.stage;
         var look:Function = function(ev:Event):void
         {
            tries++;
            for(var i:int = 0; layer != null && i < layer.numChildren; i++)
            {
               var c:DisplayObject = layer.getChildAt(i);
               if(c != null && getQualifiedClassName(c).indexOf("magicspring") != -1 && c.name != "revivalSpringMoved")
               {
                  var b:Rectangle = c.getBounds(layer);
                  if(b.width > 0)
                  {
                     c.x += SPRING_X - (b.x + b.width / 2);
                     c.y += SPRING_Y - (b.y + b.height / 2);
                     c.name = "revivalSpringMoved";
                     stage.removeEventListener(Event.ENTER_FRAME, look);
                     return;
                  }
               }
            }
            if(tries > 500 || layer == null || layer.stage == null)
            {
               stage.removeEventListener(Event.ENTER_FRAME, look);
            }
         };
         stage.addEventListener(Event.ENTER_FRAME, look);
      }
   }
}
