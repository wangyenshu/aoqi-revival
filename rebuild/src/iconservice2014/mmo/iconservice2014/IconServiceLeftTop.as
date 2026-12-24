// REBUILT from the later baseservice/iconservice.swf (decompiled; the 2014 copy is lost), with the
// places of the 2014 HUD: a January 2014 game screenshot (image 98 of
// interactext/spshieldfrog/frogcollectchipgame_res.swf) shows the icon slots, four at the top left
// (x 5, 70, 135, 200) and three at the top right left of the 周刊 book (x 693, 758, 824), 55 wide,
// 65 apart, from y 12.
package mmo.iconservice2014
{
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.events.IEventDispatcher;
   import flash.system.ApplicationDomain;
   import mmo.common.InstanceUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.icon.IconInfo;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.UserTask;
   import mmo.interfaces.task.data.UserTaskState;
   import mmo.loader.layer.LayerManager;
   
   public class IconServiceLeftTop extends IconServiceBase
   {
      
      private static const LEFT_TOP_BG_CLS:String = "mmo.commonhud.left_side_bg_res";
      
      private var _bg:Sprite;
      
      public function IconServiceLeftTop(param1:IEventDispatcher = null)
      {
         super();
      }
      
      override protected function addAllIcon(param1:Array) : void
      {
         var _loc3_:Array = null;
         var _loc2_:ITaskService = ServiceContainer.getService(ITaskService);
         if(_loc2_.isUserTaskFinish(1))
         {
            this.addAllIconBg();
         }
         else
         {
            TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_FINISH,this.onTaskFinish);
         }
         for each(_loc3_ in param1)
         {
            this.addOneRowIcon(_loc3_);
         }
      }
      
      private function onTaskFinish(param1:TaskEvent) : void
      {
         var _loc2_:UserTask = param1.params.t;
         if(_loc2_.taskId == 1 && _loc2_.state == UserTaskState.FINISH)
         {
            TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_FINISH,this.onTaskFinish);
            this.addAllIconBg();
         }
      }
      
      private function addAllIconBg() : void
      {
         return;
      }
      private function unusedLaterBg() : void
      {
         if(this._bg == null && ApplicationDomain.currentDomain.hasDefinition(LEFT_TOP_BG_CLS))
         {
            this._bg = InstanceUtil.getInstance(LEFT_TOP_BG_CLS,ApplicationDomain.currentDomain);
            LayerManager.getBaseControl().addChild(this._bg);
         }
      }
      
      override public function clearAllIcon() : void
      {
         super.clearAllIcon();
         if(this._bg != null && this._bg.parent != null)
         {
            LayerManager.getBaseControl().removeChild(this._bg);
         }
      }
      
      private function addOneRowIcon(param1:Array) : void
      {
         var _loc4_:IconInfo = null;
         var _loc5_:InteractiveObject = null;
         var _loc6_:int = 0;
         var _loc2_:Number = IconServiceConfig.STAGE_GAP_WIDTH;
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = param1[_loc3_] as IconInfo;
            _loc5_ = _loc4_.icon as InteractiveObject;
            _loc6_ = _loc4_.isFixWidthValidate() ? int(_loc4_.fixWidth) : int(IconServiceConfig.ICON_WIDTH);
            _loc5_.x = _loc2_;
            _loc5_.y = IconServiceConfig.STAGE_GAP_HEIGHT + IconServiceConfig.ICON_SPACE * _loc4_.row;
            LayerManager.getBaseControl().addChild(_loc5_);
            TipsManager.getInstance().removeTips(_loc5_);
            this.addTips(_loc5_,_loc4_.tips,45,-5);
            _loc2_ += _loc6_ + IconServiceConfig.ICON_GAP_WIDTH;
            _loc3_++;
         }
      }
   }
}

