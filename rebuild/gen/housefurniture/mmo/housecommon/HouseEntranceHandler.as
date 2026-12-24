// LATER: decompiled from the live house/housefurnitureservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.housecommon
{
   import mmo.play.hittest.bumphandler.IBumpHandler;
   
   public class HouseEntranceHandler implements IBumpHandler
   {
      
      private var house:HouseBase;
      
      private var targetHouseId:int;
      
      private var locationName:String;
      
      public function HouseEntranceHandler(param1:HouseBase, param2:int, param3:String)
      {
         super();
         this.house = param1;
         this.targetHouseId = param2;
         this.locationName = param3;
      }
      
      public function dispose() : void
      {
         this.house = null;
      }
      
      public function handleBump() : void
      {
         this.house = null;
      }
   }
}

