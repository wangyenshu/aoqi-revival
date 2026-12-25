// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.exchange
{
   import mmo.common.ProgressFullSprite;
   import mmo.common.dialog.NewDialog;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.material.ResultConst;
   
   public class ExchangeUtil
   {
      
      private static const MATERIAL_EXTENSION:String = "MaterialExtension";
      
      private static const CMD_EXCHANGE:String = "3_3_5";
      
      private static const CMD_GetDuiHuanCount:String = "3_3_6";
      
      public function ExchangeUtil()
      {
         super();
      }
      
      public static function onGetExchangeInfo(param1:Array, param2:Function) : *
      {
         var getExchangeInfoRsp:Function = null;
         var formulaIds:Array = param1;
         var callback:Function = param2;
         getExchangeInfoRsp = function(param1:SocketClientEvent):void
         {
            SocketClient.instance.removeEventListener(CMD_GetDuiHuanCount,getExchangeInfoRsp);
            callback.apply(null,[param1.params.c]);
         };
         SocketClient.instance.addEventListener(CMD_GetDuiHuanCount,getExchangeInfoRsp);
         SocketClient.instance.sendXtMessage(MATERIAL_EXTENSION,CMD_GetDuiHuanCount,{"fi":formulaIds});
      }
      
      public static function onFormulaExchange(param1:int, param2:int, param3:Function, param4:int = 1, param5:String = "兑换", param6:Object = null) : *
      {
         var onFormulaExchangeRsp:Function = null;
         var extraString:String = null;
         var formulaId:int = param1;
         var changeSetId:int = param2;
         var callback:Function = param3;
         var num:int = param4;
         var exchangeTips:String = param5;
         var exParams:Object = param6;
         onFormulaExchangeRsp = function(param1:SocketClientEvent):void
         {
            ProgressFullSprite.close();
            SocketClient.instance.removeEventListener(CMD_EXCHANGE,onFormulaExchangeRsp);
            if(param1.params.r != 1)
            {
               handleonExchangeError(param1.params.r,exchangeTips);
               return;
            }
            callback.apply();
         };
         if(exParams == null || !exParams.hasOwnProperty("es") || exParams["es"] == null)
         {
            ProgressFullSprite.show();
            SocketClient.instance.addEventListener(CMD_EXCHANGE,onFormulaExchangeRsp);
            SocketClient.instance.sendXtMessage(MATERIAL_EXTENSION,CMD_EXCHANGE,{
               "fi":formulaId,
               "ci":changeSetId,
               "n":num
            });
         }
         else
         {
            extraString = exParams.hasOwnProperty("es") ? exParams["es"] : null;
            ProgressFullSprite.show();
            SocketClient.instance.addEventListener(CMD_EXCHANGE,onFormulaExchangeRsp);
            SocketClient.instance.sendXtMessage(MATERIAL_EXTENSION,CMD_EXCHANGE,{
               "fi":formulaId,
               "ci":changeSetId,
               "n":num,
               "es":extraString
            });
         }
      }
      
      private static function handleonExchangeError(param1:int, param2:String) : void
      {
         var _loc3_:ResultConst = null;
         switch(param1)
         {
            case 10:
               NewDialog.showFailMessage("该物品超过最大拥有量，不能" + param2 + "了！");
               break;
            case 11:
            case 47:
               NewDialog.showFailMessage("该物品超过每日获得上限，不能" + param2 + "了！");
               break;
            case 12:
               NewDialog.showFailMessage("该物品超过最大拥有量和每日上限，不能" + param2 + "了！");
               break;
            case 13:
               NewDialog.showFailMessage("该物品超过每月获得上限，不能" + param2 + "了！");
               break;
            default:
               _loc3_ = ResultConst.getResultConstById(param1);
               if(_loc3_ != null && _loc3_.resultId != ResultConst.SUCCESS.resultId)
               {
                  NewDialog.showFailMessage(_loc3_.desc);
               }
               else
               {
                  NewDialog.showFailMessage("" + param2 + "失败" + param1);
               }
         }
      }
   }
}

