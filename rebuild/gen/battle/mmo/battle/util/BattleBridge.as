// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.util
{
   import flash.external.ExternalInterface;
   
   public class BattleBridge
   {
      
      private static var sPopupDialogSequence:uint = 0;
      
      public static const POPUP_DIALOG_TYPE_MESSAGE:String = "message";
      
      public static const POPUP_DIALOG_TYPE_CONFIRM:String = "confirm";
      
      public static const POPUP_DIALOG_TYPE_SUCCEED:String = "succeed";
      
      public static const POPUP_DIALOG_TYPE_FAIL:String = "fail";
      
      public static const CACHE_ACTION_MODE_NOTHING:int = 0;
      
      public static const CACHE_ACTION_MODE_LEVEL_1:int = 1;
      
      public static const CACHE_ACTION_MODE_LEVEL_2:int = 2;
      
      public static const CACHE_ACTION_MODE_LEVEL_3:int = 3;
      
      public function BattleBridge()
      {
         super();
      }
      
      public static function getCacheActionMode() : int
      {
         var value:* = undefined;
         var mode:int = 0;
         if(!ExternalInterface.available)
         {
            return BattleBridge.CACHE_ACTION_MODE_NOTHING;
         }
         try
         {
            value = ExternalInterface.call("getCacheActionMode");
            if(typeof value != "number")
            {
               return BattleBridge.CACHE_ACTION_MODE_NOTHING;
            }
            mode = int(value);
            if(value === mode && mode >= BattleBridge.CACHE_ACTION_MODE_NOTHING && mode <= BattleBridge.CACHE_ACTION_MODE_LEVEL_3)
            {
               return mode;
            }
         }
         catch(error:Error)
         {
         }
         return BattleBridge.CACHE_ACTION_MODE_NOTHING;
      }
      
      public static function notifyBattleMusicStarted() : void
      {
         if(!ExternalInterface.available)
         {
            return;
         }
         try
         {
            ExternalInterface.call("battleMusicStarted");
         }
         catch(error:Error)
         {
         }
      }
      
      public static function isLoadingProgressHandled() : Boolean
      {
         if(!ExternalInterface.available)
         {
            return false;
         }
         try
         {
            return ExternalInterface.call("isLoadingProgressHandled") === true;
         }
         catch(error:Error)
         {
         }
         return false;
      }
      
      public static function setLoadingProgress(param1:Object) : Boolean
      {
         if(!ExternalInterface.available)
         {
            return false;
         }
         try
         {
            return ExternalInterface.call("setLoadingProgress",param1) === true;
         }
         catch(error:Error)
         {
         }
         return false;
      }
      
      public static function isPopupDialogHandled() : Boolean
      {
         if(!ExternalInterface.available)
         {
            return false;
         }
         try
         {
            return ExternalInterface.call("isPopupDialogHandled") === true;
         }
         catch(error:Error)
         {
         }
         return false;
      }
      
      public static function showPopupDialog(param1:String, param2:String, param3:Function) : Boolean
      {
         var accepted:Boolean;
         var callbackName:String = null;
         var settled:Boolean = false;
         var type:String = param1;
         var message:String = param2;
         var onResult:Function = param3;
         if(type != BattleBridge.POPUP_DIALOG_TYPE_MESSAGE && type != BattleBridge.POPUP_DIALOG_TYPE_CONFIRM && type != BattleBridge.POPUP_DIALOG_TYPE_SUCCEED && type != BattleBridge.POPUP_DIALOG_TYPE_FAIL)
         {
            return false;
         }
         if(message == null || onResult == null || !BattleBridge.isPopupDialogHandled())
         {
            return false;
         }
         callbackName = "battlePopupDialogResult_" + ++BattleBridge.sPopupDialogSequence;
         settled = false;
         accepted = false;
         try
         {
            ExternalInterface.addCallback(callbackName,function(param1:*):void
            {
               if(settled)
               {
                  return;
               }
               settled = true;
               try
               {
                  ExternalInterface.addCallback(callbackName,null);
               }
               catch(cleanupError:Error)
               {
               }
               if(param1 is Boolean)
               {
                  onResult(param1);
               }
            });
            accepted = ExternalInterface.call("showPopupDialog",type,message,callbackName) === true;
         }
         catch(error:Error)
         {
         }
         if(!accepted)
         {
            settled = true;
            try
            {
               ExternalInterface.addCallback(callbackName,null);
            }
            catch(cleanupError:Error)
            {
            }
         }
         return accepted;
      }
      
      public static function isBattleMessageHandled() : Boolean
      {
         var messageHandled:Boolean;
         if(!ExternalInterface.available)
         {
            return false;
         }
         messageHandled = false;
         try
         {
            messageHandled = ExternalInterface.call("isBattleMessageHandled") === true;
         }
         catch(error:Error)
         {
            messageHandled = false;
         }
         return messageHandled;
      }
      
      public static function sendBattleMessage(param1:String) : void
      {
         var message:String = param1;
         try
         {
            ExternalInterface.call("sendBattleMessage",message);
         }
         catch(error:Error)
         {
         }
      }
   }
}

