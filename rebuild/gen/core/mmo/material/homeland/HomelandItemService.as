// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.homeland
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.AbstractMaterialService;
   import mmo.interfaces.material.IGetMaterialDataService;
   import mmo.interfaces.material.Material;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.MaterialViewContainer;
   import mmo.interfaces.material.UserMaterial;
   import mmo.interfaces.material.homelanditems.HomelandItem;
   import mmo.interfaces.material.homelanditems.IHomelandItemService;
   
   public class HomelandItemService extends AbstractMaterialService implements IHomelandItemService
   {
      
      private static const data:Object = {
         "3_63":new HomelandItem(63,133,"H05战斗机","decorate_normal",0,0,false,999999,false,999999,""),
         "3_64":new HomelandItem(64,133,"AFX直升机","decorate_normal",0,0,false,999999,false,999999,""),
         "3_65":new HomelandItem(65,133,"复古小飞机","decorate_normal",0,0,false,999999,false,999999,""),
         "3_66":new HomelandItem(66,133,"欢乐热气球","decorate_normal",0,0,false,999999,false,999999,""),
         "3_67":new HomelandItem(67,133,"荷兰小风车","decorate_normal",0,0,false,999999,false,999999,""),
         "3_68":new HomelandItem(68,133,"小诺垂钓","decorate_normal",0,0,false,999999,false,999999,""),
         "3_69":new HomelandItem(69,133,"阿瑞戏水","decorate_normal",0,0,false,999999,false,999999,""),
         "3_70":new HomelandItem(70,133,"小天糖果店","decorate_normal",0,0,false,999999,false,999999,""),
         "3_71":new HomelandItem(71,133,"阿修小营寨","decorate_normal",0,0,false,999999,false,999999,"")
      };
      
      public function HomelandItemService()
      {
         super();
      }
      
      override public function init() : void
      {
         this.initItems();
         this.initMyItems();
      }
      
      private function initItems() : void
      {
         this.materialsMap = data;
      }
      
      private function initMyItems() : void
      {
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Material = null;
         var _loc8_:UserMaterial = null;
         var _loc1_:IGetMaterialDataService = ServiceContainer.getService(IGetMaterialDataService) as IGetMaterialDataService;
         var _loc2_:Array = _loc1_.getMaterialData(MaterialTypes.HOMELAND_ITEM) as Array;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = int(_loc3_.i);
            _loc5_ = int(_loc3_.n);
            _loc6_ = int(_loc3_.uq);
            _loc7_ = this.getMaterialById(_loc4_ * 10000 + _loc5_);
            if(_loc7_ == null)
            {
               throw new Error("没有 " + _loc4_);
            }
            _loc8_ = new UserMaterial(_loc7_,this.materialType,1,_loc6_);
            this.addMyMaterial(_loc8_);
         }
         this.onInited();
      }
      
      override public function get materialType() : int
      {
         return MaterialTypes.HOMELAND_ITEM;
      }
      
      override public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         var _loc4_:Material = this.getMaterialById(param1);
         if(_loc4_ == null)
         {
            throw new Error("invalidate material id:" + param1);
         }
         return new UserMaterial(_loc4_,this.materialType,param2,param3);
      }
      
      public function getHomelandItemById(param1:int) : HomelandItem
      {
         var _loc2_:int = param1 / 10000;
         var _loc3_:* = param1 % 10000;
         var _loc4_:String = "" + _loc2_ + "_" + _loc3_;
         return data[_loc4_] as HomelandItem;
      }
      
      override public function getMaterialById(param1:int) : Material
      {
         var _loc2_:int = param1 / 10000;
         var _loc3_:* = param1 % 10000;
         var _loc4_:String = "" + _loc2_ + "_" + _loc3_;
         return data[_loc4_] as Material;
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
         var viewCreator:HomelandItemCreator = new HomelandItemCreator();
         return viewCreator.getView(materialId,onGetView,this,width,height,autoLoad,domain);
      }
      
      override public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         var _loc5_:HomelandItemCreator = new HomelandItemCreator();
         return _loc5_.getView2D(param1,param2,param3,param4);
      }
      
      override public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         var _loc5_:HomelandItemCreator = new HomelandItemCreator();
         _loc5_.setView(param1,param2,null,this,param3);
      }
   }
}

