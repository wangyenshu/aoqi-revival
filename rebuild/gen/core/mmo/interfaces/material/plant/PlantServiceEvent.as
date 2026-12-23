// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material.plant
{
   import flash.events.Event;
   
   public class PlantServiceEvent extends Event
   {
      
      public static const ON_FARMEXP_UPDATE:String = "onFarmExpUpdate";
      
      public static const ON_EXPAND_FARMLAND:String = "onExpandFarmLand";
      
      public static const ON_HARVEST_PLANT:String = "onHarvestPlant";
      
      public static const ON_PLANTED_PLANT:String = "onPlantedPlant";
      
      public static const ON_REMOVE_PLANT:String = "onRemovePlant";
      
      public static const ON_HEAR_MUSIC:String = "onHearMusic";
      
      public static const ON_MAKE_WISH:String = "onMakeWish";
      
      public var params:Object;
      
      public function PlantServiceEvent(param1:String, param2:Object)
      {
         super(param1,false,false);
         this.params = param2;
      }
      
      override public function clone() : Event
      {
         return new PlantServiceEvent(this.type,this.params);
      }
   }
}

