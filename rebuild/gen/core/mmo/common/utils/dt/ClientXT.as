// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   import flash.utils.clearTimeout;
   import flash.utils.getQualifiedClassName;
   import flash.utils.setTimeout;
   import mmo.common.EventUtil;
   import mmo.common.Loading;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.framework.comm.ExtMap;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.material.ResultConst;
   import mmo.loader.common.datastructures.HashMap;
   
   public class ClientXT
   {
      
      protected var _xtName:String;
      
      protected var _errorMsgMap:HashMap;
      
      protected var _iHelper:IInteractHelper;
      
      protected var _socketClient:SocketClient;
      
      protected var _requestCancellationSink:Function;
      
      protected var _keyOfResultCode:String;
      
      protected var _keyOfChangeSetId:String;
      
      public function ClientXT(param1:String = null, param2:Object = null)
      {
         var _loc3_:* = undefined;
         super();
         this._xtName = param1;
         this._iHelper = ServiceContainer.getService(IInteractHelper);
         this._socketClient = SocketClient.instance;
         if(param2 == null)
         {
            this._errorMsgMap = null;
         }
         else if(param2 is HashMap)
         {
            this._errorMsgMap = param2 as HashMap;
         }
         else
         {
            this._errorMsgMap = new HashMap();
            for(_loc3_ in param2)
            {
               this._errorMsgMap.add(_loc3_,param2[_loc3_]);
            }
         }
         this._keyOfResultCode = "r";
         this._keyOfChangeSetId = "ci";
      }
      
      protected static function apply(param1:Function, param2:SocketClientEvent) : void
      {
         if(param1 != null)
         {
            param1(param2.params);
         }
      }
      
      public static function sendXtMessage(param1:String, param2:Function, param3:Object = null, param4:Boolean = true, param5:Function = null, param6:Function = null, param7:HashMap = null, param8:Boolean = true, param9:Boolean = true) : void
      {
         var ih:IInteractHelper = null;
         var onRespond:Function = null;
         var cmd:String = param1;
         var callback:Function = param2;
         var params:Object = param3;
         var lockScreen:Boolean = param4;
         var diamondLimitCallback:Function = param5;
         var errorCallback:Function = param6;
         var ERROR_MESSAGE:HashMap = param7;
         var needShowErrorTips:Boolean = param8;
         var needCheckSpecFlag:Boolean = param9;
         onRespond = function(param1:SocketClientEvent):void
         {
            var _loc2_:int = 0;
            if(lockScreen)
            {
               Loading.close();
            }
            if(needCheckSpecFlag && param1.params["$"] != null)
            {
               _loc2_ = parseInt(String(param1.params["$"]).split("-")[1]);
               if(_loc2_ == 42 || _loc2_ == 43)
               {
                  if(needShowErrorTips)
                  {
                     NewDialogWithCallback.showFailMessage(ResultConst.getResultConstById(_loc2_).desc,diamondLimitCallback);
                  }
                  if(diamondLimitCallback == null)
                  {
                     doErrorCallBack(param1.params);
                  }
                  return;
               }
               if(ih.handleExtErrCode(param1.params))
               {
                  doErrorCallBack(param1.params);
                  return;
               }
            }
            if(param1.params.r != null && param1.params.r != ResultConst.SUCCESS.resultId)
            {
               if(needShowErrorTips)
               {
                  ih.handleErrCode(param1.params.r,ERROR_MESSAGE,param1.params);
               }
               doErrorCallBack(param1.params);
               return;
            }
            if(callback != null)
            {
               callback.apply(null,[param1.params]);
            }
         };
         var doErrorCallBack:Function = function(param1:Object):void
         {
            if(errorCallback != null)
            {
               errorCallback.apply(null,[param1]);
            }
         };
         ih = ServiceContainer.getService(IInteractHelper);
         if(lockScreen)
         {
            Loading.show();
         }
         EventUtil.addEventListenerOnce(SocketClient.instance,cmd,onRespond);
         SocketClient.instance.sendXtMessage(ExtMap.getExtNameFromCmd(cmd),cmd,params);
      }
      
      public static function sendXtNoReturnMessage(param1:String, param2:Object = null) : void
      {
         SocketClient.instance.sendXtMessage(ExtMap.getExtNameFromCmd(param1),param1,param2);
      }
      
      public static function sendActMessage(param1:int, param2:int, param3:Function, param4:int = 0, param5:Object = null, param6:Boolean = true, param7:Function = null, param8:Function = null, param9:HashMap = null, param10:Boolean = true) : void
      {
         var ih:IInteractHelper = null;
         var onRespond:Function = null;
         var activityId:int = param1;
         var actionId:int = param2;
         var callback:Function = param3;
         var changeSetId:int = param4;
         var params:Object = param5;
         var lockScreen:Boolean = param6;
         var diamondLimitCallback:Function = param7;
         var errorCallback:Function = param8;
         var ERROR_MESSAGE:HashMap = param9;
         var needShowErrorTips:Boolean = param10;
         onRespond = function(param1:Object):void
         {
            var _loc2_:int = 0;
            if(lockScreen)
            {
               Loading.close();
            }
            if(param1["$"] != null)
            {
               _loc2_ = parseInt(String(param1["$"]).split("-")[1]);
               if(_loc2_ == 42 || _loc2_ == 43)
               {
                  if(needShowErrorTips)
                  {
                     NewDialogWithCallback.showFailMessage(ResultConst.getResultConstById(_loc2_).desc,diamondLimitCallback);
                  }
                  doErrorCallBack(param1);
                  return;
               }
               if(ih.handleExtErrCode(param1))
               {
                  doErrorCallBack(param1);
                  return;
               }
            }
            if(param1.r != null && param1.r != ResultConst.SUCCESS.resultId)
            {
               if(needShowErrorTips)
               {
                  ih.handleErrCode(param1.r,ERROR_MESSAGE,param1);
               }
               doErrorCallBack(param1);
               return;
            }
            if(callback != null)
            {
               callback.apply(null,[param1]);
            }
         };
         var doErrorCallBack:Function = function(param1:Object):void
         {
            if(errorCallback != null)
            {
               errorCallback.apply(null,[param1]);
            }
         };
         ih = ServiceContainer.getService(IInteractHelper);
         if(lockScreen)
         {
            Loading.show();
         }
         ih.newAct(onRespond,activityId,actionId,changeSetId,params,lockScreen);
      }
      
      protected function requestForGetInfo(param1:String, param2:Array, param3:Boolean = true, param4:Object = null) : void
      {
         var onRespondedOfGetInfo:Function = null;
         var cmd:String = param1;
         var callbacks:Array = param2;
         var lockScreen:Boolean = param3;
         var reqParams:Object = param4;
         onRespondedOfGetInfo = function(param1:Object):void
         {
            var _loc2_:Function = null;
            for each(_loc2_ in callbacks)
            {
               switch(_loc2_.length)
               {
                  case 0:
                     _loc2_();
                     break;
                  case 1:
                     _loc2_(param1);
                     break;
                  default:
                     throw new Error("Invalid param length !");
               }
            }
         };
         if(cmd == null)
         {
            onRespondedOfGetInfo(null);
            return;
         }
         this.request(cmd,onRespondedOfGetInfo,reqParams,lockScreen);
      }
      
      protected function requestR(param1:String, param2:String, param3:Function, param4:Object = null, param5:Boolean = true, param6:HashMap = null, param7:Function = null) : void
      {
         var self:ClientXT = null;
         var completed:Boolean = false;
         var finish:Function = null;
         var onResponded:Function = null;
         var xtName:String = param1;
         var cmd:String = param2;
         var callback:Function = param3;
         var reqParams:Object = param4;
         var lockScreen:Boolean = param5;
         var errorMsgMap:HashMap = param6;
         var errorHandler:Function = param7;
         finish = function():void
         {
            if(completed)
            {
               return;
            }
            completed = true;
            _socketClient.removeEventListener(cmd,onResponded);
            if(lockScreen)
            {
               Loading.close();
            }
         };
         onResponded = function(param1:SocketClientEvent):void
         {
            var respData:Object;
            var resultCode:*;
            var evt:SocketClientEvent = param1;
            if(completed)
            {
               return;
            }
            respData = evt.params;
            if(!shouldAcceptResponse(cmd,reqParams,respData))
            {
               return;
            }
            finish();
            resultCode = respData[_keyOfResultCode];
            if(resultCode == null || resultCode == 1)
            {
               if(callback != null)
               {
                  try
                  {
                     if(callback.length >= 2)
                     {
                        callback.apply(null,[respData,reqParams[_keyOfChangeSetId]]);
                     }
                     else
                     {
                        callback.apply(null,[respData]);
                     }
                  }
                  catch(e:Error)
                  {
                     e.name = e.name + " @ " + getQualifiedClassName(self);
                     asyncThrowError(e);
                  }
               }
            }
            else if(!tryHandleBadResponse(respData))
            {
               _iHelper.handleErrCode(resultCode,errorMsgMap,respData);
            }
         };
         var tryHandleBadResponse:Function = function(param1:Object):Boolean
         {
            if(errorHandler != null)
            {
               return errorHandler.apply(null,[param1]);
            }
            return false;
         };
         self = this;
         completed = false;
         if(lockScreen)
         {
            Loading.show();
         }
         if(callback != null && callback.length >= 2)
         {
            reqParams = reqParams == null ? {} : reqParams;
            reqParams[this._keyOfChangeSetId] = this._iHelper.getNewChangeSetId();
         }
         this._socketClient.addEventListener(cmd,onResponded);
         if(this._requestCancellationSink != null)
         {
            this._requestCancellationSink(callback,finish);
         }
         if(completed)
         {
            return;
         }
         this._socketClient.sendXtMessage(xtName,cmd,reqParams);
      }
      
      protected function request(param1:String, param2:Function, param3:Object = null, param4:Boolean = true, param5:Function = null) : void
      {
         if(this._xtName == null)
         {
            this.requestR(ExtMap.getExtNameFromCmd(param1),param1,param2,param3,param4,this._errorMsgMap,param5);
         }
         else
         {
            this.requestR(this._xtName,param1,param2,param3,param4,this._errorMsgMap,param5);
         }
      }
      
      protected function shouldAcceptResponse(param1:String, param2:Object, param3:Object) : Boolean
      {
         if(param3.hasOwnProperty("_cmd"))
         {
            return param3["_cmd"] == param1;
         }
         return true;
      }
      
      private function asyncThrowError(param1:Error) : void
      {
         var timeOutId:int = 0;
         var e:Error = param1;
         timeOutId = int(setTimeout(function():void
         {
            clearTimeout(timeOutId);
            throw e;
         },0));
      }
   }
}

