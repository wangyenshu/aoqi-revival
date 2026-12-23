// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house
{
   import mmo.interfaces.IService;
   import mmo.interfaces.house.houseinterfaces.IHouse;
   
   public interface IHouseService extends IService
   {
      
      function loadHouse(param1:String, param2:int = 1, param3:int = 1, param4:Boolean = false) : void;
      
      function get isMyHouse() : Boolean;
      
      function get houseInfo() : HouseInfo;
      
      function set decorators(param1:Array) : void;
      
      function get decorators() : Array;
      
      function get furnitureDecorator() : IFurnitureDecorator;
      
      function preDecorate() : void;
      
      function decorate() : void;
      
      function leaveHouse() : void;
      
      function get rubbishNum() : int;
      
      function get currentHouse() : IHouse;
      
      function get isInHouse() : Boolean;
      
      function get owner() : String;
      
      function get isEditing() : Boolean;
   }
}

