// REBUILT: the 2014 activity HUD service (commonhud/commonhud.swf of 2014 is lost; the live one
// of 2026 does not load: its menus extend FairyGUI's classes). The 2014 HUD's activities each had a
// folder under commonhud/hudres/<key>/ (these survive): <key>_icon.swf (class mmo.commonhud.<key>_icon,
// the HUD icon), <key>_panel.swf (mmo.commonhud.<key>_panel, the panel the icon opens) and
// extpanel<n>.swf (mmo.commonhud.<key>.extpanel<n>, opened by the panel's btnPanel_<key>_<n>). The
// 2014 interface (as compiled into the 2014 activity modules, e.g.
// newactivityext/newact20140822/yingfightgame) is showHudPanel, getHudIcon, refreshHud,
// enableHudTips and showHudExpPanel: the HUD kept its own list of activities. That list is lost;
// shown are the newest four whose icon and panel both survive as of the configuration of
// 2014-09-29 (HUD_KEYS), in the 2014 top-left icon slots (IconServiceLeftTop of
// baseservice/iconservice2014). The panels' buttons work as the 2014 panels' did: btnArrow_<key>
// (a guide arrow to the activity, bconfig <i>), btnNewAct_<name> (opens an activity), btnCEvent,
// btnService, btnPanel_<key>_<n>, btnHud_<key> (another HUD panel) and btnClose.
package mmo.commonhudv2
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import mmo.common.loader.LoadResUtil;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.commonhud.ICommonHud;
   import mmo.interfaces.commonhud.ICommonHudData;
   import mmo.interfaces.icon.IIconService;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.UserTask;
   import mmo.interfaces.task.data.UserTaskState;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;

   public class CommonHud extends EventDispatcher implements ICommonHud
   {
      /** The HUD activities shown, newest first (the dates of their files on the CDN): 英雄空皇
       *  (icon 2014-09-25, panel 09-29), dadizhuzai (09-18, 09-25), mozuncome (09-11, 09-18),
       *  monthcarnival (09-04, 09-11). */
      public static const HUD_KEYS:Array = ["yingxiongkonghuang", "dadizhuzai", "mozuncome", "monthcarnival"];

      private static const ICON_SERVICE:String = "IconServiceLeftTop";

      private var _icons:Object = {};

      private var _started:Boolean = false;

      public function CommonHud()
      {
         super();
      }

      public function init() : void
      {
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_RENDER, this.onSceneRender);
         dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited, {}));
      }

      private function onSceneRender(e:SceneManagerEvent) : void
      {
         if(this._started)
         {
            return;
         }
         // as the 2014 HUD icons: after the first newbie quest
         var tasks:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
         if(tasks != null && !tasks.isUserTaskFinish(1))
         {
            TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_FINISH, this.onTaskFinish);
            return;
         }
         this.start();
      }

      private function onTaskFinish(e:TaskEvent) : void
      {
         var t:UserTask = e.params.t;
         if(t != null && t.taskId == 1 && t.state == UserTaskState.FINISH)
         {
            TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_FINISH, this.onTaskFinish);
            this.start();
         }
      }

      private function start() : void
      {
         if(this._started)
         {
            return;
         }
         this._started = true;
         SceneManager.getInstance().removeEventListener(SceneManagerEvent.SCENE_RENDER, this.onSceneRender);
         var i:int = 0;
         while(i < HUD_KEYS.length)
         {
            this.loadIcon(HUD_KEYS[i], HUD_KEYS.length - i);
            i++;
         }
      }

      private function loadIcon(key:String, priority:int) : void
      {
         var self:CommonHud = this;
         LoadResUtil.downloadTempResNoLockHelper("commonhud/hudres/" + key + "/" + key + "_icon", "mmo.commonhud." + key + "_icon", function(icon:*):void
         {
            if(icon == null)
            {
               return;
            }
            self.addIcon(key, icon as MovieClip, priority);
         });
      }

      private function addIcon(key:String, icon:MovieClip, priority:int) : void
      {
         if(icon == null || this._icons[key] != null)
         {
            return;
         }
         this._icons[key] = icon;
         icon.buttonMode = true;
         icon.mouseChildren = false;
         icon.addEventListener(MouseEvent.CLICK, function(e:MouseEvent):void
         {
            showHudPanel(key);
         });
         ServiceContainer.instance.tryGetService(ICON_SERVICE, function(svc:*, p:Object = null):void
         {
            var icons:IIconService = svc as IIconService;
            if(icons != null && icons.getIconByKey(key) == null)
            {
               icons.insert(key, icon, priority, "", 0);
            }
         });
      }

      public function showHudPanel(param1:String) : void
      {
         new HudPanel(this, param1, param1 + "_panel", "mmo.commonhud." + param1 + "_panel").show();
      }

      /** btnPanel_<key>_<n> of a HUD panel. */
      public function showExtPanel(key:String, n:int) : void
      {
         new HudPanel(this, key, "extpanel" + n, "mmo.commonhud." + key + ".extpanel" + n).show();
      }

      public function getHudIcon(param1:String) : MovieClip
      {
         return this._icons[param1] as MovieClip;
      }

      public function refreshHud(param1:String) : void
      {
      }

      public function enableHudTips(param1:String, param2:String, param3:Boolean) : void
      {
         this.setHudIconTips(param1, param3 ? param2 : "", true);
      }

      public function showHudExpPanel(param1:String, param2:int, param3:int = -1) : void
      {
         this.showHudPanel(param1);
      }

      public function addHudIcon(param1:String, param2:Boolean = false, param3:MovieClip = null, param4:Boolean = false, param5:Object = null) : void
      {
         if(param3 != null)
         {
            this.addIcon(param1, param3, 0);
         }
         else
         {
            this.loadIcon(param1, 0);
         }
      }

      public function deleteHudIcon(param1:String) : void
      {
         delete this._icons[param1];
         var icons:IIconService = ServiceContainer.getService(ICON_SERVICE) as IIconService;
         if(icons != null)
         {
            icons.remove(param1);
         }
      }

      public function setHudIconTips(param1:String, param2:String, param3:Boolean = true) : void
      {
         var icons:IIconService = ServiceContainer.getService(ICON_SERVICE) as IIconService;
         if(icons != null && this._icons[param1] != null)
         {
            icons.resetTips(param1, param2);
         }
      }

      public function checkHudValidToAppear(param1:String) : Boolean
      {
         return HUD_KEYS.indexOf(param1) >= 0;
      }

      public function hasConfig(param1:String) : Boolean
      {
         return HUD_KEYS.indexOf(param1) >= 0;
      }

      public function getHudData(param1:String) : ICommonHudData
      {
         return null;
      }

      public function showMenuBoardByName(param1:String) : void
      {
      }

      public function hideMenuBoardByName(param1:String) : void
      {
      }

      public function lightHudIcon(param1:String, param2:Boolean = true, param3:* = true) : void
      {
      }

      public function setYellowShine(param1:MovieClip, param2:Boolean = true) : void
      {
      }

      public function setHudMenuVisible(param1:String, param2:Boolean) : void
      {
      }

      public function setHudCD(param1:String, param2:Number, param3:Function = null, param4:int = 0) : void
      {
      }

      public function setHudAnything(param1:String, param2:*, param3:Number = NaN, param4:Number = NaN) : void
      {
      }

      public function setHudRaceId(param1:String, param2:int) : void
      {
      }
   }
}
