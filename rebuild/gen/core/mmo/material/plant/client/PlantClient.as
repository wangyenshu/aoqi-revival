// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.plant.client
{
   import mmo.framework.comm.SocketClient;
   
   public class PlantClient
   {
      
      private static var instance:PlantClient;
      
      public static const cmdGetFarmAllInfo:String = "42_1";
      
      public static const cmdGetFarmGlobalInfo:String = "42_1g";
      
      public function PlantClient()
      {
         super();
      }
      
      public static function getInstance() : PlantClient
      {
         if(instance == null)
         {
            instance = new PlantClient();
         }
         return instance;
      }
      
      public function getFarmInfo(param1:String) : void
      {
         this.sendXtMessage(cmdGetFarmAllInfo,{"m":param1});
      }
      
      public function getFarmLevelInfo(param1:String) : void
      {
         this.sendXtMessage(cmdGetFarmGlobalInfo,{"m":param1});
      }
      
      private function sendXtMessage(param1:String, param2:Object) : void
      {
         SocketClient.instance.sendXtMessage("FarmExtension",param1,param2);
      }
   }
}

