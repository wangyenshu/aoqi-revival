// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride.layer
{
   import flash.display.Sprite;
   import mmo.play.player.sceneplayer.Player;
   import mmo.play.ride.cache.keyframe.RidePetKeyFrameInfo_Seat;
   import mmo.play.ride.cache.layer.RidePetLayerInfo;
   import mmo.play.ride.cache.layer.RidePetLayerInfo_Seat;
   import mmo.play.ride.display.IRidePetLayerView;
   
   public class RidePetSeatLayer extends Sprite implements IRidePetLayerView
   {
      
      private var _layerInfo:RidePetLayerInfo_Seat;
      
      private var _flipH:Boolean;
      
      private var _player:Player;
      
      private var _frameIndex:int;
      
      public function RidePetSeatLayer(param1:RidePetLayerInfo)
      {
         super();
         this._layerInfo = param1 as RidePetLayerInfo_Seat;
         this.mouseEnabled = false;
      }
      
      public function get layerInfo() : RidePetLayerInfo
      {
         return this._layerInfo;
      }
      
      public function play(param1:Boolean) : void
      {
         this._flipH = param1;
         this._player.flipH = param1;
         this.update(0);
      }
      
      public function setPlayer(param1:Player) : void
      {
         if(this._player == param1)
         {
            if(Boolean(this._player))
            {
               this.addChild(this._player);
            }
            return;
         }
         this.removePlayer();
         this._player = param1;
         if(Boolean(this._player))
         {
            this.addChild(this._player);
         }
      }
      
      private function removePlayer() : void
      {
         if(Boolean(this._player) && this._player.parent == this)
         {
            this.removeChild(this._player);
            this._player = null;
         }
      }
      
      public function havePlayer() : Boolean
      {
         if(Boolean(this._player))
         {
            return true;
         }
         return false;
      }
      
      public function update(param1:int) : void
      {
         this._frameIndex = param1;
         if(this._player == null)
         {
            return;
         }
         if(this._player.parent == null)
         {
            this.addChild(this._player);
         }
         var _loc2_:RidePetKeyFrameInfo_Seat = this._layerInfo.getKeyFrameInfo(this._frameIndex) as RidePetKeyFrameInfo_Seat;
         if(_loc2_ == null)
         {
            return;
         }
         this._player.transform.matrix = _loc2_.matrix;
         if(_loc2_.matrix.a != 1 || _loc2_.matrix.b != 0 || _loc2_.matrix.c != 0 || _loc2_.matrix.d != 1)
         {
            this._player.setSmoothing();
         }
         if(this.visible != _loc2_.visible)
         {
            this.visible = _loc2_.visible;
         }
      }
      
      public function dispose() : void
      {
         this.removePlayer();
         this._layerInfo = null;
      }
   }
}

