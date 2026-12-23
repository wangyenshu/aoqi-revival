// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task.data
{
   public class TaskDefine
   {
      
      private var _taskId:int;
      
      private var _type:int;
      
      private var _stepId:int;
      
      private var _params:String;
      
      private var _isEndStep:int;
      
      public function TaskDefine(param1:int, param2:int, param3:int, param4:int, param5:String)
      {
         super();
         this._taskId = param1;
         this._type = param3;
         this._params = param5;
         this._stepId = param2;
         this._isEndStep = param4;
      }
      
      public function clone() : TaskDefine
      {
         return new TaskDefine(this._taskId,this._stepId,this._type,this._isEndStep,this._params);
      }
      
      public function get taskId() : int
      {
         return this._taskId;
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get stepId() : int
      {
         return this._stepId;
      }
      
      public function get params() : String
      {
         return this._params;
      }
      
      public function get isEndStep() : int
      {
         return this._isEndStep;
      }
   }
}

