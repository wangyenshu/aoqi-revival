// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel.strategy
{
   import flash.display.DisplayObject;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.view.IMaterialViewLoader;
   import mmo.material.panel.MaterialPanelData;
   
   public class GetViewStrategy_NoAutoScale implements IGetViewStrategy
   {
      
      private var onGetView:Function;
      
      private var data:MaterialPanelData;
      
      public function GetViewStrategy_NoAutoScale()
      {
         super();
      }
      
      public function getView(param1:MaterialPanelData, param2:Function) : void
      {
         this.onGetView = param2;
         this.data = param1;
         var _loc3_:IMaterialViewLoader = ServiceContainer.getService("MaterialViewLoader") as IMaterialViewLoader;
         _loc3_.getView(param1.materialType,param1.mid,0,0,this.onLoadView);
      }
      
      private function onLoadView(param1:DisplayObject) : void
      {
         this.data.view = param1;
         var _loc2_:IMaterialFactory = ServiceContainer.getService("MaterialFactory") as IMaterialFactory;
         var _loc3_:IMaterialService = _loc2_.getService(this.data.materialType);
         this.data.mName = _loc3_.getMaterialById(this.data.mid).name;
         this.onGetView();
      }
   }
}

