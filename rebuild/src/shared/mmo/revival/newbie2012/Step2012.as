// REBUILT: the base of the 2012 newbie quest's step scripts (taskext/task0, task1 of this game), in the
// way of the quest scripts of the live game (mmo.taskinitaillerbase.TaskInitaillerBase, which the
// later copies of task0/task1 carried): a step script runs when its scene opens while one of its steps
// is going on; the talks' actions (the talk XML's action="…") call the functions it registers.
package mmo.revival.newbie2012
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.npc.INpcService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.UserTask;
   import mmo.interfaces.task.ext.IResourceInitialler;
   import mmo.play.scene.SceneManager;

   public class Step2012 implements IResourceInitialler
   {
      protected var taskService:ITaskService;
      protected var npcService:INpcService;
      protected var taskHelper:ITaskHelper;
      /** The steps ("quest_step") this script runs for. */
      protected var keys:Array = [];
      /** The scenes it runs in. */
      protected var scenes:Array = [];
      private var actions:Array = [];
      private var waits:Object = {};

      public function Step2012()
      {
         super();
         this.taskService = ServiceContainer.getService(ITaskService) as ITaskService;
         this.npcService = ServiceContainer.getService(INpcService) as INpcService;
         this.taskHelper = ServiceContainer.getService(ITaskHelper) as ITaskHelper;
      }

      final public function init() : void
      {
         var doing:Boolean = false;
         for each(var k:String in this.keys)
         {
            if(this.taskService.isUserTaskDoingKey(k))
            {
               doing = true;
            }
         }
         var scene:String = SceneManager.getInstance().loadedSceneInfo != null ? SceneManager.getInstance().loadedSceneInfo.sceneName : "";
         if(!doing || (this.scenes.length > 0 && this.scenes.indexOf(scene) == -1))
         {
            return;
         }
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_UPDATE, this.onUpdate);
         this.start();
      }

      /** What the script does when it runs. */
      protected function start() : void
      {
      }

      protected function doing(key:String) : Boolean
      {
         return this.taskService.isUserTaskDoingKey(key);
      }

      protected function action(name:String, f:Function) : void
      {
         this.taskHelper.regActionFun(name, f);
         this.actions.push(name);
      }

      protected function talk(key:String) : void
      {
         this.npcService.showNpcPanelByKey(key);
      }

      /** Calls `then` once the quest has moved on to step `key`. */
      protected function whenAt(key:String, then:Function) : void
      {
         if(this.taskService.isUserTaskDoingKey(key))
         {
            then();
            return;
         }
         this.waits[key] = then;
      }

      /** Finishes step `key` (with data `xt`), then calls `then` once the quest is at step `next`. */
      protected function finish(key:String, xt:Array = null, next:String = null, then:Function = null) : void
      {
         if(next != null && then != null)
         {
            this.waits[next] = then;
         }
         this.taskService.finishTask(key, xt);
      }

      private function onUpdate(e:TaskEvent) : void
      {
         var t:UserTask = e.params.t as UserTask;
         if(t == null)
         {
            return;
         }
         var f:Function = this.waits[t.taskStepKey] as Function;
         if(f != null)
         {
            delete this.waits[t.taskStepKey];
            f();
         }
      }

      final public function dispose() : void
      {
         TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_UPDATE, this.onUpdate);
         for each(var a:String in this.actions)
         {
            this.taskHelper.rmActionFun(a);
         }
         this.actions = [];
         this.waits = {};
         this.stop();
      }

      /** What the script takes away when its scene closes. */
      protected function stop() : void
      {
      }
   }
}
