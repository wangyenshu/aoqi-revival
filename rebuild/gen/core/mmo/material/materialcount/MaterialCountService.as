// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.materialcount
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.materialcount.IMaterialCountService;
   import mmo.interfaces.material.materialcount.MaterialCountEvent;
   import mmo.interfaces.material.materialcount.UserMaterialCount;
   import mmo.material.client.MaterialClient;
   import mmo.util.constants.EventListenerPriority;
   
   public class MaterialCountService extends AbstractMaterialService implements IMaterialCountService
   {
      
      public function MaterialCountService()
      {
         super();
      }
      
      public function switchUserMCount(param1:int, param2:Boolean) : void
      {
         SocketClient.instance.addEventListener(MaterialClient.cmdSwitchUserMCount,this.onSwitchMc);
         MaterialClient.instance.switchUserMCount(param1,param2);
      }
      
      override public function init() : void
      {
         this.initMc();
         this.initMyMc();
         this.initListener();
      }
      
      public function initListener() : void
      {
         SocketClient.instance.addEventListener(MaterialClient.onUserMCountOpenChanged,this.onUserMCChange,false,EventListenerPriority.FIVE);
         this.onInited();
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
      }
      
      private function onUserMCChange(param1:SocketClientEvent) : void
      {
         this.setUserMaterialState(param1.params);
      }
      
      private function setUserMaterialState(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         if(param1.o != null && param1.o != "")
         {
            _loc2_ = param1.o;
            _loc3_ = _loc2_.split(",");
            for each(_loc4_ in _loc3_)
            {
               UserMaterialCount(getMyMaterialById(_loc4_)).isOpen = true;
            }
         }
         if(param1.c != null && param1.c != "")
         {
            _loc2_ = param1.c;
            _loc3_ = _loc2_.split(",");
            for each(_loc4_ in _loc3_)
            {
               UserMaterialCount(getMyMaterialById(_loc4_)).isOpen = false;
            }
         }
         this.dispatchEvent(new MaterialCountEvent(MaterialCountEvent.MATERIAL_COUNT_CHANGE,param1));
      }
      
      private function onSwitchMc(param1:SocketClientEvent) : void
      {
         SocketClient.instance.removeEventListener(MaterialClient.cmdSwitchUserMCount,this.onSwitchMc);
         if(param1.params.r == 1)
         {
            this.setUserMaterialState(param1.params);
         }
         this.dispatchEvent(new MaterialCountEvent(MaterialCountEvent.MATERIAL_COUNT_SWITCH_RESULT,param1.params));
      }
      
      public function initMc() : void
      {
         var _loc1_:String = "mmo.materialdata.MaterialCountData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.materialsMap = _loc2_["data"];
      }
      
      public function initMyMc() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Material = null;
         var _loc7_:UserMaterialCount = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.MATERIAL_COUNT) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = this.getMaterialById(_loc4_);
            if(_loc6_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc7_ = new UserMaterialCount(_loc6_,_loc5_,0,_loc3_.o);
            this.addMyMaterial(_loc7_);
         }
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.MATERIAL_COUNT;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserMaterialCount(_loc4_,param2);
      }
      
      override public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         var materialId:int = param1;
         var width:int = param2;
         var height:int = param3;
         var autoLoad:Boolean = param4;
         var domain:ApplicationDomain = param5;
         var onGetView:Function = function(param1:MaterialViewContainer):*
         {
            this.onGetView(materialId,param1);
         };
         var viewCreator:MaterialCountViewCreator = new MaterialCountViewCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:MaterialCountViewCreator = new MaterialCountViewCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:MaterialCountViewCreator = new MaterialCountViewCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

