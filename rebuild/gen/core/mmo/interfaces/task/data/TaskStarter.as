// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.task.data
{
   public class TaskStarter
   {
      
      private var _taskId:int;
      
      private var _taskName:String;
      
      private var _startType:int;
      
      private var _chapter:int;
      
      private var _state:int;
      
      private var _timeslimit:int;
      
      private var _autoOpen:int;
      
      private var _preTaskids:Array;
      
      private var _canGiveUp:int;
      
      private var _giveUpRecycle:String;
      
      private var _checkAddiction:Boolean;
      
      private var _autoShowAddMovie:Boolean;
      
      private var _showBonus:Boolean;
      
      private var _showFinishMovie:Boolean;
      
      public function TaskStarter(param1:int, param2:String, param3:int, param4:int, param5:int, param6:int, param7:int, param8:String, param9:int, param10:String, param11:Boolean, param12:Boolean = true, param13:Boolean = true, param14:Boolean = true)
      {
         var _loc16_:* = undefined;
         super();
         var _loc15_:Array = [];
         if(param8.length > 0)
         {
            _loc15_ = param8.split(",");
            _loc16_ = 0;
            while(_loc16_ < _loc15_.length)
            {
               _loc15_[_loc16_] = parseInt(_loc15_[_loc16_]);
               _loc16_++;
            }
         }
         this._taskId = param1;
         this._taskName = param2;
         this._startType = param3;
         this._chapter = param4;
         this._state = param5;
         this._timeslimit = param6;
         this._autoOpen = param7;
         this._preTaskids = _loc15_;
         this._canGiveUp = param9;
         this._giveUpRecycle = param10;
         this._checkAddiction = param11;
         this._autoShowAddMovie = param12;
         this._showBonus = param13;
         this._showFinishMovie = param14;
      }
      
      public function clone() : TaskStarter
      {
         var _loc2_:int = 0;
         var _loc1_:String = "";
         if(this._preTaskids != null)
         {
            _loc2_ = 0;
            while(_loc2_ < this._preTaskids.length)
            {
               _loc1_ += String(this._preTaskids[_loc2_]) + ",";
               _loc2_++;
            }
            _loc1_ = _loc1_.substr(0,_loc1_.length - 1);
         }
         return new TaskStarter(this._taskId,this._taskName,this._startType,this._chapter,this._state,this._timeslimit,this._autoOpen,_loc1_,this._canGiveUp,this._giveUpRecycle,this._checkAddiction,this._autoShowAddMovie,this._showBonus,this._showFinishMovie);
      }
      
      public function get taskId() : int
      {
         return this._taskId;
      }
      
      public function get taskName() : String
      {
         return this._taskName;
      }
      
      public function get startType() : int
      {
         return this._startType;
      }
      
      public function get chapter() : int
      {
         return this._chapter;
      }
      
      public function get state() : int
      {
         return this._state;
      }
      
      public function get timeslimit() : int
      {
         return this._timeslimit;
      }
      
      public function get autoOpen() : int
      {
         return this._autoOpen;
      }
      
      public function get preTaskids() : Array
      {
         return this._preTaskids;
      }
      
      public function get canGiveUp() : int
      {
         return this._canGiveUp;
      }
      
      public function get giveUpRecycle() : String
      {
         return this._giveUpRecycle;
      }
      
      public function get autoShowAddMovie() : Boolean
      {
         return this._autoShowAddMovie;
      }
      
      public function get showBonus() : Boolean
      {
         return this._showBonus;
      }
      
      public function get showFinishMovie() : Boolean
      {
         return this._showFinishMovie;
      }
      
      public function get checkAddiction() : Boolean
      {
         return this._checkAddiction;
      }
   }
}

