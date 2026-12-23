// LATER: decompiled from the live library_socketclient.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.framework.comm
{
   import flash.utils.ByteArray;
   import flash.utils.setTimeout;
   import mmo.util.constants.EventListenerPriority;
   
   public class NewActivityClitent
   {
      
      private static var extensionName:String = "ConfigurableActivityExtension";
      
      public static const getDataActivityId:int = 999999;
      
      public static const getDataActionId:int = 0;
      
      public static const cmdAct:String = "1007_1";
      
      public static const instance:NewActivityClitent = new NewActivityClitent();
      
      private var dataObj:Object;
      
      public function NewActivityClitent()
      {
         super();
      }
      
      public function act(param1:int, param2:int, param3:int = 0, param4:Object = null) : void
      {
         var activityId:int = param1;
         var actionId:int = param2;
         var changeSetId:int = param3;
         var extObj:Object = param4;
         if(activityId == getDataActivityId && actionId == getDataActionId)
         {
            if(this.dataObj == null)
            {
               SocketClient.instance.addEventListener(cmdAct,this.onGetData,false,EventListenerPriority.THREE);
               this.sendMsg(cmdAct,{
                  "cai":activityId,
                  "ai":actionId,
                  "ci":changeSetId,
                  "ip":extObj
               });
            }
            else
            {
               setTimeout(function():void
               {
                  SocketClient.instance.dispatchEvent(new SocketClientEvent(cmdAct,dataObj));
               },10);
            }
            return;
         }
         this.sendMsg(cmdAct,{
            "cai":activityId,
            "ai":actionId,
            "ci":changeSetId,
            "ip":extObj
         });
      }
      
      private function onGetData(param1:SocketClientEvent) : void
      {
         var _loc2_:ByteArray = null;
         if(param1.params.cai == getDataActivityId)
         {
            SocketClient.instance.removeEventListener(cmdAct,this.onGetData);
            _loc2_ = new ByteArray();
            _loc2_.writeObject(param1.params);
            _loc2_.position = 0;
            this.dataObj = _loc2_.readObject();
         }
      }
      
      private function sendMsg(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage(extensionName,param1,param2);
      }
   }
}

