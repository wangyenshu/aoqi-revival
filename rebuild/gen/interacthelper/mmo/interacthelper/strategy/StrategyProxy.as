// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.strategy
{
   import mmo.common.dialog.NewDialog;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   
   public class StrategyProxy
   {
      
      public function StrategyProxy()
      {
         super();
      }
      
      public static function openConfigStrategy(param1:int, param2:Object = null, param3:Boolean = false) : void
      {
         var onRspn:Function;
         var interactHelper:IInteractHelper = null;
         var teamId:int = param1;
         var info:Object = param2;
         var showTOGetPet:Boolean = param3;
         if(info == null)
         {
            info = {};
         }
         if(info.f == null)
         {
            onRspn = function(param1:Object):void
            {
               if(param1.teaminfo == null)
               {
                  NewDialog.showMessage("秘籍配置错误：没有" + teamId);
                  return;
               }
               info.f = param1.teaminfo;
               new StrategyPanel(info,false,showTOGetPet).show();
            };
            interactHelper = ServiceContainer.getService(IInteractHelper);
            interactHelper.sendXtMsgWithCallback("PJXExtension","2_3_6",onRspn,{"ti":teamId});
         }
         else
         {
            new StrategyPanel(info,false,showTOGetPet).show();
         }
      }
      
      public static function showStrategy(param1:int) : void
      {
         var onRspn:Function = null;
         var teamId:int = param1;
         onRspn = function(param1:Object):void
         {
            if(param1.rf != null)
            {
               new StrategyPanel(param1.rf).show();
            }
            else
            {
               NewDialog.showMessage("还没有通关阵型哦！快来成为第一人吧！");
            }
         };
         sendXtMessage(teamId,onRspn);
      }
      
      private static function sendXtMessage(param1:int, param2:Function = null) : void
      {
         var _loc3_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         _loc3_.sendXtMsgWithCallback("RecommendExtension","99_2",param2,{"ti":param1});
      }
   }
}

