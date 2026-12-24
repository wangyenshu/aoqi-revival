// LATER: decompiled from the live house/housefurnitureservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.house.houses.b000084
{
   import flash.display.Sprite;
   import mmo.housecommon.HouseBase;
   
   public class B000084 extends HouseBase
   {
      
      public function B000084()
      {
         super(550,315);
      }
      
      override protected function onJoinRoom() : void
      {
         super.onJoinRoom();
         var _loc1_:Sprite = this.foreGround.getChildByName("et1") as Sprite;
         addFarmEntrance(_loc1_);
      }
   }
}

