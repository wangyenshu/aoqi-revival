// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.goods
{
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import flash.utils.getDefinitionByName;
   import mmo.common.DateUtil;
   import mmo.interfaces.material.goods.Goods;
   import mmo.interfaces.material.goods.IGoodsService;
   
   public class GoodsService extends EventDispatcher implements IGoodsService
   {
      
      private static const SPECIAL_DAYS_CONFIG:Array = ["2017:09:29","2017:10:13"];
      
      private static const SPECIAL_DAYS_DATA:Object = {
         "19_21":new Goods(19,21,0,0,0,299,299,299,"",0,0,1,""),
         "19_22":new Goods(19,22,0,0,0,299,299,299,"",0,0,1,"")
      };
      
      private var data:Object;
      
      private var updateMap:Object = null;
      
      public function GoodsService()
      {
         var _loc4_:Class = null;
         super();
         var _loc1_:String = "mmo.materialdata.GoodsData";
         var _loc2_:Class = getDefinitionByName(_loc1_) as Class;
         this.data = _loc2_["data"];
         var _loc3_:String = "mmo.materialdata.update.GoodsData_Update";
         if(ApplicationDomain.currentDomain.hasDefinition(_loc3_))
         {
            _loc4_ = getDefinitionByName(_loc3_) as Class;
            this.updateMap = _loc4_["data"];
         }
      }
      
      public function getGoodsMap() : Object
      {
         this.updateMaterialMap();
         return this.data;
      }
      
      private function updateMaterialMap() : void
      {
         var _loc1_:Goods = null;
         if(this.updateMap == null)
         {
            return;
         }
         for each(_loc1_ in this.updateMap)
         {
            this.data[_loc1_.type + "_" + _loc1_.materialId] = _loc1_;
         }
      }
      
      public function getGoods(param1:int, param2:int) : Goods
      {
         if(this.checkSpecialDay() && SPECIAL_DAYS_DATA[param1 + "_" + param2] != null)
         {
            return SPECIAL_DAYS_DATA[param1 + "_" + param2];
         }
         if(this.updateMap != null && this.updateMap[param1 + "_" + param2] != null)
         {
            return this.updateMap[param1 + "_" + param2];
         }
         return this.data[param1 + "_" + param2];
      }
      
      private function checkSpecialDay() : Boolean
      {
         var _loc1_:Date = DateUtil.getServerTime();
         var _loc2_:Array = SPECIAL_DAYS_CONFIG[0].split(":");
         var _loc3_:Date = new Date(_loc2_[0],int(_loc2_[1]) - 1,_loc2_[2]);
         var _loc4_:Array = SPECIAL_DAYS_CONFIG[1].split(":");
         var _loc5_:Date = new Date(_loc4_[0],int(_loc4_[1]) - 1,_loc4_[2]);
         if(_loc1_.time > _loc3_.time && _loc1_.time < _loc5_.time)
         {
            return true;
         }
         return false;
      }
      
      public function checkBuyGoods(param1:int, param2:int, param3:int) : Boolean
      {
         return true;
      }
   }
}

