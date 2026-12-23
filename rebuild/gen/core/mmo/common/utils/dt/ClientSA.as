// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   import flash.utils.Dictionary;
   import mmo.common.dialog.NewDialogWithCallback;
   
   public class ClientSA extends ClientXT
   {
      
      private static const SPEC_CMD_MAP:Dictionary = new Dictionary();
      
      protected static const CMD_GET_INFO:String = putInMap("1019_0");
      
      protected static const CMD_GAIN_BONUS:String = putInMap("1019_1");
      
      protected static const CMD_OTHERHANDLER:String = putInMap("1019_2");
      
      protected static const CMD_DRAW:String = putInMap("1019_3");
      
      protected static const CMD_COMBINEHANDLER:String = putInMap("1019_4");
      
      protected static const NOTIFY_SUMMARY:String = putInMap("1019_A");
      
      protected static const CMD_START_GAME:String = putInMap("1019_0_0");
      
      protected static const CMD_END_GAME:String = putInMap("1019_0_1");
      
      protected static const CMD_CLEAR_CD:String = putInMap("1019_0_2");
      
      protected static const CMD_RELIVE:String = putInMap("1019_0_3");
      
      protected static const CMD_ADD_TIMES:String = putInMap("1019_0_4");
      
      protected static const CMD_BUY_TOKEN:String = putInMap("1019_0_5");
      
      protected static const CMD_RESULT_GATE:String = putInMap("1019_0_6");
      
      protected static const CMD_BUY_LIFE:String = putInMap("1019_0_7");
      
      protected static const CMD_BUY_ENERGY:String = putInMap("1019_0_8");
      
      protected static const CMD_FIGHT:String = putInMap("1019_1_0");
      
      protected static const CMD_ONE_KEY_X:String = putInMap("1019_1_1");
      
      protected static const CMD_RESTART:String = putInMap("1019_1_2");
      
      protected var _activityId:int;
      
      public function ClientSA(param1:int, param2:Object = null)
      {
         super(null,param2);
         this._activityId = param1;
      }
      
      private static function putInMap(param1:String) : String
      {
         SPEC_CMD_MAP[param1] = param1;
         return param1;
      }
      
      override protected function request(param1:String, param2:Function, param3:Object = null, param4:Boolean = true, param5:Function = null) : void
      {
         if(SPEC_CMD_MAP[param1] != null)
         {
            if(param3 == null)
            {
               param3 = {};
            }
            if(!param3.hasOwnProperty("ai"))
            {
               param3["ai"] = this._activityId;
            }
         }
         super.request(param1,param2,param3,param4,this.getErrorHandler(param1,param5));
      }
      
      override protected function shouldAcceptResponse(param1:String, param2:Object, param3:Object) : Boolean
      {
         if(SPEC_CMD_MAP[param1] != null || this.checkIs1019CMD(param1))
         {
            return param2["ai"] == param3["ai"];
         }
         return super.shouldAcceptResponse(param1,param2,param3);
      }
      
      private function checkIs1019CMD(param1:String) : Boolean
      {
         return param1.indexOf("1019_") == 0;
      }
      
      private function getErrorHandler(param1:String, param2:Function) : Function
      {
         var cmd:String = param1;
         var errorHandler:Function = param2;
         if(errorHandler != null)
         {
            return errorHandler;
         }
         if(cmd == CMD_CLEAR_CD)
         {
            return function(param1:Object):Boolean
            {
               if(param1["r"] == -21)
               {
                  NewDialogWithCallback.showFailMessage("已经不需要清除等待时间了哦");
                  return true;
               }
               return false;
            };
         }
         if(cmd == CMD_RELIVE)
         {
            return function(param1:Object):Boolean
            {
               if(param1["$"] != null)
               {
                  if(param1["$"] == "1-42")
                  {
                     NewDialogWithCallback.showFailMessage("亲爱的小奥奇，你已经超过使用钻石的每日上限，请明天再来吧！");
                     return true;
                  }
                  if(param1["$"] == "1-43")
                  {
                     NewDialogWithCallback.showFailMessage("亲爱的小奥奇，你已经超过使用钻石的每月上限，请下次再来吧！");
                     return true;
                  }
               }
               return false;
            };
         }
         return null;
      }
   }
}

