// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.fivekingguide.task.axiu.panel
{
   import flash.display.MovieClip;
   import mmo.aoqiguide.AoqiGuideManager;
   import mmo.aoqiguide.fivekingguide.task.axiu.AXiuManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.task.ITaskService;
   import mmo.play.dialog.InteractDialogBase;
   
   public class TaskNotOpenPanel extends InteractDialogBase
   {
      
      private static const fileUrl:String = "aoqiguide/fivekingguide/axiu/axiu_res";
      
      private static const clsStr:String = "mmo.fivekingguide.axiu.TaskNotOpen";
      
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
         AXiuManager.instance.regPowerBonus(_res["bonus"]);
         var _loc2_:MovieClip = _res["mcTaskStepBar"];
         if(_loc2_ != null)
         {
            _loc3_ = 546;
            _loc4_ = ServiceContainer.getService(ITaskService);
            _loc5_ = _loc4_.isUserTaskFinish(_loc3_) ? _loc2_.totalFrames : int(_loc4_.getTaskDoingStep(_loc3_) + 1);
            _loc2_.gotoAndStop(_loc5_);
         }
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
         AXiuManager.instance.showAXiuStory();
      }
   }
}

