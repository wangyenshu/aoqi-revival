// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.achievetarget
{
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.aoqiguide.AoqiGuideData;
   import mmo.aoqiguide.event.NewAoqiGuideEvent;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.user.UserInfo;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.antiaddiction.IAntiAddiction;
   import mmo.interfaces.aoqiguide.IAoqiGuideService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.UserTask;
   import mmo.loader.scheduler.ResScheduler;
   
   public class AchieveTarget_Normal implements IAchieveTarget
   {
      
      private var taskId:int;
      
      private var fightPower:int;
      
      private var nextFightPower:int;
      
      private var highFightPower:int;
      
      private var taskService:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
      
      private var taskHelper:ITaskHelper = ServiceContainer.getService(ITaskHelper) as ITaskHelper;
      
      private var antiAddiction:IAntiAddiction = ServiceContainer.getService(IAntiAddiction) as IAntiAddiction;
      
      public function AchieveTarget_Normal()
      {
         super();
      }
      
      public function achieveTarget(param1:int, param2:int, param3:int) : void
      {
         this.highFightPower = AoqiGuideData.instance.maxPower;
         if(this.antiAddiction.getAvailableTime() <= 0)
         {
            NewDialog.showFailMessage("你已经很疲劳啦，明天再来领奖励吧！");
            return;
         }
         this.taskId = param1;
         this.fightPower = param2;
         this.nextFightPower = param3;
         if(this.highFightPower < this.fightPower)
         {
            NewDialog.showFailMessage("战斗力不足！");
            return;
         }
         if(this.antiAddiction.isOverHalfTime())
         {
            NewDialogWithCallback.showComfirmDialog("主人你已经很疲惫了，现在领取奖励只能领到一半哦！",this.getBonus);
         }
         else
         {
            this.getBonus();
         }
      }
      
      private function getBonus() : void
      {
         if(this.taskService.isUserTaskFinish(this.taskId))
         {
            NewDialog.showFailMessage("奖励已领取!");
         }
         else
         {
            ProgressFullSprite.show();
            TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_FINISH,this.onTaskFinish);
            this.taskService.finishTask(this.taskId + "_1");
         }
      }
      
      private function onTaskFinish(param1:TaskEvent) : void
      {
         var _loc2_:UserTask = param1.params.t;
         if(_loc2_.taskId == this.taskId)
         {
            AoqiGuideData.instance.refreshCurrentDefineId();
            ProgressFullSprite.close();
            TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_FINISH,this.onTaskFinish);
            this.taskHelper.showBonusByTaskKey(this.taskId + "_1",this.showNextPanel);
         }
      }
      
      private function showNextPanel() : void
      {
         if(this.taskId == 308 && Boolean(this.taskService.isUserTaskDoingKey("440_1")))
         {
            this.taskService.finishTask("440_1");
         }
         ResScheduler.getResource("aoqiguide/aoqiguidepowerbonus_res",function(param1:Sprite):*
         {
            var _loc2_:TextField = param1.getChildByName("txtName") as TextField;
            var _loc3_:TextField = param1.getChildByName("txtFightPower") as TextField;
            var _loc4_:TextField = param1.getChildByName("txtNextFightPower") as TextField;
            var _loc5_:TextField = param1.getChildByName("txtContext") as TextField;
            _loc2_.text = UserInfo.nickName;
            _loc3_.text = fightPower.toString();
            if(nextFightPower == -1)
            {
               _loc4_.visible = false;
               _loc5_.text = "的目标！战斗力提升要不断地努力的哦！继续加油吧！";
            }
            else
            {
               _loc4_.text = nextFightPower.toString();
            }
            NewDialogWithCallback.showCustomDialog(param1,refreshMainPanel,refreshMainPanel);
         },"mmo.aoqiguide.PowerBonusFinishPanel_res");
      }
      
      private function refreshMainPanel() : void
      {
         var _loc1_:IAoqiGuideService = ServiceContainer.getService(IAoqiGuideService) as IAoqiGuideService;
         _loc1_.dispatchEvent(new NewAoqiGuideEvent(NewAoqiGuideEvent.REFRESH_MAIN_PANEL,null));
      }
   }
}

