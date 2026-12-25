// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.controller
{
   import mmo.common.utils.dt.ClientXT;
   import mmo.framework.comm.SocketClientEvent;
   
   public class Pcv4Client extends ClientXT
   {
      
      private static const cmdGetInfo:String = "2_35_0";
      
      private static const onRacesAdded:String = "2_35_A";
      
      private static const onRacesDec:String = "2_35_B";
      
      private static const CMD_ADD:String = "3_10001";
      
      public var onRaceIdsAdded:Function = null;
      
      public var onRaceIdsRemoved:Function = null;
      
      public function Pcv4Client()
      {
         super();
         this._socketClient.addEventListener(onRacesAdded,this.onRacesAddedResp);
         this._socketClient.addEventListener(onRacesDec,this.onRacesDecResp);
      }
      
      private function onRacesAddedResp(param1:SocketClientEvent) : void
      {
         if(this.onRaceIdsAdded != null)
         {
            this.onRaceIdsAdded(param1.params);
         }
      }
      
      private function onRacesDecResp(param1:SocketClientEvent) : void
      {
         if(this.onRaceIdsRemoved != null)
         {
            this.onRaceIdsRemoved(param1.params);
         }
      }
      
      public function getInfo(... rest) : void
      {
         requestForGetInfo(cmdGetInfo,rest);
      }
      
      public function insertPet(param1:int, param2:int) : void
      {
         var raceId:int = param1;
         var level:int = param2;
         request(CMD_ADD,function(param1:Object):*
         {
         },{"param":"100:" + raceId + ":" + level},false);
      }
      
      public function dispose() : void
      {
         this._socketClient.removeEventListener(onRacesAdded,this.onRacesAddedResp);
         this._socketClient.removeEventListener(onRacesDec,this.onRacesDecResp);
         this.onRaceIdsAdded = null;
         this.onRaceIdsRemoved = null;
      }
   }
}

