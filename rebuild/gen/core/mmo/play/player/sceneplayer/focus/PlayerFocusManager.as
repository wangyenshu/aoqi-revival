// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.sceneplayer.focus
{
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import flash.filters.BitmapFilterQuality;
   import flash.filters.GlowFilter;
   import flash.geom.Rectangle;
   import flash.ui.Mouse;
   import flash.ui.MouseCursor;
   import mmo.common.DisplayUtil;
   import mmo.play.player.sceneplayer.ScenePlayer;
   
   public class PlayerFocusManager
   {
      
      private var player:ScenePlayer;
      
      private var area:Rectangle;
      
      private var isOver:Boolean;
      
      private var target:DisplayObject;
      
      public function PlayerFocusManager(param1:ScenePlayer, param2:Rectangle)
      {
         super();
         this.player = param1;
         this.area = param2;
         this.target = this.player;
         this.target.addEventListener(MouseEvent.ROLL_OVER,this.onMouseOver);
         this.target.addEventListener(MouseEvent.ROLL_OUT,this.onMouseOut);
         this.target.addEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
      }
      
      private function onMouseOver(param1:MouseEvent) : void
      {
         this.isOver = true;
      }
      
      private function onMouseOut(param1:MouseEvent) : void
      {
         this.isOver = false;
         Mouse.cursor = MouseCursor.AUTO;
         this.resetGlow();
      }
      
      private function onMouseMove(param1:MouseEvent) : void
      {
         if(!this.isOver)
         {
            return;
         }
         if(this.player.inFocusArea(param1.stageX,param1.stageY))
         {
            Mouse.cursor = MouseCursor.BUTTON;
            this.applyInAreaGlow();
         }
         else
         {
            Mouse.cursor = MouseCursor.AUTO;
            this.resetGlow();
         }
      }
      
      private function resetGlow() : void
      {
         DisplayUtil.clearFilters(this.player.avatarSprite);
         if(this.player.tempDressily != null)
         {
            DisplayUtil.clearFilters(this.player.tempDressily.avatarSprite);
         }
         if(this.player.avatarGlow)
         {
            DisplayUtil.applyAvatarGlow(this.player.avatarSprite);
         }
      }
      
      public function applyInAreaGlow() : void
      {
         var _loc1_:Number = 16776960;
         var _loc2_:Number = 1;
         var _loc3_:Number = 5;
         var _loc4_:Number = 5;
         var _loc5_:Number = 3;
         var _loc6_:Boolean = false;
         var _loc7_:Boolean = false;
         var _loc8_:Number = BitmapFilterQuality.MEDIUM;
         var _loc9_:GlowFilter = new GlowFilter(_loc1_,_loc2_,_loc3_,_loc4_,_loc5_,_loc8_,_loc6_,_loc7_);
         var _loc10_:Array = new Array();
         _loc10_.push(_loc9_);
         this.player.avatarSprite.filters = _loc10_;
         if(this.player.tempDressily != null)
         {
            this.player.tempDressily.avatarSprite.filters = _loc10_;
         }
      }
      
      public function dispose() : void
      {
         this.target.removeEventListener(MouseEvent.ROLL_OVER,this.onMouseOver);
         this.target.removeEventListener(MouseEvent.ROLL_OUT,this.onMouseOut);
         this.target.removeEventListener(MouseEvent.MOUSE_MOVE,this.onMouseMove);
         this.target = null;
         this.player = null;
      }
   }
}

