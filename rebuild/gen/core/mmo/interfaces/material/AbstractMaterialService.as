// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.interfaces.InitServiceEvent;
   import mmo.interfaces.changeable.ChangeableCollection;
   import mmo.interfaces.changeable.IChangeableObject;
   import mmo.interfaces.material.discountcard.UserDiscountCard;
   
   public class AbstractMaterialService extends ChangeableCollection implements IMaterialService
   {
      
      private static const cmdUseMaterial:String = "3_10";
      
      protected const ICON_STANDARD_SIZE:int = 60;
      
      protected var materialsMap:Object = {};
      
      protected var myMaterialsMap:Object = {};
      
      protected var daysMap:Array = [];
      
      public function AbstractMaterialService()
      {
         super();
      }
      
      public function init() : void
      {
      }
      
      protected function onInited() : void
      {
         this.dispatchEvent(new InitServiceEvent(InitServiceEvent.onInited,{}));
      }
      
      protected function addMyMaterial(param1:UserMaterial) : void
      {
         this.addObject(param1);
      }
      
      override protected function onAddObject(param1:IChangeableObject) : void
      {
         var _loc2_:UserMaterial = param1 as UserMaterial;
         if(this.materialType == MaterialTypes.DISCOUNT_CARD)
         {
            this.myMaterialsMap[UserDiscountCard(_loc2_).userCardId] = _loc2_;
         }
         else
         {
            this.myMaterialsMap[_loc2_.materialId] = _loc2_;
         }
      }
      
      public function get materialType() : int
      {
         return -1;
      }
      
      public function getMaterialById(param1:int) : Material
      {
         return this.materialsMap[param1];
      }
      
      public function getMaterialsMap() : Object
      {
         return this.materialsMap;
      }
      
      public function getEffectiveDayById(param1:int) : Object
      {
         return null;
      }
      
      public function getDaysMap() : Array
      {
         return this.daysMap;
      }
      
      public function getMyMaterialById(param1:int) : UserMaterial
      {
         return this.myMaterialsMap[param1] as UserMaterial;
      }
      
      public function getMyMaterials() : Array
      {
         var _loc1_:Array = this.getObjects();
         return _loc1_.filter(this.notIsEmpty);
      }
      
      private function notIsEmpty(param1:UserMaterial, param2:int, param3:Array) : Boolean
      {
         if(param1.quantity == 0)
         {
            return false;
         }
         return true;
      }
      
      public function getNewUserMaterial(param1:int, param2:int, param3:int) : UserMaterial
      {
         return null;
      }
      
      public function hasMaterial(param1:int) : Boolean
      {
         var _loc2_:UserMaterial = this.getMyMaterialById(param1);
         if(_loc2_ == null)
         {
            return false;
         }
         if(_loc2_.quantity == 0)
         {
            return false;
         }
         return true;
      }
      
      public function useMaterial(param1:int, param2:int, param3:Array) : void
      {
      }
      
      public function getView(param1:int, param2:int = 0, param3:int = 0, param4:Boolean = true, param5:ApplicationDomain = null) : MaterialViewContainer
      {
         throw new Error("override");
      }
      
      protected function onGetView(param1:int, param2:MaterialViewContainer) : void
      {
         param2.dispatchEvent(new MaterialServiceEvent(MaterialServiceEvent.onGetView,{
            "id":param1,
            "view":param2,
            "type":this.materialType
         }));
      }
      
      public function getView2D(param1:int, param2:Function, param3:*, param4:ApplicationDomain) : DisplayObject
      {
         throw new Error("override");
      }
      
      public function setView(param1:Sprite, param2:int, param3:ApplicationDomain = null, param4:Object = null) : void
      {
         throw new Error("override");
      }
   }
}

