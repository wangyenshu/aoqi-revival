// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel.strategy
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.view.IMaterialViewLoader;
   import mmo.material.panel.MaterialPanelData;
   
   public class GetEquipmentStrategy implements IGetViewStrategy
   {
      
      public function GetEquipmentStrategy()
      {
         super();
      }
      
      public function getView(param1:MaterialPanelData, param2:Function) : void
      {
         var defineId:int = 0;
         var service:IMaterialService = null;
         var data:MaterialPanelData = param1;
         var onGetView:Function = param2;
         defineId = Math.ceil(data.mid);
         var materialFactory:IMaterialFactory = ServiceContainer.getService(IMaterialFactory) as IMaterialFactory;
         service = materialFactory.getService(data.materialType);
         var mvl:IMaterialViewLoader = ServiceContainer.getService("MaterialViewLoader") as IMaterialViewLoader;
         mvl.getView(data.materialType,defineId,0,0,function(param1:MaterialViewContainer):void
         {
            data.view = param1;
            data.mName = service.getMaterialById(defineId).name;
            onGetView();
         });
      }
   }
}

