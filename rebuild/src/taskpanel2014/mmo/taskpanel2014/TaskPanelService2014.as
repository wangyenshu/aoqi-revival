// REBUILT: ITaskPanelService, the 2014 quest panel 奥奇任务. Its whole panel survives in
// taskpanel/taskpanel_res.swf (a copy of 09 Jan 2014): the art (TaskPanelMainPanel, the headers
// 本周热点 and 冒险推荐, the quest rows, the page arrows) and its code (the model, the group list,
// the page setter), which opens itself when it is made. Only the 2014 service is lost: it loaded
// that file and put the panel up as a modal dialog. The CDN's taskpanel/taskpanel is the later
// panel of 奥奇故事 (sorted by places), and defines the same class names, so it is no longer loaded.
// The scroll bar skins it asks for (Tp_Scroll*) are in library/interfaces (rebuild/src/uiskin).
//
// The two groups: the 2014 code fills both from the same lists (本周热点: the quests that can be
// begun and those under way; 冒险推荐: the same and those finished this week), so the second only
// repeats the first. A picture of the panel of November 2012 (aoqi.100bt.com/gonglue/48971.html)
// shows them apart: 本周热点 held the week's two new quests, 冒险推荐 the others. RECONSTRUCTED so:
// 本周热点 is the week's quests of the quest list (TaskDefines' <hotTask>, each at the quest of its
// series that can be done, as the later panel picks them), 冒险推荐 the 2014 code's list without them.
package mmo.taskpanel2014
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.geom.Rectangle;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import flash.utils.getQualifiedClassName;
   import flash.utils.setTimeout;
   import mmo.common.DateUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.task.ITaskPanelService;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.data.TaskStarter;
   import mmo.interfaces.task.data.TaskStarterState;
   import mmo.interfaces.task.data.TaskStarterType;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.revival.Trace;

   public class TaskPanelService2014 extends EventDispatcher implements ITaskPanelService
   {
      private static const PANEL_FILE:String = "taskpanel/taskpanel_res";

      private static const PANEL_CLASS:String = "mmo.taskpanel.view.TaskPanelMainPanel";

      private static const STAGE_W:int = 960;

      private static const STAGE_H:int = 560;

      private static const LIST_CLASS:String = "mmo.taskpanel.view::TaskGroupList";

      private static const ITEM_CLASS:String = "mmo.taskpanel.view.grouplistitem::TaskPanelItem";

      private var _loading:Boolean = false;

      private var _waiting:Array = [];

      public function TaskPanelService2014()
      {
         super();
      }

      public function init() : void
      {
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      public function showPanel(param1:int = 0, param2:String = "") : void
      {
         this.open(0);
      }

      public function showPanelWithTaskId(param1:int) : void
      {
         this.open(param1);
      }

      private function open(taskId:int) : void
      {
         if(ApplicationDomain.currentDomain.hasDefinition(PANEL_CLASS))
         {
            this.makePanel(taskId);
            return;
         }
         this._waiting.push(taskId);
         if(this._loading)
         {
            return;
         }
         this._loading = true;
         ProgressFullSprite.show();
         var self:TaskPanelService2014 = this;
         ResScheduler.getResource(PANEL_FILE, function(content:*):void
         {
            ProgressFullSprite.close();
            self._loading = false;
            var list:Array = self._waiting;
            self._waiting = [];
            if(list.length > 0)
            {
               self.makePanel(int(list[list.length - 1]));
            }
         }, PANEL_CLASS, function(e:*):void
         {
            ProgressFullSprite.close();
            self._loading = false;
            self._waiting = [];
            Trace.log("奥奇任务: " + PANEL_FILE + " could not be loaded");
         }, null, 6, false, ApplicationDomain.currentDomain);
      }

      private function makePanel(taskId:int) : void
      {
         var panel:DisplayObject;
         try
         {
            var cls:Class = ApplicationDomain.currentDomain.getDefinition(PANEL_CLASS) as Class;
            panel = new cls() as DisplayObject;
         }
         catch(e:Error)
         {
            Trace.log("奥奇任务: the 2014 panel: " + e.message);
            return;
         }
         // centred by its frame, not by its bounds: the list of quests inside reaches far below
         // the frame (it scrolls), and the dialog manager's centring would put the panel above
         // the stage
         var frame:Rectangle = frameOf(panel as DisplayObjectContainer);
         try
         {
            this.fillGroups(panel as DisplayObjectContainer);
         }
         catch(e:Error)
         {
            Trace.log("奥奇任务: the groups: " + e.message);
         }
         ModalDialogManager.getInstance().addModalDialog(panel, -1, 0, true, int((STAGE_W - frame.width) / 2 - frame.x), int((STAGE_H - frame.height) / 2 - frame.y));
         if(taskId > 0)
         {
            // the rows are made when the list lays itself out
            var self:TaskPanelService2014 = this;
            setTimeout(function():void
            {
               self.choose(panel as DisplayObjectContainer, taskId);
            }, 100);
         }
      }

      private function fillGroups(panel:DisplayObjectContainer) : void
      {
         var list:Object = findByClass(panel, LIST_CLASS);
         var groupData:Class = ApplicationDomain.currentDomain.getDefinition("mmo.ui.grouplist.GroupData") as Class;
         var defines:Class = ApplicationDomain.currentDomain.getDefinition("mmo.taskdefines.TaskDefines") as Class;
         if(list == null || groupData == null || defines == null)
         {
            return;
         }
         var tasks:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
         var hot:Array = [];
         var hotIds:Array = String(new XML(defines["config"]).hotTask).split(",");
         for each(var h:String in hotIds)
         {
            if(int(h) > 0)
            {
               doableOf(tasks, int(h), hot, 0);
            }
         }
         var fresh:Array = [];
         var doing:Array = [];
         var done:Array = [];
         var starters:Object = tasks.getTaskStarters();
         for each(var st:TaskStarter in starters)
         {
            var id:int = int(st.taskId);
            if(st.startType == TaskStarterType.DAILY_TASK || st.state == TaskStarterState.OFFLINE || st.chapter == 0 || hot.indexOf(id) != -1)
            {
               continue;
            }
            if(!tasks.isUserTaskDoing(id) && tasks.isTaskCanStart(id))
            {
               fresh.push(st);
            }
            else if(tasks.isUserTaskDoing(id))
            {
               doing.push(st);
            }
            else if(tasks.isUserTaskFinish(id) && finishedThisWeek(tasks.getUserTask(id).finishTime))
            {
               done.push(st);
            }
         }
         var g0:Object = new groupData({"Hid":0, "isClickable":true});
         var k:int = 0;
         for each(var hid:int in hot)
         {
            var hs:TaskStarter = tasks.getTaskStarter(hid);
            if(hs != null)
            {
               g0.addItem({"starter":hs, "idx":k++});
            }
         }
         var g1:Object = new groupData({"Hid":1, "isClickable":true});
         k = 0;
         for each(var one:TaskStarter in fresh.concat(doing, done))
         {
            g1.addItem({"starter":one, "idx":k++});
         }
         list.groups = [g0, g1];
         list.expand(0);
      }

      // The quest of a series that can be done now: the quest itself when it can be begun or is
      // under way, else (not finished) the quests before it (as the later panel's 本周热点).
      private static function doableOf(tasks:ITaskService, id:int, out:Array, depth:int) : void
      {
         if(depth > 40)
         {
            return;
         }
         if(tasks.isUserTaskDoing(id) || tasks.isTaskCanStart(id))
         {
            if(out.indexOf(id) == -1)
            {
               out.push(id);
            }
            return;
         }
         if(tasks.isUserTaskFinish(id))
         {
            return;
         }
         var st:TaskStarter = tasks.getTaskStarter(id);
         if(st == null)
         {
            return;
         }
         for each(var pre:int in st.preTaskids)
         {
            doableOf(tasks, pre, out, depth + 1);
         }
      }

      // The 2014 model's test: finished since the week began (its weeks begin on Fridays).
      private static function finishedThisWeek(when:Number) : Boolean
      {
         var now:Date = new Date(DateUtil.getServerTimeInMS());
         var date:Date = new Date(when);
         var delta:Number = new Date(now.getFullYear(), now.getMonth(), now.getDate()).valueOf() - new Date(date.getFullYear(), date.getMonth(), date.getDate()).valueOf();
         var days:int = int(delta / 24 / 60 / 60 / 1000);
         return days <= (now.dayUTC - 5) % 7;
      }

      private static function findByClass(c:DisplayObjectContainer, cls:String) : Object
      {
         if(c == null)
         {
            return null;
         }
         for(var i:int = 0; i < c.numChildren; i++)
         {
            var d:DisplayObject = c.getChildAt(i);
            if(getQualifiedClassName(d) == cls)
            {
               return d;
            }
            if(d is DisplayObjectContainer)
            {
               var r:Object = findByClass(d as DisplayObjectContainer, cls);
               if(r != null)
               {
                  return r;
               }
            }
         }
         return null;
      }

      // The bounds of the panel's own picture (its first child, the frame), in the panel.
      private static function frameOf(panel:DisplayObjectContainer) : Rectangle
      {
         if(panel != null && panel.numChildren > 0)
         {
            var r:Rectangle = panel.getChildAt(0).getBounds(panel);
            if(r.width > 100 && r.height > 100)
            {
               return r;
            }
         }
         return new Rectangle(0, 0, 781, 551);
      }

      // Selects a quest's row, as a click on it does (2014's service only opened the panel; the
      // later interface also asks for a given quest).
      private function choose(root:DisplayObjectContainer, taskId:int) : void
      {
         var row:DisplayObject = findRow(root, taskId);
         if(row != null)
         {
            row.dispatchEvent(new MouseEvent(MouseEvent.CLICK));
         }
      }

      private static function findRow(c:DisplayObjectContainer, taskId:int) : DisplayObject
      {
         if(c == null)
         {
            return null;
         }
         for(var i:int = 0; i < c.numChildren; i++)
         {
            var d:DisplayObject = c.getChildAt(i);
            if(getQualifiedClassName(d) == ITEM_CLASS)
            {
               try
               {
                  if(int(Object(d).data.starter.taskId) == taskId)
                  {
                     return d;
                  }
               }
               catch(e:Error)
               {
               }
            }
            else if(d is DisplayObjectContainer)
            {
               var r:DisplayObject = findRow(d as DisplayObjectContainer, taskId);
               if(r != null)
               {
                  return r;
               }
            }
         }
         return null;
      }
   }
}
