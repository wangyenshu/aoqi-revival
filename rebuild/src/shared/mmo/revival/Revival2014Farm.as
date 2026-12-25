// REVIVAL: the farm of 2014 (farm/farmservice, IFarmService), entered where later code opens the
// later 农场 activity (farmv2): the later 小屋's door. In the 小屋 of another player (an NPC's), their farm.
package mmo.revival
{
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.farm.IFarmService;
   import mmo.interfaces.house.IHouseService;

   public class Revival2014Farm
   {
      public static function enter() : void
      {
         try
         {
            ServiceContainer.tryGetService(IFarmService, function(farm:IFarmService, ... rest):void
            {
               var owner:String = null;
               try
               {
                  var house:IHouseService = ServiceContainer.getService(IHouseService) as IHouseService;
                  owner = house != null ? house.owner : null;
               }
               catch(e:Error)
               {
               }
               farm.enterFarm(owner);
            });
         }
         catch(e2:Error)
         {
            Trace.log("farm: " + e2.message);
         }
      }
   }
}
