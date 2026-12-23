// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task
{
   public class TaskResult
   {
      
      private static var resultMap:Object;
      
      public static const SUCCESS:TaskResult = new TaskResult(1,"成功");
      
      public static const HALVE_INCOME_TIME:TaskResult = new TaskResult(10,"主人啊！今天你已经非常疲惫喽！无法进行任务啦！");
      
      public static const ZERO_INCOME_TIME:TaskResult = new TaskResult(11,"主人啊！今天你已经非常疲惫喽！无法进行任务啦！");
      
      public static const NO_PASSWORD_PROTECTION:TaskResult = new TaskResult(12,"填写密码保护才能领取奖励哦！");
      
      public static const PET_NOT_IN_PACK:TaskResult = new TaskResult(13,"精灵不在背包中");
      
      public static const PET_NOT_NEED:TaskResult = new TaskResult(14,"不是需要的精灵");
      
      public static const MATERIAL_NOT_ENOUGH:TaskResult = new TaskResult(15,"物品、金币或者钻石数量不足");
      
      public static const DAILY_LIMIT:TaskResult = new TaskResult(16,"你今天不能再玩啦，明天再来吧！");
      
      private var _id:int;
      
      private var _desc:String;
      
      public function TaskResult(param1:int, param2:String)
      {
         super();
         this._id = param1;
         this._desc = param2;
         if(resultMap == null)
         {
            resultMap = {};
         }
         resultMap[this._id] = this;
      }
      
      public static function getTaskResultById(param1:int) : TaskResult
      {
         return resultMap[param1];
      }
      
      public function get resultId() : int
      {
         return this._id;
      }
      
      public function get desc() : String
      {
         return this._desc;
      }
   }
}

