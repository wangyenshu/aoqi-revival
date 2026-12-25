// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper
{
   import flash.display.SimpleButton;
   import mmo.common.DisplayUtil;
   import mmo.common.GlobalVariable;
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialogWithCallback;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.framework.comm.NewActivityClitent;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.battle.consts.BattleResultConst;
   import mmo.interfaces.controlbar.IControlBarService;
   import mmo.interfaces.icon.IIconService;
   import mmo.interfaces.material.ResultConst;
   import mmo.interfaces.nicknamecard.INickNameCard;
   import mmo.loader.common.datastructures.HashMap;
   
   public class InteractHelperUtil
   {
      
      public function InteractHelperUtil()
      {
         super();
      }
      
      public static function enabelHUD(param1:Boolean) : void
      {
         GlobalVariable.instance.setVar("enabelHUD",param1);
         var _loc2_:IControlBarService = ServiceContainer.getService(IControlBarService) as IControlBarService;
         var _loc3_:IIconService = ServiceContainer.getService("IconServiceRightTop") as IIconService;
         var _loc4_:IIconService = ServiceContainer.getService("IconServiceLeftTop") as IIconService;
         var _loc5_:IIconService = ServiceContainer.getService("IconServiceRightSide") as IIconService;
         if(param1)
         {
            _loc2_.showControlBar();
            _loc2_.showIconBar();
            _loc2_.addSideBar();
            _loc3_.refreash();
            _loc4_.refreash();
            _loc5_.refreash();
         }
         else
         {
            _loc2_.hideIconBar();
            _loc2_.hideControlBar();
            _loc2_.removeSideBar();
            _loc3_.clearAllIcon();
            _loc4_.clearAllIcon();
            _loc5_.clearAllIcon();
         }
      }
      
      public static function newAct(param1:Function, param2:int, param3:int, param4:int = 0, param5:Object = null, param6:Boolean = true, param7:HashMap = null, param8:Function = null, param9:Boolean = true) : void
      {
         var onAct:Function = null;
         var callback:Function = param1;
         var activityId:int = param2;
         var actionId:int = param3;
         var changeSetId:int = param4;
         var extObj:Object = param5;
         var lockScreen:Boolean = param6;
         var returnCode2ErrMsg:HashMap = param7;
         var failCallback:Function = param8;
         var showOtherBussinessErrMsgDialog:Boolean = param9;
         onAct = function(param1:SocketClientEvent):void
         {
            if(param1.params.cai != activityId)
            {
               return;
            }
            if(param1.params.ai != actionId)
            {
               return;
            }
            SocketClient.instance.removeEventListener(NewActivityClitent.cmdAct,onAct);
            if(lockScreen)
            {
               ProgressFullSprite.close();
            }
            handleServerParams(param1.params,callback,returnCode2ErrMsg,failCallback,showOtherBussinessErrMsgDialog);
         };
         if(lockScreen)
         {
            ProgressFullSprite.show(false);
         }
         SocketClient.instance.addEventListener(NewActivityClitent.cmdAct,onAct);
         NewActivityClitent.instance.act(activityId,actionId,changeSetId,extObj);
      }
      
      private static function handleServerParams(param1:Object, param2:Function, param3:HashMap = null, param4:Function = null, param5:Boolean = true) : void
      {
         if(param4 == null)
         {
            applyCallbackWithParams(param2,param1);
         }
         else if(handleErrCode(param1.r,param3,param1,null,param4,param5))
         {
            applyCallbackWithParams(param2,param1);
         }
      }
      
      private static function applyCallbackWithParams(param1:Function, param2:Object) : void
      {
         if(param1 != null)
         {
            if(param1.length == 1)
            {
               param1.apply(null,[param2]);
            }
            else
            {
               if(param1.length != 0)
               {
                  throw new Error("callback argument number is not right!");
               }
               param1.apply();
            }
         }
      }
      
      public static function handleErrCode(param1:int, param2:HashMap = null, param3:Object = null, param4:String = null, param5:Function = null, param6:Boolean = true) : Boolean
      {
         var onCallbackWrapper:Function = null;
         var errMsg:String = null;
         var rc:ResultConst = null;
         var errorDescPrefix:String = null;
         var res:int = param1;
         var returnCode2ErrMsg:HashMap = param2;
         var params:Object = param3;
         var descPrefix:String = param4;
         var callBack:Function = param5;
         var showOtherBussinessErrMsgDialog:Boolean = param6;
         onCallbackWrapper = function():void
         {
            applyCallbackWithParams(callBack,params);
         };
         if(res == 1)
         {
            return true;
         }
         if(handleExtErrCode(params,onCallbackWrapper))
         {
            return false;
         }
         if(returnCode2ErrMsg != null && Boolean(returnCode2ErrMsg.containsKey(res)))
         {
            errMsg = returnCode2ErrMsg.getValue(res);
            NewDialogWithCallback.showFailMessage(errMsg,onCallbackWrapper);
         }
         else
         {
            rc = ResultConst.getResultConstById(res);
            if(rc != null)
            {
               NewDialogWithCallback.showFailMessage(rc.desc,onCallbackWrapper);
            }
            else if(showOtherBussinessErrMsgDialog)
            {
               errorDescPrefix = descPrefix == null ? "出错:" : descPrefix;
               if(ActUtil.isDebug())
               {
                  if(descPrefix == null)
                  {
                     if(params.hasOwnProperty("ai"))
                     {
                        errorDescPrefix = "【" + params["ai"] + "】出错:";
                     }
                     else
                     {
                        errorDescPrefix = "【" + params["_cmd"] + "】出错:";
                     }
                  }
                  else
                  {
                     errorDescPrefix = descPrefix;
                  }
               }
               NewDialogWithCallback.showFailMessage(errorDescPrefix + res,onCallbackWrapper);
            }
            else
            {
               onCallbackWrapper();
            }
         }
         return false;
      }
      
      public static function handleExtErrCode(param1:Object, param2:Function = null) : Boolean
      {
         var _loc4_:String = null;
         var _loc5_:Array = null;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:Array = null;
         var _loc9_:int = 0;
         var _loc10_:INickNameCard = null;
         var _loc11_:ResultConst = null;
         var _loc12_:BattleResultConst = null;
         var _loc3_:Boolean = false;
         if(param1 != null && param1.$ != null)
         {
            _loc4_ = String(param1.$);
            _loc5_ = _loc4_.split("#");
            for each(_loc6_ in _loc5_)
            {
               _loc7_ = parseInt(_loc6_.split("-")[0]);
               _loc8_ = (_loc6_.split("-")[1] as String).split(",");
               switch(_loc7_)
               {
                  case 1:
                     for each(_loc9_ in _loc8_)
                     {
                        if(_loc9_ == ResultConst.NICKNAME_CARD_EXCEED_MAX_QUANTITY.resultId)
                        {
                           _loc10_ = ServiceContainer.getService(INickNameCard);
                           _loc3_ = true;
                           _loc10_.showDeleteCardPanel();
                        }
                        else
                        {
                           _loc11_ = ResultConst.getResultConstById(_loc9_);
                           if(_loc11_ != null)
                           {
                              _loc3_ = true;
                              NewDialogWithCallback.showFailMessage(_loc11_.desc,param2);
                           }
                        }
                     }
                     break;
                  case 2:
                     for each(_loc9_ in _loc8_)
                     {
                        _loc12_ = BattleResultConst.getResultConstById(_loc9_);
                        if(_loc12_ != null)
                        {
                           _loc3_ = true;
                           NewDialogWithCallback.showFailMessage(_loc12_.desc,param2);
                        }
                     }
               }
            }
         }
         return _loc3_;
      }
      
      public static function clearFiltersWithTips(param1:*, param2:String) : void
      {
         TipsManager.getInstance().removeTips(param1);
         DisplayUtil.clearFilters(param1);
         if(param1 as SimpleButton)
         {
            param1.enabled = true;
         }
         else
         {
            param1.mouseChildren = true;
         }
         if(param2 != null && param2 != "")
         {
            TipsManager.getInstance().addTips(param1,param2);
         }
      }
      
      public static function applyGrayWithTips(param1:*, param2:String) : void
      {
         TipsManager.getInstance().removeTips(param1);
         DisplayUtil.applyGray(param1);
         if(param1 as SimpleButton)
         {
            param1.enabled = false;
         }
         else
         {
            param1.mouseChildren = false;
         }
         if(param2 != null && param2 != "")
         {
            TipsManager.getInstance().addTips(param1,param2);
         }
      }
   }
}

