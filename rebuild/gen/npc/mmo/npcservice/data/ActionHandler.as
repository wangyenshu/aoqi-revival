// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.data
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import mmo.common.ProgressFullSprite;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.npc.INpcService;
   import mmo.interfaces.task.ITaskHelper;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.data.TaskDefine;
   import mmo.loader.common.datastructures.HashMap;
   import mmo.loader.domain.ApplicationDomainGetter;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.npcservice.barrage.event.BarrageEvent;
   import mmo.npcservice.barrage.event.BarrageEventDispatcher;
   import mmo.play.player.PlayerManager;
   import mmo.play.scene.SceneManager;
   import mmo.play.scene.SceneManagerEvent;
   
   public class ActionHandler
   {
      
      public static const Talk:String = "talk";
      
      public static const Movie:String = "movie";
      
      public static const Comic:String = "comic";
      
      public static const Action:String = "action";
      
      public static const TaskKey:String = "taskKey";
      
      public static const StarterId:String = "starterId";
      
      public static const SceneInit:String = "sceneinit";
      
      public static const TaskUpdate:String = "taskupdate";
      
      public static const TaskCanStart:String = "taskcanstart";
      
      public static const TaskTips:String = "taskTips";
      
      public static const AddNpc:String = "addNpc";
      
      public static const RemoveNpc:String = "removeNpc";
      
      public static const TaskFinish:String = "taskFinish";
      
      public static const LoadScene:String = "loadScene";
      
      public static const Voice:String = "voice";
      
      public static const VoiceStop:String = "voicestop";
      
      public static const instance:ActionHandler = new ActionHandler();
      
      private var movieHm:HashMap = new HashMap();
      
      private var comicHm:HashMap = new HashMap();
      
      private var taskKeyHm:HashMap = new HashMap();
      
      private var taskHelper:ITaskHelper = ServiceContainer.getService(ITaskHelper) as ITaskHelper;
      
      private var taskService:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
      
      private var npcService:INpcService = ServiceContainer.getService(INpcService) as INpcService;
      
      private var sceneInitFuns:Array = [];
      
      private var voiceClsPrefix:String = null;
      
      private var voiceFilePrefix:String = null;
      
      private var soundChannelQueue:Vector.<SoundChannel> = new Vector.<SoundChannel>();
      
      private var soundDomain:ApplicationDomain = null;
      
      private var soundSet:Dictionary = new Dictionary();
      
      public function ActionHandler()
      {
         super();
         SceneManager.getInstance().addEventListener(SceneManagerEvent.SCENE_INITED,this.onSceneInit);
         SceneManager.getInstance().addEventListener(SceneManagerEvent.DISPOSED_SCENE,this.onSceneDispose);
      }
      
      private function onSceneDispose(param1:SceneManagerEvent) : void
      {
         this.sceneInitFuns = [];
      }
      
      private function onSceneInit(param1:SceneManagerEvent) : void
      {
         var _loc2_:SceneInitItem = null;
         while(this.sceneInitFuns.length > 0)
         {
            _loc2_ = this.sceneInitFuns.pop();
            this.callBack(_loc2_.doingStr);
         }
      }
      
      public function handleXml(param1:XML) : void
      {
         var _loc3_:ResItem = null;
         var _loc4_:XML = null;
         var _loc5_:XMLList = null;
         var _loc6_:XML = null;
         var _loc7_:XMLList = null;
         var _loc8_:XML = null;
         var _loc9_:XMLList = null;
         var _loc10_:XML = null;
         var _loc11_:String = null;
         var _loc12_:SceneInitItem = null;
         var _loc13_:TaskUpdateItem = null;
         var _loc14_:TaskUpdateItem = null;
         var _loc15_:TaskFinishItem = null;
         var _loc16_:TaskCanStartItem = null;
         var _loc2_:XMLList = param1.movie.s;
         for each(_loc4_ in _loc2_)
         {
            _loc3_ = new ResItem(_loc4_);
            this.movieHm.add(_loc3_.key,_loc3_);
         }
         _loc5_ = param1.comic.s;
         for each(_loc6_ in _loc5_)
         {
            _loc3_ = new ResItem(_loc6_);
            this.comicHm.add(_loc3_.key,_loc3_);
         }
         _loc7_ = param1.taskTips.s;
         for each(_loc8_ in _loc7_)
         {
            _loc3_ = new ResItem(_loc8_);
            this.taskService.addTaskTips(_loc3_.key,_loc3_.filePath,_loc3_.clsName);
         }
         _loc9_ = param1.listener.s;
         for each(_loc10_ in _loc9_)
         {
            _loc11_ = _loc10_.@listen;
            switch(_loc11_)
            {
               case SceneInit:
                  _loc12_ = new SceneInitItem(_loc10_);
                  if(Boolean(this.taskService.isUserTaskDoingKey(_loc12_.doTaskKey)) && SceneManager.getInstance().loadedSceneInfo.sceneName == _loc12_.sceneName)
                  {
                     this.addInitFun(_loc12_);
                  }
                  break;
               case TaskUpdate:
                  _loc13_ = new TaskUpdateItem(_loc10_);
                  this.addTaskFun(_loc13_);
                  break;
               case Action:
                  _loc14_ = new TaskUpdateItem(_loc10_);
                  this.addActionFun(_loc14_);
                  break;
               case TaskFinish:
                  _loc15_ = new TaskFinishItem(_loc10_);
                  this.addTaskFinish(_loc15_);
                  break;
               case TaskCanStart:
                  _loc16_ = new TaskCanStartItem(_loc10_);
                  if(Boolean(this.taskService.isTaskCanStart(_loc16_.doTaskId)) && SceneManager.getInstance().loadedSceneInfo.sceneName == _loc16_.sceneName)
                  {
                     this.addTaskCanStartInitFun(_loc16_);
                  }
            }
         }
         if(param1.voice != null && param1.voice.length() != 0)
         {
            this.voiceClsPrefix = param1.voice[0].@clsPrefix;
            this.voiceFilePrefix = param1.voice[0].@filePrefix;
         }
      }
      
      private function addInitFun(param1:SceneInitItem) : void
      {
         this.sceneInitFuns.push(param1);
      }
      
      private function addTaskFun(param1:TaskUpdateItem) : void
      {
         var updateTaskItem:TaskUpdateItem = param1;
         this.taskHelper.regTaskUpdateFun(updateTaskItem.key,function():void
         {
            callBack(updateTaskItem.doingStr);
         });
      }
      
      private function addActionFun(param1:TaskUpdateItem) : void
      {
         var actionItem:TaskUpdateItem = param1;
         this.taskHelper.regActionFun(actionItem.key,function():void
         {
            callBack(actionItem.doingStr);
         });
      }
      
      private function addTaskFinish(param1:TaskFinishItem) : void
      {
         var finishItem:TaskFinishItem = param1;
         this.taskHelper.regTaskFinishFun(int(finishItem.taskId),function():void
         {
            callBack(finishItem.doingStr);
         });
      }
      
      private function addTaskCanStartInitFun(param1:TaskCanStartItem) : void
      {
         var taskcanstartItem:TaskCanStartItem = param1;
         this.taskHelper.sceneInitFun(function():void
         {
            callBack(taskcanstartItem.doingStr);
         });
      }
      
      public function getEndComicTaskKey(param1:String) : String
      {
         var _loc6_:Array = null;
         var _loc2_:ResItem = this.comicHm.getValue(param1);
         if(_loc2_ == null)
         {
            return null;
         }
         var _loc3_:String = _loc2_.afterStr;
         if(_loc3_ == null)
         {
            return null;
         }
         if(_loc3_.indexOf("taskKey") == -1)
         {
            return null;
         }
         var _loc4_:Array = _loc3_.split("|");
         var _loc5_:* = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc6_ = String(_loc4_[_loc5_]).split("@");
            if(_loc6_[0] == "taskKey")
            {
               if(this.checkIsLastStep(_loc6_[1]))
               {
                  return _loc6_[1];
               }
               return null;
            }
            _loc5_++;
         }
         return null;
      }
      
      private function checkIsLastStep(param1:String) : Boolean
      {
         var _loc2_:TaskDefine = this.taskService.getTaskDefine(param1);
         if(_loc2_ == null)
         {
            return false;
         }
         return _loc2_.isEndStep == 1;
      }
      
      public function doAction(param1:String, param2:String) : void
      {
         var resItem:ResItem = null;
         var strs:Array = null;
         var cls:String = null;
         var file:String = null;
         var doCode:String = param1;
         var key:String = param2;
         switch(doCode)
         {
            case Talk:
               this.npcService.showNpcPanelByKey(key);
               break;
            case Movie:
               resItem = this.movieHm.getValue(key);
               if(resItem == null)
               {
                  break;
               }
               this.hideNpc(resItem.hideStr,false);
               this.taskHelper.load_PlayMovie(resItem.filePath,resItem.clsName,function():void
               {
                  callBack(resItem.afterStr,resItem.hideStr);
               });
               break;
            case Comic:
               resItem = this.comicHm.getValue(key);
               if(resItem == null)
               {
                  break;
               }
               ProgressFullSprite.show();
               ResScheduler.getTempResource(resItem.filePath,function(param1:MovieClip, param2:ApplicationDomain):void
               {
                  var mv:MovieClip = param1;
                  var domain:ApplicationDomain = param2;
                  ProgressFullSprite.close();
                  BarrageEventDispatcher.instance.dispatchEvent(new BarrageEvent(BarrageEvent.ON_DIALOG_START,{"c":mv}));
                  taskHelper.playComic(mv,function():void
                  {
                     BarrageEventDispatcher.instance.dispatchEvent(new BarrageEvent(BarrageEvent.ON_DIALOG_END));
                     callBack(resItem.afterStr);
                  });
               },resItem.clsName);
               break;
            case TaskKey:
               this.taskService.finishTask(key);
               break;
            case StarterId:
               this.taskService.startTask(int(key));
               break;
            case Action:
               TaskEventDispatcher.instance.dispatchEvent(new TaskEvent(TaskEvent.ON_TASK_ACTION,{"action":key}));
               break;
            case TaskTips:
               this.taskService.showTaskTips(key);
               break;
            case AddNpc:
               this.addNpc(key.split(";"));
               break;
            case RemoveNpc:
               this.addNpc(key.split(";"),false);
               break;
            case LoadScene:
               SceneManager.getInstance().loadScene(key);
               break;
            case Voice:
               strs = key.split("_");
               cls = this.voiceClsPrefix + strs[1];
               file = this.voiceFilePrefix + strs[0];
               this.soundSet[key] = key;
               ResScheduler.getResource(file,function(param1:*):*
               {
                  if(soundSet[key] == null)
                  {
                     return;
                  }
                  soundSet[key] = null;
                  soundChannelQueue.push((param1 as Sound).play());
                  soundChannelQueue[soundChannelQueue.length - 1].addEventListener(Event.SOUND_COMPLETE,onSoundComplete);
               },cls,null,null,ResPriority.NORMAL,true,this.getSoundDomain());
               break;
            case VoiceStop:
               this.clearAndStopSoundChannelQueue();
               break;
            default:
               throw new Error("doCode:" + doCode + " 不存在！");
         }
      }
      
      private function onSoundComplete(param1:Event) : void
      {
         var _loc2_:SoundChannel = param1.currentTarget as SoundChannel;
         var _loc3_:int = 0;
         while(_loc3_ < this.soundChannelQueue.length)
         {
            if(this.soundChannelQueue[_loc3_] == _loc2_)
            {
               this.soundChannelQueue.splice(_loc3_,1);
               break;
            }
            _loc3_++;
         }
         _loc2_.removeEventListener(Event.SOUND_COMPLETE,this.onSoundComplete);
         _loc2_.stop();
      }
      
      private function callBack(param1:String, param2:String = null) : void
      {
         var _loc3_:Array = null;
         var _loc4_:* = undefined;
         var _loc5_:String = null;
         this.hideNpc(param2,true);
         if(param1 != null && param1 != "")
         {
            _loc3_ = param1.split("|");
            _loc4_ = 0;
            while(_loc4_ < _loc3_.length)
            {
               _loc5_ = _loc3_[_loc4_];
               this.doAction(_loc5_.split("@")[0],_loc5_.split("@")[1]);
               _loc4_++;
            }
         }
      }
      
      private function addNpc(param1:Array, param2:Boolean = true) : void
      {
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         for each(_loc3_ in param1)
         {
            _loc4_ = _loc3_.split(":");
            _loc5_ = int(_loc4_[0]);
            _loc6_ = int(_loc4_[1]);
            _loc7_ = Number(_loc4_[2]);
            _loc8_ = Number(_loc4_[3]);
            if(_loc5_ == 0)
            {
               PlayerManager.getInstance().myPlayer.visible = param2;
            }
            else if(param2)
            {
               _loc6_ = _loc6_ > 0 ? _loc6_ : -1;
               _loc7_ = _loc7_ > 0 ? _loc7_ : Number.POSITIVE_INFINITY;
               _loc8_ = _loc8_ > 0 ? _loc8_ : Number.POSITIVE_INFINITY;
               this.npcService.addNpcToScene(_loc5_,_loc6_,_loc7_,_loc8_);
            }
            else
            {
               this.npcService.removeNpcFromScene(_loc5_);
            }
         }
      }
      
      private function hideNpc(param1:String, param2:Boolean) : void
      {
         var _loc4_:int = 0;
         if(param1 == null || param1 == "")
         {
            return;
         }
         var _loc3_:Array = param1.split(";");
         for each(_loc4_ in _loc3_)
         {
            if(_loc4_ == 0)
            {
               PlayerManager.getInstance().myPlayer.visible = param2;
            }
            else if(param2)
            {
               this.npcService.showNpc(_loc4_);
            }
            else
            {
               this.npcService.removeNpcFromScene(_loc4_);
            }
         }
      }
      
      public function clear() : void
      {
         this.movieHm.clear();
         this.comicHm.clear();
         this.voiceClsPrefix = null;
         this.voiceFilePrefix = null;
         this.soundDomain = null;
         this.soundSet = new Dictionary();
         this.clearAndStopSoundChannelQueue();
      }
      
      private function clearAndStopSoundChannelQueue() : void
      {
         var _loc1_:SoundChannel = null;
         while(this.soundChannelQueue.length > 0)
         {
            _loc1_ = this.soundChannelQueue.shift();
            _loc1_.removeEventListener(Event.SOUND_COMPLETE,this.onSoundComplete);
            _loc1_.stop();
         }
      }
      
      private function getSoundDomain() : ApplicationDomain
      {
         if(this.soundDomain == null)
         {
            this.soundDomain = ApplicationDomainGetter.getTempDomain();
         }
         return this.soundDomain;
      }
   }
}

