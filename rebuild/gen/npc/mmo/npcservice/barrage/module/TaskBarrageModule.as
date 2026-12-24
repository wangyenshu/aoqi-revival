// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.barrage.module
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import mmo.common.InstanceUtil;
   import mmo.common.ProgressFullSprite;
   import mmo.common.shareobject.LocalStore;
   import mmo.common.user.UserInfo;
   import mmo.interfaces.IDispose;
   import mmo.interfaces.barrage.BarrageContainerVirtual;
   import mmo.interfaces.barrage.BarrageInfoType;
   import mmo.interfaces.barrage.BarrageType;
   import mmo.interfaces.barrage.IBarrageService;
   import mmo.interfaces.barrage.IRecommendModule;
   import mmo.interfaces.barrage.ITextInput;
   import mmo.interfaces.barrage.SimpleSwitch;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.npcservice.barrage.TaskBarrageConfig;
   
   public class TaskBarrageModule extends Sprite implements IDispose
   {
      
      private const LocalStoreKey:String = "Task_Barrage_IsShow";
      
      private var _service:IBarrageService;
      
      private var _initParams:BarrageModuleInitParams;
      
      private var _barrageContainer:BarrageContainerVirtual;
      
      private var _step:int;
      
      private var _input:ITextInput;
      
      private var _curKey:String;
      
      private var _filter:TaskBarrageTextFilter;
      
      private var _recommendModule:IRecommendModule;
      
      private var _txtInput:TextField;
      
      public function TaskBarrageModule(param1:IBarrageService, param2:BarrageModuleInitParams, param3:BarrageContainerVirtual = null)
      {
         super();
         this._service = param1;
         this._filter = new TaskBarrageTextFilter();
         this._initParams = param2;
         this.initBarrageContainer(param3);
         this.initInput();
      }
      
      private function initBarrageContainer(param1:BarrageContainerVirtual) : void
      {
         if(param1 == null)
         {
            this._barrageContainer = this._service.getBarrageContainer(this._service.getBarrageCreater(BarrageInfoType.WITH_COLOR));
         }
         else
         {
            this._barrageContainer = param1;
         }
         this._barrageContainer.x = this._initParams.containerX;
         this._barrageContainer.y = this._initParams.containerY;
         this.addChild(this._barrageContainer);
      }
      
      private function initInput() : void
      {
         var cls:Class = null;
         var fun:Function = function(param1:Sprite):void
         {
            ProgressFullSprite.close();
            param1.x = _initParams.inputResX;
            param1.y = _initParams.inputResY;
            _input = _service.getInputModule(BarrageInfoType.WITH_COLOR,param1,20);
            addChild(param1);
            initSwitch(param1["mcSwitch"]);
            _input.registerInputCallBack(inputNewBarrage);
            _txtInput = param1["txtInput"];
            _recommendModule = _service.getRecommendModule(param1);
            _recommendModule.setRecommend(TaskBarrageConfig.NormalRecommend,TaskBarrageConfig.ExtRecommend);
            _recommendModule.registerSelectCallback(onSelectRecommend);
            var _loc2_:MovieClip = InstanceUtil.getInstance("mmo.npc.talk.WarnMsg",ApplicationDomain.currentDomain);
            var _loc3_:int = Math.random() * _loc2_.totalFrames + 1;
            _loc2_.gotoAndStop(_loc3_);
            addChild(_loc2_);
         };
         if(!ApplicationDomain.currentDomain.hasDefinition("mmo.npc.talk.BarrageInput"))
         {
            ProgressFullSprite.show(false);
            ResScheduler.getResource("npc/npcservice_res",fun,"mmo.npc.talk.BarrageInput");
         }
         else
         {
            cls = ApplicationDomain.currentDomain.getDefinition("mmo.npc.talk.BarrageInput") as Class;
            fun(new cls());
         }
      }
      
      private function onSelectRecommend(param1:String) : void
      {
         this._txtInput.text = param1;
      }
      
      private function inputNewBarrage(param1:String) : void
      {
         var text:String = param1;
         if(this._curKey == null || this._curKey == "")
         {
            return;
         }
         if(!this._filter.checkText(text))
         {
            return;
         }
         this._service.addBarrage(BarrageType.TASK,text,function(param1:String):*
         {
            _barrageContainer.addBarrageInfo(param1);
         },this._curKey);
      }
      
      private function initSwitch(param1:MovieClip) : void
      {
         var barrageSwitch:SimpleSwitch;
         var value:*;
         var isShow:Boolean = false;
         var mcSwitch:MovieClip = param1;
         mcSwitch.buttonMode = true;
         mcSwitch.mouseChildren = false;
         barrageSwitch = new SimpleSwitch(mcSwitch,function():*
         {
            _barrageContainer.visible = true;
            LocalStore.setValue(UserInfo.userName,true,LocalStoreKey);
         },function():*
         {
            _barrageContainer.visible = false;
            LocalStore.setValue(UserInfo.userName,false,LocalStoreKey);
         });
         value = LocalStore.getValue(UserInfo.userName,this.LocalStoreKey);
         if(value == null)
         {
            isShow = true;
         }
         else
         {
            isShow = value;
         }
         barrageSwitch.changeState(isShow);
      }
      
      public function loadBarrage(param1:String) : void
      {
         var key:String = param1;
         this._curKey = key;
         this._service.getBarrage(BarrageType.TASK,function(param1:Array):*
         {
            _barrageContainer.init(param1,_initParams.containerWidth,_initParams.containerHeight,5,5,false);
         },this._curKey);
      }
      
      public function dispose() : void
      {
      }
      
      public function get barrageContainer() : BarrageContainerVirtual
      {
         return this._barrageContainer;
      }
   }
}

