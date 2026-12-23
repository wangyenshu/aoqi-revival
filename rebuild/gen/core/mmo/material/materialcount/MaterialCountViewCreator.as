// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.materialcount
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.MaterialTypeIdData;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.materialcount.IMaterialCountService;
   import mmo.interfaces.material.materialcount.MaterialCount;
   import mmo.material.ViewCreatorBase;
   import mmo.material.clothes.ClothesViewCreator;
   import mmo.material.item.ItemViewCreator;
   import mmo.material.money.MoneyViewCreator;
   import mmo.material.petegg.PetEggViewCreator;
   import mmo.material.shootcard.ShootCardViewCreator;
   
   public class MaterialCountViewCreator extends ViewCreatorBase
   {
      
      private var _mcService:IMaterialCountService;
      
      public function MaterialCountViewCreator()
      {
         super(MaterialTypes.MATERIAL_COUNT);
         this._mcService = ServiceContainer.getService(IMaterialCountService) as IMaterialCountService;
         this.viewPrefix = "mmo.materialcount.icon";
         this.viewUrl = "materialcounticon/mcicon";
      }
      
      override public function getClassName(param1:int) : String
      {
         return this.getStr(viewPrefix,param1);
      }
      
      override public function getFileName(param1:int) : String
      {
         return this.getStr(viewUrl,param1);
      }
      
      private function getStr(param1:String, param2:int) : String
      {
         var _loc6_:ViewCreatorBase = null;
         var _loc3_:MaterialCount = MaterialCount(this._mcService.getMaterialById(param2));
         var _loc4_:MaterialTypeIdData = new MaterialTypeIdData(_loc3_.approachMaterial);
         var _loc5_:int = int(_loc4_.type);
         if(_loc5_ == MaterialTypes.CLOTHES)
         {
            _loc6_ = new ClothesViewCreator();
         }
         else if(_loc5_ == MaterialTypes.ITEM)
         {
            _loc6_ = new ItemViewCreator();
         }
         else if(_loc5_ == MaterialTypes.SHOOT_CARD)
         {
            _loc6_ = new ShootCardViewCreator();
         }
         else if(_loc5_ == MaterialTypes.MONEY)
         {
            _loc6_ = new MoneyViewCreator();
         }
         else if(_loc5_ == MaterialTypes.PET_EGG)
         {
            _loc6_ = new PetEggViewCreator();
         }
         if(_loc6_ != null)
         {
            if(param1 == this.viewPrefix)
            {
               return _loc6_.getClassName(_loc4_.id);
            }
            return _loc6_.getFileName(_loc4_.id);
         }
         return param1 + _loc3_.approachMaterial.replace(":","_");
      }
   }
}

