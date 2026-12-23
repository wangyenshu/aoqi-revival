// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house
{
   import flash.geom.Point;
   import mmo.interfaces.house.houseinterfaces.item.MaterialSketch;
   import mmo.interfaces.house.houseinterfaces.item.MaterialView;
   import mmo.interfaces.house.houseinterfaces.item.UserMaterialWrap;
   
   public interface IFurnitureDecorator extends IHouseDecorator
   {
      
      function buildView(param1:UserMaterialWrap, param2:Point) : MaterialView;
      
      function unUse(param1:MaterialView) : void;
      
      function getStorageItems() : Array;
      
      function getSketch(param1:UserMaterialWrap, param2:int, param3:int) : MaterialSketch;
      
      function save() : void;
      
      function resetHouse(param1:int, param2:int) : void;
      
      function get getViews() : Array;
   }
}

