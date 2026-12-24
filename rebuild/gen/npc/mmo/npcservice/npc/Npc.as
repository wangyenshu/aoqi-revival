// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.npc
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Rectangle;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.utils.getQualifiedClassName;
   import mmo.common.DisplayUtil;
   import mmo.common.InstanceUtil;
   import mmo.common.OrderedObject;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.npc.INpcService;
   import mmo.interfaces.npc.NpcServiceEvent;
   import mmo.interfaces.task.ITaskService;
   import mmo.interfaces.task.TaskEvent;
   import mmo.interfaces.task.TaskEventDispatcher;
   import mmo.interfaces.task.ext.ITaskExtManager;
   import mmo.interfaces.task.ext.TaskExtManagerEvent;
   import mmo.npcservice.config.NpcConfigLoader;
   import mmo.npcservice.handler.NpcManager;
   import mmo.npcservice.handler.TalkPanelShowPre;
   import mmo.npcservice.util.XmlHelper;
   import mmo.play.player.PlayerManager;
   import mmo.play.scene.helper.cilckandhit.ClickAndHitEvent;
   import mmo.play.scene.helper.cilckandhit.ClickAndHitHelper;
   import mmo.region.Translator;
   
   public class Npc extends Sprite implements IDispose
   {
      
      private static const DISTANCE:Number = 70;
      
      private var _view:MovieClip;
      
      private var _id:int;
      
      private var _sceneName:String;
      
      private var _nameIndex:int;
      
      private var qIcon:MovieClip;
      
      private var eIcon:MovieClip;
      
      private var taskservice:ITaskService;
      
      private var taskextmanager:ITaskExtManager;
      
      private var npcService:INpcService;
      
      private var npcViewContainer:Sprite;
      
      private var _txtName:TextField;
      
      public function Npc(param1:MovieClip, param2:int, param3:String, param4:int = 0)
      {
         super();
         this._view = param1;
         this._id = param2;
         this._sceneName = param3;
         this._nameIndex = param4;
         this.npcViewContainer = new Sprite();
         this.addChild(this.npcViewContainer);
         this.npcViewContainer.addChild(this._view);
         this.npcViewContainer.name = "npcContainer";
         ClickAndHitHelper.instance.registerTarget(this,true,DISTANCE);
         this.initComponent();
         this.initListener();
         this.buttonMode = true;
      }
      
      private function initComponent() : void
      {
         this.taskservice = ServiceContainer.getService(ITaskService) as ITaskService;
         this.taskextmanager = ServiceContainer.getService(ITaskExtManager) as ITaskExtManager;
         this.npcService = ServiceContainer.getService(INpcService) as INpcService;
         var _loc1_:Class = ApplicationDomain.currentDomain.getDefinition("mmo.npc.npc.NpcName") as Class;
         var _loc2_:Sprite = new _loc1_() as Sprite;
         this.addChild(_loc2_);
         var _loc3_:TextField = _loc2_.getChildByName("txt") as TextField;
         _loc3_.mouseEnabled = false;
         _loc3_.wordWrap = false;
         _loc3_.autoSize = TextFieldAutoSize.CENTER;
         _loc3_.text = Translator.translate(NpcConfigLoader.instance.npcMap[this.id]).split("#")[this._nameIndex];
         _loc3_.selectable = false;
         this._txtName = _loc3_;
         Sprite(_loc2_["mcTxtCon"]).width = _loc3_.textWidth + 50;
         this.setHeadIcon();
      }
      
      private function initListener() : void
      {
         this.addEventListener(ClickAndHitEvent.ON_CLICK_AND_HIT,this.onClickAndHit);
         this.addEventListener(ClickAndHitEvent.ON_WALK_FAIL,this.onWalkFail);
         this.taskextmanager.addEventListener(TaskExtManagerEvent.onAllTaskInited,this.afterAllInited);
         this.npcService.addEventListener(NpcServiceEvent.ON_END_NPC_TALK,this.onPanelEnd);
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_ADD,this.onTaskUpdate);
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_UPDATE,this.onTaskUpdate);
         TaskEventDispatcher.instance.addEventListener(TaskEvent.ON_USER_TASK_FINISH,this.onTaskUpdate);
      }
      
      private function onClickAndHit(param1:ClickAndHitEvent) : void
      {
         PlayerManager.getInstance().myPlayer.stop();
         this.showTalk();
      }
      
      private function onTaskUpdate(param1:TaskEvent) : void
      {
         this.setHeadIcon();
      }
      
      private function onWalkFail(param1:ClickAndHitEvent) : void
      {
         this.showTalk();
      }
      
      private function showTalk() : void
      {
         var _loc1_:Object = {};
         _loc1_["cancel"] = false;
         this.npcService.dispatchEvent(new NpcServiceEvent(NpcServiceEvent.ON_START_NPC_TALK,{
            "npcId":this._id,
            "content":_loc1_
         }));
         if(_loc1_["cancel"] == true)
         {
            return;
         }
         TalkPanelShowPre.instance.showDefaultTalkPanel(this._id);
      }
      
      private function onNpcRemoved(param1:Event) : void
      {
         this.dispose();
      }
      
      private function onPanelEnd(param1:NpcServiceEvent) : void
      {
         this.setHeadIcon();
      }
      
      public function dispose() : void
      {
         this.removeEventListener(ClickAndHitEvent.ON_CLICK_AND_HIT,this.onClickAndHit);
         this.removeEventListener(ClickAndHitEvent.ON_WALK_FAIL,this.onWalkFail);
         this.taskextmanager.removeEventListener(TaskExtManagerEvent.onAllTaskInited,this.afterAllInited);
         this.npcService.removeEventListener(NpcServiceEvent.ON_END_NPC_TALK,this.onPanelEnd);
         TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_ADD,this.onTaskUpdate);
         TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_UPDATE,this.onTaskUpdate);
         TaskEventDispatcher.instance.removeEventListener(TaskEvent.ON_USER_TASK_FINISH,this.onTaskUpdate);
         this._view = null;
      }
      
      private function afterAllInited(param1:TaskExtManagerEvent) : void
      {
         this.setHeadIcon();
      }
      
      public function get id() : int
      {
         return this._id;
      }
      
      public function setHeadIcon() : void
      {
         if(this._view == null)
         {
            return;
         }
         this.removeIcon();
         var _loc1_:Rectangle = this._view.getBounds(this);
         if(this.canShowQMark())
         {
            this.qIcon = InstanceUtil.getInstance("mmo.npc.npc.QuestionMark",ApplicationDomain.currentDomain);
            this.qIcon.y = -(this._view.height + 10 - _loc1_.bottom);
            this.addChild(this.qIcon);
         }
         else if(this.canShowEMark())
         {
            this.eIcon = InstanceUtil.getInstance("mmo.npc.npc.ExcalmatoryMark",ApplicationDomain.currentDomain);
            this.eIcon.y = -(this._view.height + 10 - _loc1_.bottom);
            this.addChild(this.eIcon);
         }
      }
      
      public function addIconByType(param1:int) : void
      {
         if(this._view == null)
         {
            return;
         }
         this.removeIcon();
         var _loc2_:Rectangle = this._view.getBounds(this);
         if(param1 == 1)
         {
            this.qIcon = InstanceUtil.getInstance("mmo.npc.npc.QuestionMark",ApplicationDomain.currentDomain);
            this.qIcon.y = -(this._view.height + 10 - _loc2_.bottom);
            this.addChild(this.qIcon);
         }
         else if(param1 == 2)
         {
            this.qIcon = InstanceUtil.getInstance("mmo.npc.npc.ExcalmatoryMark",ApplicationDomain.currentDomain);
            this.qIcon.y = -(this._view.height + 10 - _loc2_.bottom);
            this.addChild(this.qIcon);
         }
      }
      
      private function canShowQMark() : Boolean
      {
         var _loc2_:XML = null;
         var _loc3_:Object = null;
         if(NpcManager.instance.getNpcAddedMenu(this._id) != null)
         {
            for each(_loc3_ in NpcManager.instance.getNpcAddedMenu(this._id))
            {
               if(_loc3_.sqm == true)
               {
                  return true;
               }
            }
         }
         var _loc1_:OrderedObject = NpcManager.instance.getCurTaskTalk(this._id);
         for each(_loc2_ in _loc1_)
         {
            if(XmlHelper.checkTaskXml(_loc2_,"@taskKey"))
            {
               return true;
            }
         }
         return false;
      }
      
      private function canShowEMark() : Boolean
      {
         var _loc2_:XML = null;
         var _loc1_:OrderedObject = NpcManager.instance.getCurStarterTalk(this._id);
         for each(_loc2_ in _loc1_)
         {
            if(XmlHelper.checkTaskXml(_loc2_,"@starterId"))
            {
               return true;
            }
         }
         return false;
      }
      
      private function removeIcon() : void
      {
         if(this.qIcon != null)
         {
            DisplayUtil.stopAndRemove(this.qIcon);
            this.qIcon = null;
         }
         if(this.eIcon != null)
         {
            DisplayUtil.stopAndRemove(this.eIcon);
            this.eIcon = null;
         }
      }
      
      public function changeView(param1:MovieClip) : void
      {
         DisplayUtil.stopAndRemove(this._view);
         this._view = param1;
         this.npcViewContainer.addChild(this._view);
         this.setHeadIcon();
         this.npcService.dispatchEvent(new NpcServiceEvent(NpcServiceEvent.ON_NPC_VIEW_CHANGE,{
            "viewId":this.viewId,
            "npcId":this._id
         }));
      }
      
      public function get view() : DisplayObject
      {
         return this.npcViewContainer;
      }
      
      public function get viewId() : int
      {
         var _loc1_:String = getQualifiedClassName(this._view);
         return _loc1_.split("_")[1];
      }
      
      public function get nameIndex() : int
      {
         return this._nameIndex;
      }
      
      public function changeName(param1:int) : void
      {
         this._nameIndex = param1;
         this._txtName.text = Translator.translate(NpcConfigLoader.instance.npcMap[this.id]).split("#")[param1];
      }
   }
}

