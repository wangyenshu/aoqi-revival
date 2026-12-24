// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.barrage
{
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import mmo.common.words.BadWordsFilter;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.barrage.IBarrageService;
   import mmo.npcservice.barrage.event.BarrageEvent;
   import mmo.npcservice.barrage.event.BarrageEventDispatcher;
   import mmo.npcservice.barrage.module.BarrageModuleFactory;
   import mmo.npcservice.barrage.module.TaskBarrageModule;
   
   public class TaskBarrageManager
   {
      
      private static var _instance:TaskBarrageManager;
      
      private const BarrageModuleName:String = "BarrageModuleName";
      
      private var _factory:BarrageModuleFactory;
      
      private var _barrageModule:TaskBarrageModule;
      
      private var _curDialogKey:String;
      
      public function TaskBarrageManager(param1:ForceSingleton)
      {
         super();
      }
      
      public static function get instance() : TaskBarrageManager
      {
         if(_instance == null)
         {
            _instance = new TaskBarrageManager(new ForceSingleton());
         }
         return _instance;
      }
      
      public function init() : void
      {
         ServiceContainer.tryGetService(IBarrageService,function(param1:IBarrageService, param2:Object):*
         {
            cleanDialogKey();
            _factory = new BarrageModuleFactory(param1);
            addListener();
         });
      }
      
      private function addListener() : void
      {
         BarrageEventDispatcher.instance.addEventListener(BarrageEvent.ON_DIALOG_END,this.onDialogEnd);
         BarrageEventDispatcher.instance.addEventListener(BarrageEvent.ON_DIALOG_START,this.onDialogStart);
         BarrageEventDispatcher.instance.addEventListener(BarrageEvent.BEFORE_DIALOG_START,this.prepareTaskBarrage);
      }
      
      private function onDialogStart(param1:BarrageEvent) : void
      {
         var _loc2_:TaskBarrageModule = null;
         if(this._curDialogKey == "" || Boolean(BadWordsFilter.isBanned))
         {
            return;
         }
         if(this._barrageModule != null)
         {
            _loc2_ = this._factory.getBarrageModule(this._curDialogKey,this._barrageModule.barrageContainer);
            this._barrageModule = null;
         }
         else
         {
            _loc2_ = this._factory.getBarrageModule(this._curDialogKey);
         }
         _loc2_.name = this.BarrageModuleName;
         var _loc3_:DisplayObjectContainer = param1.params["c"];
         _loc2_.loadBarrage(this._curDialogKey);
         _loc3_.addChild(_loc2_);
      }
      
      private function onDialogEnd(param1:BarrageEvent) : void
      {
         if(this._barrageModule != null)
         {
            return;
         }
         this.cleanDialogKey();
      }
      
      public function prepareTaskBarrage(param1:BarrageEvent) : void
      {
         var _loc2_:String = null;
         if(param1.params["key"] != null)
         {
            _loc2_ = param1.params["key"];
         }
         if(param1.params["taskKey"] != null)
         {
            _loc2_ = param1.params["taskKey"];
         }
         if(!this.checkNeedBarrage(_loc2_))
         {
            return;
         }
         this._curDialogKey = _loc2_;
      }
      
      private function checkNeedBarrage(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:String = null;
         if(param1.indexOf(TaskBarrageConfig.EndComicPrefix) != -1)
         {
            _loc2_ = int(param1.split("_")[1]);
         }
         else
         {
            _loc3_ = param1.split("#")[1];
            _loc2_ = int(_loc3_.split("_")[0]);
         }
         if(TaskBarrageConfig.LimitTasks.indexOf(_loc2_) == -1)
         {
            return true;
         }
         return false;
      }
      
      private function cleanDialogKey() : void
      {
         this._curDialogKey = "";
      }
      
      public function storeCurBarrage(param1:Sprite) : void
      {
         if(param1 == null)
         {
            return;
         }
         var _loc2_:TaskBarrageModule = param1.getChildByName(this.BarrageModuleName) as TaskBarrageModule;
         if(_loc2_ != null)
         {
            _loc2_.parent.removeChild(_loc2_);
            this._barrageModule = _loc2_;
         }
      }
   }
}

class ForceSingleton
{
   
   public function ForceSingleton()
   {
      super();
   }
}
