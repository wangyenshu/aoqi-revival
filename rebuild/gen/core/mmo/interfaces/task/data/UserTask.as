// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task.data
{
   public class UserTask
   {
      
      private var _taskId:int;
      
      private var _state:int;
      
      private var _curStepId:int;
      
      private var _extData_AtCurStep:String;
      
      private var _times:int;
      
      private var _acceptTime:Number;
      
      private var _finishTime:Number;
      
      public function UserTask()
      {
         super();
      }
      
      public static function parse(param1:Object) : UserTask
      {
         var _loc2_:UserTask = new UserTask();
         var _loc3_:String = param1.tsk;
         var _loc4_:Array = _loc3_.split("_");
         _loc2_._taskId = parseInt(_loc4_[0]);
         _loc2_._curStepId = parseInt(_loc4_[1]);
         _loc2_._state = param1.s;
         _loc2_._extData_AtCurStep = param1.ed;
         _loc2_._times = param1.t;
         _loc2_._acceptTime = param1.at;
         _loc2_._finishTime = param1.ft;
         return _loc2_;
      }
      
      public function get taskId() : int
      {
         return this._taskId;
      }
      
      public function get state() : int
      {
         return this._state;
      }
      
      public function get curStepId() : int
      {
         return this._curStepId;
      }
      
      public function get extData_AtCurStep() : String
      {
         return this._extData_AtCurStep;
      }
      
      public function get times() : int
      {
         return this._times;
      }
      
      public function get acceptTime() : Number
      {
         return this._acceptTime;
      }
      
      public function get finishTime() : Number
      {
         return this._finishTime;
      }
      
      public function get taskStepKey() : String
      {
         return this._taskId.toString() + "_" + this._curStepId;
      }
   }
}

