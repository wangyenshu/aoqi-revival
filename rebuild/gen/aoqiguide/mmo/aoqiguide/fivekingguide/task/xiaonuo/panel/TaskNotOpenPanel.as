// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.fivekingguide.task.xiaonuo.panel
{
   import flash.display.MovieClip;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.aoqiguide.fivekingguide.task.xiaonuo.XiaoNuoManager;
   import mmo.aoqiguide.fivekingguide.task.xiaonuo.config.XiaoNuoTaskConfig;
   import mmo.common.DateUtil;
   import mmo.common.McDigitHelper;
   import mmo.common.dialog.NewDialog;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.task.ITaskService;
   import mmo.play.dialog.InteractDialogBase;
   
   public class TaskNotOpenPanel extends InteractDialogBase
   {
      
      private static const fileUrl:String = "aoqiguide/fivekingguide/xiaonuo/xiaonuo_res";
      
      private static const clsStr:String = "mmo.fivekingguide.xiaonuo.TaskNotOpen";
      
      private var _index:int;
      
      private var _view:MovieClip;
      
      public function TaskNotOpenPanel(param1:int)
      {
         this._index = param1;
         super(fileUrl,clsStr);
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         var _loc3_:int = 0;
         var _loc4_:ITaskService = null;
         var _loc5_:int = 0;
         super.initComponent(param1);
         this._view = _res["view"];
         this._view.gotoAndStop(this._index + 1);
         XiaoNuoManager.instance.regPowerBonus(_res["bonus"]);
         this.initCounter();
         var _loc2_:MovieClip = this._view["mcTaskStepBar"];
         if(_loc2_ != null)
         {
            _loc3_ = 504;
            _loc4_ = ServiceContainer.getService(ITaskService);
            _loc5_ = _loc4_.isUserTaskFinish(_loc3_) ? _loc2_.totalFrames : int(_loc4_.getTaskDoingStep(_loc3_) + 1);
            _loc2_.gotoAndStop(_loc5_);
         }
      }
      
      private function initCounter() : void
      {
         if(this._index == 0)
         {
            return;
         }
         var _loc1_:Date = DateUtil.getServerTime();
         var _loc2_:Number = XiaoNuoTaskConfig.DateLimit[this._index].date - _loc1_.date;
         if(_loc2_ < 0)
         {
            NewDialog.showFailMessage("出错！");
            return;
         }
         var _loc3_:int = Math.ceil(_loc2_ / (24 * 60 * 60 * 1000));
         McDigitHelper.intToMCAuto(_loc2_,this._view["count"],{
            "needZero":false,
            "numByRight":false
         },"n");
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regClickFunc("btnXiaoNuoStory",this.showStory);
         _clickHelper.regClickFunc("btn_ZDL_up",this.onZDLUpClick);
         _clickHelper.regClickFunc("btnSuperPet",this.onSuperPetClick);
      }
      
      private function onZDLUpClick() : void
      {
         new LevelUpGuidePanel(this._index).show();
         close();
      }
      
      private function onSuperPetClick() : void
      {
         AoqiGuideManager.instance.showRecommandStrongestPetPanel();
      }
      
      private function showStory() : void
      {
         XiaoNuoManager.instance.showXiaoNuoStory();
      }
   }
}

