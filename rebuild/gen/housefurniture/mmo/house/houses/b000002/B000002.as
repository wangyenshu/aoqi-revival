// LATER: decompiled from the live house/housefurnitureservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.house.houses.b000002
{
   import flash.display.DisplayObject;
   import mmo.common.EventUtil;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.farm.IFarmService;
   import mmo.interfaces.house.IHouseService;
   import mmo.interfaces.scene.SceneNames;
   import mmo.play.scene.SceneBase;
   
   public class B000002 extends SceneBase
   {
      
      public function B000002()
      {
         super(330,330);
      }
      
      override protected function onJoinRoom() : void
      {
         var _loc1_:String = "farm" + SceneNames.FARM;
         var _loc2_:DisplayObject = this.foreGround.getChildByName("et1");
         this.addEntrances(_loc2_,SceneNames.GRANGE,_loc1_);
         this.addHouseView();
         super.onJoinRoom();
      }
      
      private function addHouseView() : void
      {
         var farmService:IFarmService;
         var duoduoId:String;
         var et2:DisplayObject = null;
         et2 = backGround.getChildByName("et2");
         et2.visible = false;
         EventUtil.addEventListenerOnce(SocketClient.instance,"26_1_1",function(param1:SocketClientEvent):*
         {
            var houseId:int;
            var e:SocketClientEvent = param1;
            if(e.params.r != 1)
            {
               return;
            }
            houseId = int(e.params.uh.h);
            HouseRealViewCreator.instance.getView(houseId,function(param1:DisplayObject):*
            {
               if(backGround == null)
               {
                  return;
               }
               backGround.addChild(param1);
               var _loc2_:String = "farm" + SceneNames.FARM;
               addEntrances(et2,SceneNames.HOME,_loc2_,param1,onHitHouse);
            });
         });
         farmService = ServiceContainer.getService(IFarmService) as IFarmService;
         duoduoId = farmService.farmInfo.owner;
         SocketClient.instance.sendXtMessage("HouseExtension","26_1_1",{
            "un":duoduoId,
            "p":1
         });
      }
      
      private function onHitHouse(param1:String, param2:String) : void
      {
         var sceneName:String = param1;
         var locationName:String = param2;
         ServiceContainer.tryGetService(IHouseService,function onGetService(param1:IHouseService, param2:Object):void
         {
            var service:IHouseService = param1;
            var params:Object = param2;
            ServiceContainer.tryGetService(IFarmService,function onGetFarmService(param1:IFarmService, param2:Object):void
            {
               var _loc3_:String = param1.farmInfo.owner;
               service.loadHouse(_loc3_);
            });
         });
      }
      
      override protected function onLeaveRoom() : void
      {
         HouseRealViewCreator.instance.dispose();
      }
   }
}

