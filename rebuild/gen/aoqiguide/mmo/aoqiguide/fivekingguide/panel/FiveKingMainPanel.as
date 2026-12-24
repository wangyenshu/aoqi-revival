// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.fivekingguide.panel
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.aoqiguide.fivekingguide.FiveKingGuideManager;
   import mmo.aoqiguide.fivekingguide.config.FKGConfig;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.task.ITaskService;
   import mmo.play.dialog.InteractDialogBase;
   import mmo.util.component.tabhost.TabHost;
   import mmo.util.component.tabhost.TabHostEvent;
   
   public class FiveKingMainPanel extends InteractDialogBase
   {
      
      private static const ClsStr:String = "mmo.fivekingguide.mianPanel";
      
      private static const FileUrl:String = "aoqiguide/fivekingguide/fivekingguide_res";
      
      private var _interactHelper:IInteractHelper = ServiceContainer.getService(IInteractHelper) as IInteractHelper;
      
      private var _taskIndex:int;
      
      private var _spFinishs:Array = [];
      
      private var _tabHost:TabHost;
      
      public function FiveKingMainPanel()
      {
         super(FileUrl,ClsStr);
      }
      
      override protected function initClickHelper() : void
      {
         super.initClickHelper();
         _clickHelper.regClickFunc("btnShowTips",this.onShowTips);
         _clickHelper.regClickFunc("btnStartTask",this.startTask);
      }
      
      override protected function initComponent(param1:MovieClip) : void
      {
         var taskService:ITaskService;
         var res:MovieClip = param1;
         super.initComponent(res);
         this._spFinishs = this.getDObjList(res,"spFinish",function(param1:Sprite, param2:int):*
         {
            param1.mouseChildren = false;
            param1.mouseEnabled = false;
         });
         this._tabHost = new TabHost(res["content"],2);
         this._tabHost.addEventListener(TabHostEvent.ON_TAB_CHANGE,this.onChange);
         this._tabHost.setSelected(0);
         taskService = ServiceContainer.getService(ITaskService);
         if(Boolean(taskService.isUserTaskFinish(308)) && Boolean(taskService.isUserTaskDoingKey("440_1")))
         {
            taskService.finishTask("440_1");
         }
      }
      
      private function onShowTips() : void
      {
         new FiveKingDownPanel(true).show();
      }
      
      private function onChange(param1:TabHostEvent) : void
      {
         this._taskIndex = this._tabHost.getSelected();
         this.update();
      }
      
      private function update() : void
      {
         var _loc3_:DisplayObject = null;
         var _loc4_:int = 0;
         var _loc1_:ITaskService = ServiceContainer.getService(ITaskService);
         var _loc2_:int = 0;
         while(_loc2_ < this._spFinishs.length)
         {
            _loc3_ = this._spFinishs[_loc2_];
            _loc4_ = int(FKGConfig.TaskIds[_loc2_]);
            _loc3_.visible = _loc1_.isUserTaskFinish(_loc4_);
            _loc2_++;
         }
         _res["mcBtns"].gotoAndStop(_loc1_.isUserTaskFinish(FKGConfig.TaskIds[this._taskIndex]) ? 2 : 1);
      }
      
      private function startTask() : void
      {
         FiveKingGuideManager.instance.startTask(this._taskIndex);
         close();
      }
      
      protected function getDObjList(param1:Sprite, param2:String, param3:Function = null) : Array
      {
         var _loc6_:DisplayObject = null;
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         while(true)
         {
            _loc6_ = param1.getChildByName(param2 + _loc5_);
            if(!_loc6_)
            {
               break;
            }
            _loc4_.push(_loc6_);
            this.applyFunc(param3,null,[_loc6_,_loc5_]);
            _loc5_++;
         }
         return _loc4_;
      }
      
      protected function applyFunc(param1:Function, param2:* = null, param3:* = null) : void
      {
         if(param1 != null)
         {
            param1.apply(param2,param3);
         }
      }
      
      override public function dispose() : void
      {
         if(this._tabHost != null)
         {
            this._tabHost.removeEventListener(TabHostEvent.ON_TAB_CHANGE,this.onChange);
            this._tabHost = null;
         }
         super.dispose();
      }
   }
}

