// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.house
{
   import mmo.interfaces.house.houseinterfaces.HouseEvent;
   import mmo.interfaces.house.houseinterfaces.exclusivefurniture.ExclusiveFurnitureService;
   import mmo.interfaces.house.houseinterfaces.item.IMaterialViewCreator;
   import mmo.interfaces.house.houseinterfaces.item.MaterialViewCreatorEvent;
   import mmo.interfaces.house.pettraining.PetTrainingEvent;
   
   public class CompileHouse
   {
      
      public function CompileHouse()
      {
         super();
      }
      
      public static function compileMe() : void
      {
         var _loc1_:HouseInfo = null;
         var _loc2_:HouseType = null;
         var _loc3_:HouseDecoratorEvent = null;
         var _loc4_:HouseServiceEvent = null;
         var _loc5_:PetTrainingEvent = null;
         var _loc6_:IMaterialViewCreator = null;
         var _loc7_:MaterialViewCreatorEvent = null;
         var _loc8_:IFurnitureDecorator = null;
         var _loc9_:ExclusiveFurnitureService = null;
         var _loc10_:HouseEvent = null;
      }
   }
}

