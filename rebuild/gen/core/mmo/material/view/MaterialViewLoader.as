// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.view
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.MaterialServiceEvent;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.view.IMaterialViewLoader;
   
   public class MaterialViewLoader extends EventDispatcher implements IMaterialViewLoader
   {
      
      public function MaterialViewLoader()
      {
         super();
      }
      
      public function getView(param1:int, param2:int, param3:int = 0, param4:int = 0, param5:Function = null) : MaterialViewContainer
      {
         var _view:MaterialViewContainer = null;
         var onGetView:Function = null;
         var materialType:int = param1;
         var mid:int = param2;
         var width:int = param3;
         var height:int = param4;
         var callback:Function = param5;
         var materialService:IMaterialService = ServiceContainer.getMaterialService(materialType);
         if(materialService == null)
         {
            throw new Error("No service for material type: " + materialType);
         }
         _view = materialService.getView(mid,width,height,false);
         onGetView = function(param1:MaterialServiceEvent):*
         {
            _view.removeEventListener(MaterialServiceEvent.onGetView,onGetView);
            DisplayUtil.scaleDisplay(_view,width,height);
            if(callback != null)
            {
               callback.apply(null,[_view]);
            }
         };
         _view.addEventListener(MaterialServiceEvent.onGetView,onGetView);
         _view.startLoad();
         return _view;
      }
      
      public function setView(param1:Sprite, param2:int, param3:int, param4:ApplicationDomain = null, param5:Object = null) : void
      {
         var _loc6_:IMaterialService = ServiceContainer.getMaterialService(param2);
         if(_loc6_ == null)
         {
            throw new Error("No service for material type: " + param2);
         }
         _loc6_.setView(param1,param3,param4,param5);
      }
   }
}

