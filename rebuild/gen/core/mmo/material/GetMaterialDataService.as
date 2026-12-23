// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material
{
   import flash.events.EventDispatcher;
   import mmo.common.GlobalVariable;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.material.client.MaterialClient;
   
   public class GetMaterialDataService extends EventDispatcher implements IGetMaterialDataService
   {
      
      private var allDataObj:Object;
      
      public function GetMaterialDataService()
      {
         super();
      }
      
      public function init() : void
      {
         if(GlobalVariable.instance.getVar(MaterialClient.cmdLoadAllUserMaterialData) == null)
         {
            SocketClient.instance.addEventListener(MaterialClient.cmdLoadAllUserMaterialData,this.onGetData);
         }
         else
         {
            this.onGetData(GlobalVariable.instance.getVar(MaterialClient.cmdLoadAllUserMaterialData) as SocketClientEvent);
            GlobalVariable.instance.remove(MaterialClient.cmdLoadAllUserMaterialData);
         }
      }
      
      private function onGetData(param1:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener(MaterialClient.cmdLoadAllUserMaterialData,this.onGetData);
         this.allDataObj = param1.params;
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
      }
      
      public function getMaterialData(param1:int) : Object
      {
         if(this.allDataObj == null)
         {
            throw new Error("还没有获得服务器的物品数据！！");
         }
         return this.allDataObj[param1.toString()];
      }
   }
}

