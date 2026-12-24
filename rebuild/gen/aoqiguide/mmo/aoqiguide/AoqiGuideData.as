// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.task.ITaskService;
   
   public class AoqiGuideData
   {
      
      private static var _instance:AoqiGuideData;
      
      private var taskService:ITaskService = ServiceContainer.getService(ITaskService) as ITaskService;
      
      private var config:AoqiGuideConfig;
      
      private var currentDefineId:int;
      
      public var maxPower:int;
      
      public function AoqiGuideData()
      {
         var _loc2_:AoqiGuideDefine = null;
         super();
         this.config = new AoqiGuideConfig();
         var _loc1_:int = 0;
         for each(_loc2_ in this.config.guideDefineList)
         {
            if(!this.taskService.isUserTaskFinish(_loc2_._taskId))
            {
               this.currentDefineId = _loc1_;
               break;
            }
            _loc1_++;
         }
         if(_loc1_ == this.config.guideDefineList.length)
         {
            this.currentDefineId = this.config.guideDefineList.length - 1;
         }
      }
      
      public static function get instance() : AoqiGuideData
      {
         if(_instance == null)
         {
            _instance = new AoqiGuideData();
         }
         return _instance;
      }
      
      public function getDefineList() : Array
      {
         return this.config.guideDefineList;
      }
      
      public function getCurrentGuideDefine() : AoqiGuideDefine
      {
         return this.config.guideDefineList[this.currentDefineId];
      }
      
      public function getGuideDefineById(param1:int) : AoqiGuideDefine
      {
         if(param1 < 0)
         {
            param1 = 0;
         }
         else if(param1 >= this.config.guideDefineList.length)
         {
            param1 = this.config.guideDefineList.length - 1;
         }
         return this.config.guideDefineList[param1];
      }
      
      public function isLastDefine(param1:int) : Boolean
      {
         return param1 == this.config.guideDefineList.length - 1;
      }
      
      public function hasAchievedTarget() : Boolean
      {
         return (this.config.guideDefineList[this.currentDefineId] as AoqiGuideDefine)._fightPower <= this.maxPower;
      }
      
      public function hasGetCurrentBonus() : Boolean
      {
         return this.taskService.isUserTaskFinish(this.getCurrentGuideDefine()._taskId);
      }
      
      public function getCurrentDefineId() : int
      {
         return this.currentDefineId;
      }
      
      public function refreshCurrentDefineId() : void
      {
         if(this.currentDefineId >= this.config.guideDefineList.length - 1)
         {
            return;
         }
         ++this.currentDefineId;
      }
      
      public function isNeedShowMv() : Boolean
      {
         if(this.currentDefineId == 0 || this.currentDefineId >= this.config.guideDefineList.length)
         {
            return false;
         }
         var _loc1_:int = this.currentDefineId - 1;
         return (this.config.guideDefineList[_loc1_] as AoqiGuideDefine)._isShowMovie;
      }
      
      public function getCurrentMvIndex() : int
      {
         var _loc3_:AoqiGuideDefine = null;
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         while(_loc2_ <= this.currentDefineId)
         {
            _loc3_ = this.getGuideDefineById(_loc2_);
            if(Boolean(this.taskService.isUserTaskFinish(_loc3_._taskId)) && _loc3_._isShowMovie)
            {
               _loc1_++;
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function hasAllBonusGet() : Boolean
      {
         if(this.currentDefineId == this.config.guideDefineList.length - 1 && this.hasGetCurrentBonus())
         {
            return true;
         }
         return false;
      }
   }
}

