// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house.houseinterfaces.exclusivefurniture
{
   import flash.geom.Point;
   
   public class ExclusiveFurnitureService
   {
      
      private static var _instance:ExclusiveFurnitureService;
      
      private const exclusiveHouse:Object = {};
      
      private const exclusivePosition:Object = {};
      
      public function ExclusiveFurnitureService()
      {
         super();
      }
      
      public static function get instance() : ExclusiveFurnitureService
      {
         if(_instance == null)
         {
            _instance = new ExclusiveFurnitureService();
         }
         return _instance;
      }
      
      public function hasExclusiveHouse(param1:int) : Boolean
      {
         return this.exclusiveHouse[param1] != null;
      }
      
      public function getExclusiveHouse(param1:int) : int
      {
         if(this.exclusiveHouse[param1] != null)
         {
            return this.exclusiveHouse[param1];
         }
         return -1;
      }
      
      public function hasExclusivePosition(param1:int) : Boolean
      {
         return this.exclusivePosition[param1] != null;
      }
      
      public function getExclusivePosition(param1:int) : Point
      {
         if(this.exclusivePosition[param1] != null)
         {
            return this.exclusivePosition[param1];
         }
         return null;
      }
   }
}

