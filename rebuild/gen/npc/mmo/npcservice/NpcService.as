// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice
{
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import mmo.common.OrderedObject;
   import mmo.common.loader.LoadResUtil;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.npc.INpcService;
   import mmo.interfaces.npc.NpcGenerateInfo;
   import mmo.interfaces.npc.NpcGenerateType;
   import mmo.interfaces.npc.NpcServiceEvent;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.ext.ITaskExtManager;
   import mmo.interfaces.task.ext.TaskExtManagerEvent;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.npcservice.config.NpcConfigLoader;
   import mmo.npcservice.handler.NpcAdder;
   import mmo.npcservice.handler.NpcManager;
   import mmo.npcservice.handler.TalkPanelShowPre;
   import mmo.npcservice.npc.Npc;
   import mmo.npcservice.npc.NpcViewLoader;
   import mmo.play.globalfunctions.optValue;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   import mmo.region.Translator;
   
   public class NpcService extends EventDispatcher implements INpcService
   {
      
      private var _taskService:ITaskService;
      
      private var _taskextmanager:ITaskExtManager;
      
      public function NpcService()
      {
         super();
      }
      
      public function init() : void
      {
         LoadResUtil.loadRes("npc/npcservice_ext","",function(param1:* = null):*
         {
            finishLoadRes();
         },ApplicationDomain.currentDomain);
      }
      
      private function finishLoadRes() : void
      {
         this._taskService = ServiceContainer.getService(ITaskService) as ITaskService;
         this._taskextmanager = ServiceContainer.getService(ITaskExtManager) as ITaskExtManager;
         NpcConfigLoader.instance.addEventListener(NpcConfigLoader.configLoaded,this.onConfigLoaded);
         NpcConfigLoader.instance.init();
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInited);
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_UPDATE,this.onTaskUpdate);
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_ADD,this.onTaskAdd);
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_FINISH,this.onTaskFinish);
         this._taskextmanager.addEventListener(TaskExtManagerEvent.onAllTaskInited,this.afterAllInited);
      }
      
      private function afterAllInited(param1:TaskExtManagerEvent) : void
      {
         this.setNpcShow();
      }
      
      private function onTaskFinish(param1:TaskEvent) : *
      {
         if(optValue(param1.params,"replay",false))
         {
            return;
         }
         this.setNpcShow();
      }
      
      private function onTaskUpdate(param1:TaskEvent) : void
      {
         this.setNpcShow();
      }
      
      private function onTaskAdd(param1:TaskEvent) : void
      {
         this.setNpcShow();
      }
      
      private function onSceneInited(param1:SceneManagerEvent) : void
      {
         this.setNpcShow();
         this.resetNpcStarterTasks();
      }
      
      private function onSameSceneUpdateNpc(param1:TaskEvent) : void
      {
         this.setNpcShow();
      }
      
      private function resetNpcStarterTasks() : void
      {
         this._taskService.showNpcStarterTasks = [];
      }
      
      private function setNpcShow() : void
      {
         var _loc3_:NpcGenerateInfo = null;
         var _loc1_:HashMap = NpcManager.instance.currnetSceneNpc;
         if(_loc1_ == null)
         {
            return;
         }
         var _loc2_:Array = _loc1_.getValues();
         for each(_loc3_ in _loc2_)
         {
            if(_loc3_.type != NpcGenerateType.SCENE)
            {
               if(!this.checkOOisEmpty(NpcManager.instance.getCurStarterTalk(_loc3_.id)) && this.isNeed2ShowStarterTaskNpc(_loc3_.id))
               {
                  NpcManager.instance.addNpcId(_loc3_.id,_loc3_.viewId);
               }
               else if(!this.checkOOisEmpty(NpcManager.instance.getCurTaskTalk(_loc3_.id)))
               {
                  NpcManager.instance.addNpcId(_loc3_.id,_loc3_.viewId);
               }
            }
         }
      }
      
      private function isNeed2ShowStarterTaskNpc(param1:int) : Boolean
      {
         var _loc5_:String = null;
         var _loc6_:Array = null;
         var _loc7_:Array = null;
         var _loc8_:int = 0;
         var _loc2_:OrderedObject = NpcManager.instance.getCurStarterTalk(param1);
         var _loc3_:Array = this._taskService.showNpcStarterTasks;
         var _loc4_:Boolean = false;
         for(_loc5_ in _loc2_)
         {
            _loc6_ = _loc5_.split("#");
            _loc7_ = String(_loc6_[1]).split("_");
            _loc8_ = parseInt(_loc7_[0]);
            if(_loc3_.indexOf(_loc8_) != -1)
            {
               _loc4_ = true;
               break;
            }
         }
         return _loc4_;
      }
      
      private function checkOOisEmpty(param1:OrderedObject) : Boolean
      {
         var _loc2_:String = null;
         var _loc3_:int = 0;
         var _loc4_:* = param1;
         for(_loc2_ in _loc4_)
         {
            return false;
         }
         return true;
      }
      
      private function onConfigLoaded(param1:Event) : void
      {
         NpcConfigLoader.instance.removeEventListener(NpcConfigLoader.configLoaded,this.onConfigLoaded);
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
      }
      
      public function initNpc() : void
      {
         NpcManager.instance.generateNpc(SceneManager.getInstance().loadedSceneInfo.sceneName,this.onNpcInited,this);
      }
      
      private function onNpcInited() : void
      {
         this.dispatchEvent(new NpcServiceEvent(NpcServiceEvent.onInitedNpc));
      }
      
      public function showNpcPanel(param1:int, param2:String, param3:String) : void
      {
         NpcManager.instance.showTalkPanel(param1,param2,param3);
      }
      
      public function showNpcPanelFreelyByXml(param1:XML, param2:int, param3:int = 1, param4:Boolean = false, param5:int = 0, param6:Boolean = false) : void
      {
         param1 = XML("<s><dialog>" + param1.toXMLString() + "</dialog></s>");
         TalkPanelShowPre.instance.showTalk(param1,param2,param3,param4,param5,param6);
      }
      
      public function removeNpcFromScene(param1:int) : void
      {
         if(NpcManager.instance.getNpcById(param1) == null)
         {
            return;
         }
         if(this.getNpcView(param1) != null)
         {
            this.getNpcView(param1).visible = false;
         }
      }
      
      public function showNpc(param1:int) : void
      {
         if(NpcManager.instance.getNpcById(param1) == null)
         {
            return;
         }
         var _loc2_:DisplayObject = this.getNpcView(param1);
         if(_loc2_ == null)
         {
            return;
         }
         _loc2_.visible = true;
      }
      
      public function addNpcToScene(param1:int, param2:int = -1, param3:Number = Infinity, param4:Number = Infinity, param5:int = 0, param6:int = 0) : void
      {
         var _loc7_:NpcGenerateInfo = NpcManager.instance.currnetSceneNpc.getValue(param1);
         if(_loc7_ == null)
         {
            return;
         }
         param2 = param2 == -1 ? int(_loc7_.viewId) : param2;
         NpcManager.instance.addNpcId(param1,param2,param3,param4,param5,param6);
      }
      
      public function getNpcView(param1:int) : DisplayObject
      {
         return NpcAdder.instance.getNpc("npc" + param1);
      }
      
      public function changeNpcView(param1:int, param2:int, param3:Point = null) : void
      {
         if(this.getNpcView(param1) == null)
         {
            return;
         }
         NpcManager.instance.changeNpcView(param1,param2,param3);
      }
      
      public function addNpcInteraction(param1:int, param2:String, param3:String, param4:int = 1, param5:Boolean = true) : void
      {
         NpcManager.instance.addMenu(param1,param2,{
            "action":param3,
            "type":param4,
            "sqm":param5
         });
      }
      
      public function removeNpcInteraction(param1:int, param2:String) : void
      {
         NpcManager.instance.removeMenu(param1,param2);
      }
      
      public function showNpcPanelByKey(param1:String) : void
      {
         var _loc2_:Array = param1.split("#");
         NpcManager.instance.showTalkPanel(parseInt(_loc2_[0]),_loc2_[1],_loc2_[2]);
      }
      
      public function addTaskTalk(param1:String, param2:XML) : void
      {
         NpcManager.instance.addTaskTalk(param1,param2);
      }
      
      public function getNpcNameById(param1:int) : String
      {
         return Translator.translate(NpcConfigLoader.instance.npcMap[param1]);
      }
      
      public function getNpcSprite(param1:int) : DisplayObject
      {
         if(this.getNpcView(param1) == null)
         {
            return null;
         }
         var _loc2_:Npc = this.getNpcView(param1) as Npc;
         return _loc2_.view;
      }
      
      public function loadNpcIcon(param1:int, param2:int, param3:ApplicationDomain, param4:Function, param5:*) : void
      {
         NpcViewLoader.instance.loadNpcIcon(param1,param2,param3,param4,param5);
      }
      
      public function loadNpcSceneView(param1:int, param2:int, param3:ApplicationDomain, param4:Function, param5:*) : void
      {
         NpcViewLoader.instance.loadNpcView(param1,param2,param3,param4,param5);
      }
      
      public function getAllNpcGenerateInfoByScene(param1:String) : Array
      {
         return NpcManager.instance.getAllNpcGenerateInfoByScene(param1);
      }
      
      public function getNpcGenerateInfo(param1:int) : NpcGenerateInfo
      {
         return NpcManager.instance.currnetSceneNpc.getValue(param1);
      }
   }
}

