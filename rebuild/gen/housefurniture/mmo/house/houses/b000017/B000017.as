// LATER: decompiled from the live house/housefurnitureservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.house.houses.b000017
{
   import flash.display.Sprite;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.housecommon.HouseBase;
   import mmo.play.scene.helper.cilckandhit.ClickAndHitEvent;
   import mmo.play.scene.helper.cilckandhit.ClickAndHitHelper;
   
   public class B000017 extends HouseBase
   {
      
      private var _et1:Sprite;
      
      public function B000017()
      {
         super(550,315);
      }
      
      override protected function onJoinRoom() : void
      {
         super.onJoinRoom();
         this._et1 = this.foreGround.getChildByName("et1") as Sprite;
         this._et1.alpha = 0;
         this._et1.buttonMode = true;
         TipsManager.getInstance().addTips(this._et1,"农场");
         this._et1.addEventListener(ClickAndHitEvent.ON_CLICK_AND_HIT,this.onHit_et1);
         ClickAndHitHelper.instance.registerTarget(this._et1,true,50);
      }
      
      private function onHit_et1(param1:ClickAndHitEvent) : void
      {
         param1.stopImmediatePropagation();
         ActUtil.toShowNewAct("farmv2","showMainPanel");
      }
      
      override protected function onLeaveRoom() : void
      {
         this._et1.removeEventListener(ClickAndHitEvent.ON_CLICK_AND_HIT,this.onHit_et1);
         ClickAndHitHelper.instance.remove(this._et1);
      }
   }
}

