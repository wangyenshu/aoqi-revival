// LATER: decompiled from the live aoqiguide/aoqiguideservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.aoqiguide.question
{
   import mmo.common.DateUtil;
   import mmo.framework.comm.ActivityClient;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   
   public class QuestionManager
   {
      
      private static var _instance:QuestionManager;
      
      private static const CD_TIME:Number = 15 * 60;
      
      private const ACTIVITY_KEY:String = "activity";
      
      private const MAX_ANSWER_QUESTION_NUM:int = 2;
      
      private const ACTIVITY_ID:int = 32;
      
      private var _remainTime:int;
      
      private var _isTimeForQuestion:Boolean;
      
      private var _timeCounter:TimeCounter;
      
      private var _callback:Function;
      
      private var _countNum:int;
      
      public function QuestionManager()
      {
         super();
      }
      
      public static function get instance() : QuestionManager
      {
         if(_instance == null)
         {
            _instance = new QuestionManager();
         }
         return _instance;
      }
      
      public function init(param1:Function = null) : void
      {
         this._callback = param1;
         SocketClient.instance.addEventListener(ActivityClient.cmdGetInfo,this.onGetInfo);
         ActivityClient.instance.getInfoByNewOneOff(this.ACTIVITY_KEY,"","32-login,32-cd,32-count",this.ACTIVITY_ID);
      }
      
      private function onGetInfo(param1:SocketClientEvent) : void
      {
         if(param1.params.ai != this.ACTIVITY_ID)
         {
            return;
         }
         SocketClient.instance.removeEventListener(ActivityClient.cmdGetInfo,this.onGetInfo);
         var _loc2_:String = param1.params.tcv;
         var _loc3_:Array = _loc2_.split(",");
         this._countNum = int(_loc3_[2]);
         if(this._countNum >= this.MAX_ANSWER_QUESTION_NUM)
         {
            this._isTimeForQuestion = false;
            if(this._callback != null)
            {
               this._callback.apply();
            }
            return;
         }
         if(int(_loc3_[0]) == 0)
         {
            this.firstLogin();
         }
         else
         {
            this.initCDTime(Number(_loc3_[1]));
         }
      }
      
      private function firstLogin() : void
      {
         ActivityClient.instance.act(this.ACTIVITY_ID,1);
         SocketClient.instance.addEventListener(ActivityClient.cmdAct,this.onAct);
      }
      
      private function onAct(param1:SocketClientEvent) : void
      {
         var _loc2_:Boolean = false;
         if(param1.params.ai == this.ACTIVITY_ID)
         {
            SocketClient.instance.removeEventListener(ActivityClient.cmdAct,this.onAct);
            _loc2_ = Boolean(param1.params.r);
            this._isTimeForQuestion = false;
            this._timeCounter = new TimeCounter(CD_TIME);
            if(this._callback != null)
            {
               this._callback.apply();
            }
         }
      }
      
      private function initCDTime(param1:Number) : void
      {
         var _loc2_:Number = param1;
         var _loc3_:Date = DateUtil.getServerTime();
         if(_loc2_ > _loc3_.getTime())
         {
            this._remainTime = int((_loc2_ - _loc3_.getTime()) / 1000);
            this._timeCounter = new TimeCounter(this._remainTime);
            this._isTimeForQuestion = false;
         }
         else
         {
            this._isTimeForQuestion = true;
         }
         if(this._callback != null)
         {
            this._callback.apply();
         }
      }
      
      public function set isTimeForQuestion(param1:Boolean) : void
      {
         this._isTimeForQuestion = param1;
      }
      
      public function get isTimeForQuestion() : Boolean
      {
         return this._isTimeForQuestion;
      }
      
      public function plusCountNum() : void
      {
         ++this._countNum;
      }
      
      public function get countNum() : int
      {
         return this._countNum;
      }
      
      public function isReachDayNum() : Boolean
      {
         if(this._countNum >= this.MAX_ANSWER_QUESTION_NUM)
         {
            return true;
         }
         return false;
      }
   }
}

