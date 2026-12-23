// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.equipment4pet.IEquipment4PetService;
   import mmo.interfaces.material.guardstone.GuardStone;
   import mmo.interfaces.material.guardstone.IGuardStoneService;
   import mmo.interfaces.stargod.IStarGodService;
   
   public class MaterialViewContainerLoadHandlerFactory
   {
      
      private static const isGuardStone:String = "guardstone/view";
      
      private static const isEquipment:String = "equipment4petresver2/equipment4pet";
      
      private static const isStarGod:String = "stargodres/stargod";
      
      public function MaterialViewContainerLoadHandlerFactory()
      {
         super();
      }
      
      public static function handle(param1:DisplayObject, param2:String, param3:int) : void
      {
         var _loc4_:IGuardStoneService = null;
         var _loc5_:GuardStone = null;
         var _loc6_:IEquipment4PetService = null;
         var _loc7_:IStarGodService = null;
         if(param2 == "isGuardStone")
         {
            _loc4_ = ServiceContainer.getService(IGuardStoneService);
            _loc5_ = _loc4_.getGuardStoneById(param3);
            MovieClip(param1["mcQualityLevel"]).gotoAndStop(_loc5_.qualityLevel);
            MovieClip(param1["mcAddProperty"]).gotoAndStop(_loc5_.addPropertyType);
            MovieClip(param1["mcReduceProperty"]).gotoAndStop(_loc5_.redeucePropertyType);
         }
         else if(param2.indexOf(isEquipment) == 0)
         {
            _loc6_ = ServiceContainer.getService(IEquipment4PetService);
            if(_loc6_.isStopLoadMovieClip())
            {
               DisplayUtil.stop(param1);
            }
         }
         else if(param2.indexOf(isStarGod) == 0)
         {
            _loc7_ = ServiceContainer.getService(IStarGodService);
            if(_loc7_.isStopLoadMovieClip())
            {
               DisplayUtil.stop(param1);
            }
         }
      }
   }
}

