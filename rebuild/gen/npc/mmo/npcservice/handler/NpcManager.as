// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.handler
{
   import flash.display.MovieClip;
   import flash.geom.Point;
   import flash.system.ApplicationDomain;
   import mmo.common.GlobalVariable;
   import mmo.common.OrderedObject;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.npc.INpcService;
   import mmo.interfaces.npc.NpcGenerateInfo;
   import mmo.interfaces.npc.NpcGenerateType;
   import mmo.interfaces.npc.NpcServiceEvent;
   import mmo.interfaces.task.ITaskService;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.npcservice.barrage.TaskBarrageManager;
   import mmo.npcservice.barrage.event.BarrageEvent;
   import mmo.npcservice.barrage.event.BarrageEventDispatcher;
   import mmo.npcservice.config.NpcConfigLoader;
   import mmo.npcservice.data.ActionHandler;
   import mmo.npcservice.npc.Npc;
   import mmo.npcservice.npc.NpcViewLoader;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class NpcManager
   {
      
      private static var _instance:NpcManager;
      
      private var _scenename:String;
      
      private var _callback:Function;
      
      private var _thisObj:*;
      
      private var npcHashMap:HashMap;
      
      private var npcCount:int;
      
      private var domain:ApplicationDomain;
      
      private var spMap:HashMap;
      
      private var taskTalkSceneName:String = "";
      
      private var _taskStarterTalkMap:Object;
      
      private var _taskTalkMap:Object;
      
      private var taskservice:ITaskService;
      
      private var _addMenuObj:Object;
      
      public function NpcManager(param1:ForceSingletonClass)
      {
         super();
         this.taskservice = ServiceContainer.getService(ITaskService) as ITaskService;
         SceneManager.getInstance().addEventListener(SceneManagerEvent.UNLOAD_SCENE,this.onUnloadScene);
         this._addMenuObj = {};
         TaskBarrageManager.instance.init();
      }
      
      public static function get instance() : NpcManager
      {
         if(_instance == null)
         {
            _instance = new NpcManager(new ForceSingletonClass());
         }
         return _instance;
      }
      
      public function getAllNpcGenerateInfoByScene(param1:String) : Array
      {
         var _loc4_:NpcGenerateInfo = null;
         var _loc2_:HashMap = NpcConfigLoader.instance.sceneNpcMap[param1];
         var _loc3_:Array = [];
         if(_loc2_ == null)
         {
            return _loc3_;
         }
         for each(_loc4_ in _loc2_.getValues())
         {
            _loc3_.push(_loc4_);
         }
         return _loc3_;
      }
      
      public function generateNpc(param1:String, param2:Function, param3:*) : void
      {
         this._scenename = param1;
         this._callback = param2;
         this._thisObj = param3;
         this.initData();
         this.getCurrentSceneNpc();
      }
      
      private function initData() : void
      {
         this.spMap = new HashMap();
         var _loc1_:Object = NpcConfigLoader.instance.sceneNpcMap;
         this.npcHashMap = _loc1_[this._scenename];
         if(this.npcHashMap == null)
         {
            return;
         }
         this.npcCount = this.npcHashMap.length;
         this.domain = new ApplicationDomain(ApplicationDomain.currentDomain);
      }
      
      private function getCurrentSceneNpc() : void
      {
         if(this.npcHashMap == null)
         {
            this.generated();
            return;
         }
         this.downloadNpc();
      }
      
      private function downloadNpc() : void
      {
         var _loc1_:NpcGenerateInfo = null;
         for each(_loc1_ in this.npcHashMap.getValues())
         {
            if(_loc1_.type == NpcGenerateType.TASK && this.checkOOisEmpty(this.getCurStarterTalk(_loc1_.id)) && this.checkOOisEmpty(this.getCurTaskTalk(_loc1_.id)))
            {
               --this.npcCount;
               if(this.npcCount <= 0)
               {
                  this.domain = null;
                  this.generated();
               }
            }
            else
            {
               NpcViewLoader.instance.loadNpcView(_loc1_.id,_loc1_.viewId,this.domain,this.onNpcLoaded,this);
            }
         }
      }
      
      private function onNpcLoaded(param1:int, param2:MovieClip) : void
      {
         --this.npcCount;
         var _loc3_:Npc = new Npc(param2,param1,this._scenename);
         this.spMap.add(param1,_loc3_);
         var _loc4_:NpcGenerateInfo = NpcGenerateInfo(this.npcHashMap.getValue(param1));
         if(_loc4_ == null)
         {
            return;
         }
         if(_loc4_.type == NpcGenerateType.SCENE)
         {
            this.addNpcToScene(_loc3_);
         }
         if(this.npcCount <= 0)
         {
            this.domain = null;
            this.generated();
         }
      }
      
      public function addNpcId(param1:int, param2:int = 1, param3:Number = Infinity, param4:Number = Infinity, param5:int = 0, param6:int = 0) : void
      {
         var npcinfo:NpcGenerateInfo;
         var oldNpc:Npc = null;
         var npcId:int = param1;
         var viewId:int = param2;
         var x:Number = param3;
         var y:Number = param4;
         var nameIndex:int = param5;
         var iconType:int = param6;
         if(this.spMap.getValue(npcId) != null)
         {
            oldNpc = this.spMap.getValue(npcId);
            this.addNpcToScene(oldNpc,x,y);
            if(oldNpc.viewId != viewId)
            {
               this.changeNpcView(npcId,viewId);
            }
            if(oldNpc.nameIndex != nameIndex)
            {
               oldNpc.changeName(nameIndex);
            }
            if(oldNpc != null && iconType != 0)
            {
               oldNpc.addIconByType(iconType);
            }
            return;
         }
         this.domain = new ApplicationDomain(ApplicationDomain.currentDomain);
         npcinfo = NpcGenerateInfo(this.npcHashMap.getValue(npcId));
         NpcViewLoader.instance.loadNpcView(npcinfo.id,viewId <= 0 ? int(npcinfo.viewId) : viewId,this.domain,function(param1:int, param2:MovieClip):void
         {
            var _loc3_:Npc = new Npc(param2,param1,_scenename,nameIndex);
            spMap.add(param1,_loc3_);
            if(_loc3_ != null && iconType != 0)
            {
               _loc3_.addIconByType(iconType);
            }
            domain = null;
            if(npcHashMap == null || npcHashMap.getValue(param1) == null)
            {
               return;
            }
            addNpcToScene(spMap.getValue(npcId),x,y);
         },this);
      }
      
      public function removeNpcid(param1:int) : void
      {
         this.removeNpcFromScene(this.spMap.getValue(param1));
      }
      
      private function addNpcToScene(param1:Npc, param2:Number = Infinity, param3:Number = Infinity) : void
      {
         NpcAdder.instance.addNpc(param1,param2,param3);
         var _loc4_:INpcService = ServiceContainer.getService(INpcService) as INpcService;
         _loc4_.dispatchEvent(new NpcServiceEvent(NpcServiceEvent.ON_TASK_NPC_ADD,{"npcId":param1.id}));
      }
      
      private function removeNpcFromScene(param1:Npc) : void
      {
         param1.visible = false;
      }
      
      private function generated() : void
      {
         this._callback.apply(this._thisObj);
      }
      
      public function get currnetSceneNpc() : HashMap
      {
         return this.npcHashMap;
      }
      
      public function showTalkPanel(param1:int, param2:String, param3:String) : void
      {
         var _loc4_:Object = this._taskTalkMap[param1];
         var _loc5_:String = param1.toString() + "#" + param2 + "#" + param3;
         if(_loc4_[_loc5_] != null)
         {
            BarrageEventDispatcher.instance.dispatchEvent(new BarrageEvent(BarrageEvent.BEFORE_DIALOG_START,{"key":_loc5_}));
            TalkPanelShowPre.instance.showTalk(_loc4_[_loc5_],param1);
         }
      }
      
      public function addTaskTalk(param1:String, param2:XML) : void
      {
         ActionHandler.instance.handleXml(param2);
         if(param1 != this.taskTalkSceneName)
         {
            this._taskTalkMap = {};
            this._taskStarterTalkMap = {};
            this.taskTalkSceneName = param1;
         }
         TaskTalkCombiner.combineTaskTalk(param2,this._taskTalkMap,this._taskStarterTalkMap);
      }
      
      public function getCurStarterTalk(param1:int) : OrderedObject
      {
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc2_:OrderedObject = new OrderedObject();
         if(this._taskStarterTalkMap == null || this._taskStarterTalkMap[param1] == null)
         {
            return _loc2_;
         }
         var _loc3_:Object = this._taskStarterTalkMap[param1];
         for(_loc4_ in _loc3_)
         {
            _loc5_ = _loc4_.split("#");
            _loc6_ = String(_loc5_[1]).split("_");
            _loc7_ = parseInt(_loc6_[0]);
            _loc8_ = this.getReplayTaskDataByKey(_loc7_,"replayTaskStep");
            if(Boolean(this.taskservice.isTaskCanStart(_loc7_)) && _loc4_ == param1.toString() + "#" + _loc7_.toString() + "_0#" + this._scenename || this.checkIsReplayTask(_loc7_,0) && _loc8_ == 0)
            {
               _loc2_[_loc4_] = _loc3_[_loc4_];
            }
         }
         return _loc2_;
      }
      
      private function checkIsReplayTask(param1:int, param2:int) : Boolean
      {
         var _loc3_:int = this.getReplayTaskDataByKey(param1,"curStepId");
         if(_loc3_ == param2 && Boolean(this.taskservice.isUserTaskFinish(param1)))
         {
            return true;
         }
         return false;
      }
      
      private function getReplayTaskDataByKey(param1:int, param2:String) : *
      {
         var _loc3_:Object = GlobalVariable.instance.getVar("task_replay_" + param1);
         if(_loc3_ == null)
         {
            return null;
         }
         return _loc3_[param2];
      }
      
      public function getNpcById(param1:int) : Npc
      {
         return this.spMap.getValue(param1);
      }
      
      public function getCurTaskTalk(param1:int) : OrderedObject
      {
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:Array = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc2_:OrderedObject = new OrderedObject();
         if(this._taskTalkMap == null || this._taskTalkMap[param1] == null)
         {
            return _loc2_;
         }
         var _loc3_:Object = this._taskTalkMap[param1];
         for(_loc4_ in _loc3_)
         {
            _loc5_ = _loc4_.split("#");
            _loc6_ = String(_loc5_[1]).split("_");
            _loc7_ = parseInt(_loc6_[0]);
            _loc8_ = parseInt(_loc6_[1]);
            if((Boolean(this.taskservice.isUserTaskDoingKey(_loc5_[1])) || this.checkIsReplayTask(_loc7_,_loc8_)) && _loc4_ == param1.toString() + "#" + _loc5_[1] + "#" + this._scenename)
            {
               _loc2_[_loc4_] = _loc3_[_loc4_];
            }
         }
         return _loc2_;
      }
      
      public function taskNpcTalkMap(param1:int) : Object
      {
         return this._taskTalkMap[param1];
      }
      
      private function onUnloadScene(param1:SceneManagerEvent) : void
      {
         this.spMap.eachValue(this.npcDispose);
         this.spMap.clear();
         this._taskStarterTalkMap = {};
         this._taskTalkMap = {};
         ActionHandler.instance.clear();
      }
      
      public function changeNpcView(param1:int, param2:int, param3:Point = null) : void
      {
         var npcId:int = param1;
         var viewId:int = param2;
         var point:Point = param3;
         var newDomain:ApplicationDomain = new ApplicationDomain(ApplicationDomain.currentDomain);
         NpcViewLoader.instance.loadNpcView(npcId,viewId,newDomain,function(param1:int, param2:MovieClip):void
         {
            newDomain = null;
            var _loc3_:Npc = Npc(spMap.getValue(param1));
            if(_loc3_ == null)
            {
               return;
            }
            _loc3_.changeView(param2);
            if(point != null)
            {
               _loc3_.x = point.x;
               _loc3_.y = point.y;
            }
         },null);
      }
      
      private function npcDispose(param1:Npc) : void
      {
         param1.dispose();
      }
      
      public function addMenu(param1:int, param2:String, param3:Object) : void
      {
         var _loc6_:Object = null;
         if(this._addMenuObj[param1] == null)
         {
            _loc6_ = {};
            this._addMenuObj[param1] = _loc6_;
         }
         var _loc4_:Object = this._addMenuObj[param1];
         _loc4_[param2] = param3;
         var _loc5_:Npc = this.getNpcById(param1);
         if(_loc5_ != null)
         {
            _loc5_.setHeadIcon();
         }
      }
      
      public function removeMenu(param1:int, param2:String) : void
      {
         var _loc6_:String = null;
         var _loc3_:Object = this._addMenuObj[param1];
         if(_loc3_ != null && _loc3_[param2] != null)
         {
            delete _loc3_[param2];
         }
         var _loc4_:int = 0;
         if(_loc3_ != null)
         {
            for(_loc6_ in _loc3_)
            {
               _loc4_++;
            }
            if(_loc4_ == 0)
            {
               delete this._addMenuObj[param1];
            }
         }
         var _loc5_:Npc = this.getNpcById(param1);
         if(_loc5_ != null)
         {
            _loc5_.setHeadIcon();
         }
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
      
      public function getNpcAddedMenu(param1:int) : Object
      {
         return this._addMenuObj[param1];
      }
   }
}

class ForceSingletonClass
{
   
   public function ForceSingletonClass()
   {
      super();
   }
}
