// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.furniture
{
   import flash.geom.Point;
   import mmo.interfaces.ServiceContainer;
   
   public class FurnitureKitPartInfo
   {
      
      private var _furniture:Furniture;
      
      private var _point:Point;
      
      public function FurnitureKitPartInfo(param1:XML)
      {
         super();
         var _loc2_:int = int(param1.@id);
         var _loc3_:IFurnitureService = ServiceContainer.getService(IFurnitureService) as IFurnitureService;
         this._furniture = _loc3_.getMaterialById(_loc2_) as Furniture;
         var _loc4_:int = int(param1.@x);
         var _loc5_:int = int(param1.@y);
         this._point = new Point(_loc4_,_loc5_);
      }
      
      public function get furniture() : Furniture
      {
         return this._furniture;
      }
      
      public function get point() : Point
      {
         return this._point.clone();
      }
   }
}

