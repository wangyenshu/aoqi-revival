// REVIVAL: the scene scripts of 2014 that extend NewActivityBase (interactext/kingsword, wuyuetian,
// twopetback …, listed in the 2014 iconfig) were IInteract through their base: the 2014 base's init
// started the activity and told that it had, its dispose ended it. The live base is no IInteract,
// and the later copies of some scripts (interactext/landgift, activity20140613/aoqisafe) declare an
// init of their own on it, which a base with an init would make an illegal override (Error #1053).
// So the base stays as it is and the scene script service hands such a script to it through this
// stand-in (wrap). A script of the login's list (<f>) is not opened at once (revivalFirstExt):
// their later copies open their panels when started (the purchase promotions of 2016 would all pop
// up at every login).
// A script whose 2014 copy stood in its scene as a thing to click, and whose surviving later copy
// opens its panel as soon as it is started (SCENE_THINGS: 传奇真龙 of 商业街, a copy of 2016), gets
// that thing put in its scene (its own picture of 2014, `et_res`) and is started on a click.
package mmo.revival
{
   import flash.display.DisplayObjectContainer;
   import flash.events.EventDispatcher;
   import flash.utils.getDefinitionByName;
   import flash.utils.getQualifiedClassName;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interact.IInteract;
   import mmo.interfaces.interact.InteractEvent;
   import mmo.interfaces.newactivity.NewActivityBase;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.loader.scheduler.ResScheduler;

   public class ActivityInteract extends EventDispatcher implements IInteract
   {
      /** script class → [picture file, its class, x, y, tip]: the thing that starts it. */
      private static const SCENE_THINGS:Object = {
         "mmo.interact.ext.legenddragon::LegendDragon": ["interactext/legenddragon/et_res", "mmo.legenddragon.SceneExtObject_res", 820, 330, "传奇真龙"]
      };

      /** Set by the scene script service for a script of the login's list: it is not opened at once. */
      public var revivalFirstExt:Boolean = false;

      private var _act:NewActivityBase;

      private var _thing:Array;

      private var _placed:IDispose;

      private var _gone:Boolean = false;

      public function ActivityInteract(act:NewActivityBase, thing:Array = null)
      {
         super();
         this._act = act;
         this._thing = thing;
      }

      /** The script as an IInteract: itself when it is one, else its stand-in when it is an activity. */
      public static function wrap(script:*) : IInteract
      {
         if(script is IInteract)
         {
            return script as IInteract;
         }
         if(script is NewActivityBase)
         {
            return new ActivityInteract(script as NewActivityBase, SCENE_THINGS[getQualifiedClassName(script)] as Array);
         }
         return null;
      }

      public function get activity() : NewActivityBase
      {
         return this._act;
      }

      public function init() : void
      {
         if(this._thing != null)
         {
            this.placeThing();
         }
         else if(!this.revivalFirstExt)
         {
            this._act.initActivity();
         }
         this.dispatchEvent(new InteractEvent(InteractEvent.INITED, null));
      }

      private function placeThing() : void
      {
         var self:ActivityInteract = this;
         var spec:Array = this._thing;
         ResScheduler.getResource(spec[0], function(obj:*):void
         {
            if(self._gone)
            {
               return;
            }
            try
            {
               var manager:Object = getDefinitionByName("mmo.play.scene.SceneManager");
               var scene:Object = manager.getInstance().loadedSceneInfo.scene;
               var helper:ITaskHelper = ServiceContainer.getService(ITaskHelper) as ITaskHelper;
               self._placed = helper.addSceneObject(scene.container as DisplayObjectContainer, obj, Number(spec[2]), Number(spec[3]), function():void
               {
                  self._act.initActivity();
               }, String(spec[4]));
            }
            catch(e:Error)
            {
               Trace.log("the scene thing " + spec[0] + ": " + e.message);
            }
         }, spec[1]);
      }

      public function dispose() : void
      {
         this._gone = true;
         if(this._placed != null)
         {
            this._placed.dispose();
            this._placed = null;
         }
         this._act.disposeActivity();
      }
   }
}