class ResItem
{
   
   public var filePath:String;
   
   public var clsName:String;
   
   public var key:String;
   
   public var afterStr:String;
   
   public var hideStr:String;
   
   public function ResItem(param1:XML)
   {
      super();
      this.filePath = param1.@filePath;
      this.clsName = param1.@clsName;
      this.key = param1.@key;
      var _loc2_:String = param1.@after == undefined ? null : param1.@after;
      this.afterStr = _loc2_;
      this.hideStr = param1.@hide == undefined ? null : param1.@hide;
   }
}

class SceneInitItem
{
   
   public var sceneName:String;
   
   public var doTaskKey:String;
   
   public var doingStr:String;
   
   public function SceneInitItem(param1:XML)
   {
      super();
      this.sceneName = param1.@sceneName;
      this.doTaskKey = param1.@taskKey;
      this.doingStr = param1.@doAction;
   }
}

class TaskUpdateItem
{
   
   public var doingStr:String;
   
   public var key:String;
   
   public function TaskUpdateItem(param1:XML)
   {
      super();
      this.key = param1.@key;
      this.doingStr = param1.@doAction;
   }
}

class TaskFinishItem
{
   
   public var doingStr:String;
   
   public var taskId:String;
   
   public function TaskFinishItem(param1:XML)
   {
      super();
      this.taskId = param1.@taskId;
      this.doingStr = param1.@doAction;
   }
}

class TaskCanStartItem
{
   
   public var sceneName:String;
   
   public var doTaskId:int;
   
   public var doingStr:String;
   
   public function TaskCanStartItem(param1:XML)
   {
      super();
      this.sceneName = param1.@sceneName;
      this.doTaskId = param1.@taskId;
      this.doingStr = param1.@doAction;
   }
}
