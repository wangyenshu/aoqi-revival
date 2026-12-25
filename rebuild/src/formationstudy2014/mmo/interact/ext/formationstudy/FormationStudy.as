// REBUILT: 阵型学习, the scene script of 战术空间, 大地空间 and 天空空间 (iconfig: interactext/formationstudy).
// The 2014 copy is lost; the CDN keeps the rewrite of June 2016, made when the formations were given
// to every player: its 九宫精灵 (弹弹, 问问, 当当, 绝绝, 双双, 魔魔, 闪闪, 准准) and their formations on
// the ground only hand out the 精灵's egg ("您已拥有…，无需学习"). Here they do what the 2014 code
// around them still expects: a click opens the formation service's 学习/挑战 panel
// (IFormationService.showStudyAndChallengePanel: the quest 学习阵型【…】, the study fight with the
// 九宫精灵's team, then its challenge), the formations on the ground follow their quests' steps
// (as the 2016 copy's onUpdateTask still does), and a won study shows the formation's picture
// (formation/studysuc<id>_res, as the 2016 copy's showStudyMov). The server teaches the formation
// when its quest ends (server/src/game/sfs2014/battle.ts FORMATION_QUESTS).
package mmo.interact.ext.formationstudy
{
   import flash.display.MovieClip;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.interact.IInteract;
   import mmo.interfaces.interact.InteractEvent;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.UserTask;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.play.scene.SceneManager;

   public class FormationStudy extends EventDispatcher implements IInteract
   {
      private var formationService:IFormationService = ServiceContainer.getService(IFormationService) as IFormationService;
      private var taskService:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
      private var taskHelper:ITaskHelper = ServiceContainer.getService(ITaskHelper) as ITaskHelper;
      /** The quests of the eight formations, in the order of the scene's formation1 … formation8. */
      private var taskArray:Array = [7, 8, 9, 98, 288, 291, 421, 578];
      private var petNameArray:Array = ["弹弹", "问问", "当当", "绝绝", "双双", "魔魔", "闪闪", "准准"];
      private var formationNameArray:Array = ["格挡阵", "物攻阵", "物防阵", "超攻阵", "暴击阵", "魔攻阵", "闪避阵", "命中阵"];
      private var movFormationArray:Array = [];
      private var movPetArray:Array = [];

      public function FormationStudy()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InteractEvent(InteractEvent.INITED));
         this.initArray();
         this.initFormation();
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_UPDATE, this.onUpdateTask);
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_TASK_ACTION, this.onTaskAction);
      }

      private function initArray() : void
      {
         var scene:Object = SceneManager.getInstance().loadedSceneInfo.scene;
         for(var i:int = 1; i <= this.petNameArray.length; i++)
         {
            var f:MovieClip = scene.backGround.getChildByName("formation" + i) as MovieClip;
            var p:MovieClip = scene.container.getChildByName("pet" + i) as MovieClip;
            this.movFormationArray.push(f);
            this.movPetArray.push(p);
            if(f != null)
            {
               TipsManager.getInstance().addTips(f, this.formationNameArray[i - 1]);
               f.addEventListener(MouseEvent.CLICK, this.onClickFormation);
               f.buttonMode = true;
            }
            if(p != null)
            {
               TipsManager.getInstance().addTips(p, this.petNameArray[i - 1]);
               p.addEventListener(MouseEvent.CLICK, this.onClickPet);
               p.buttonMode = true;
            }
         }
      }

      /** Each formation on the ground at its quest's step (1 before it is begun), its 精灵 gone once learned. */
      private function initFormation() : void
      {
         for(var i:int = 0; i < this.taskArray.length; i++)
         {
            var f:MovieClip = this.movFormationArray[i] as MovieClip;
            var p:MovieClip = this.movPetArray[i] as MovieClip;
            var step:int = 1;
            try
            {
               if(this.taskService.isUserTaskFinish(this.taskArray[i]))
               {
                  step = 3;
               }
               else if(this.taskService.isUserTaskDoing(this.taskArray[i]))
               {
                  var t:UserTask = this.taskService.getUserTask(this.taskArray[i]);
                  step = t == null ? 1 : Math.max(1, Math.min(3, int(t.curStepId)));
               }
            }
            catch(e:Error)
            {
            }
            if(f != null)
            {
               f.gotoAndStop(step);
            }
            if(p != null)
            {
               p.visible = step < 3;
            }
         }
      }

      private function onClickFormation(e:MouseEvent) : void
      {
         this.open(int(String(e.currentTarget.name).charAt(9)));
      }

      private function onClickPet(e:MouseEvent) : void
      {
         this.open(int(String(e.currentTarget.name).charAt(3)));
      }

      private function open(formationId:int) : void
      {
         if(formationId < 1 || formationId > this.taskArray.length)
         {
            return;
         }
         this.formationService.showStudyAndChallengePanel(formationId);
      }

      private function onUpdateTask(e:TaskEvent) : void
      {
         var t:UserTask = e.params.t;
         var i:int = this.taskArray.indexOf(t.taskId);
         if(i < 0)
         {
            return;
         }
         var step:int = int(t.curStepId);
         if(this.movFormationArray[i] != null)
         {
            MovieClip(this.movFormationArray[i]).gotoAndStop(step);
         }
         if(step == 3 && this.movPetArray[i] != null)
         {
            MovieClip(this.movPetArray[i]).visible = false;
         }
      }

      private function onTaskAction(e:TaskEvent) : void
      {
         var action:String = String(e.params.action);
         if(action.substr(0, 11) == "xmlStudyWin")
         {
            this.showStudyMov(parseInt(action.charAt(11)));
         }
      }

      private function showStudyMov(formationId:int) : void
      {
         if(ApplicationDomain.currentDomain.hasDefinition("mmo.formation.study.StudySuc" + formationId + "_res"))
         {
            this.showMov(formationId);
            return;
         }
         ProgressFullSprite.show();
         ResScheduler.getResource("formation/studysuc" + formationId + "_res", function(... a):void
         {
            ProgressFullSprite.close();
            showMov(formationId);
         });
      }

      private function showMov(formationId:int) : void
      {
         try
         {
            var c:Class = getDefinitionByName("mmo.formation.study.StudySuc" + formationId + "_res") as Class;
            this.taskHelper.playMovie(new c() as MovieClip);
         }
         catch(e:Error)
         {
         }
      }

      public function dispose() : void
      {
         TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_UPDATE, this.onUpdateTask);
         TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_TASK_ACTION, this.onTaskAction);
      }
   }
}
