// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import mmo.interfaces.callback.FunCallInfo;
   import mmo.play.display.IRender;
   import mmo.play.player.sceneplayer.Player;
   import mmo.play.ride.cache.RidePetActionInfo;
   import mmo.play.ride.cache.layer.RidePetLayerInfo;
   import mmo.play.ride.display.IRidePetLayerView;
   import mmo.play.ride.layer.RidePetLayerViewFactory;
   import mmo.play.ride.layer.RidePetSeatLayer;
   
   public class RidePetActionView extends Sprite implements IRender
   {
      
      private var _actionInfo:RidePetActionInfo;
      
      private var _layerList:Vector.<IRidePetLayerView> = new Vector.<IRidePetLayerView>();
      
      private var _seatLayerList:Vector.<RidePetSeatLayer> = new Vector.<RidePetSeatLayer>();
      
      private var _playerList:Vector.<Player>;
      
      private var _currentAction:String;
      
      private var _flipH:Boolean = false;
      
      private var _frameIndex:int;
      
      private var _onPlayedCallback:FunCallInfo;
      
      public function RidePetActionView(param1:RidePetActionInfo)
      {
         super();
         this._actionInfo = param1;
         this.createLayers();
         this.mouseChildren = true;
         this.mouseEnabled = false;
      }
      
      private function createLayers() : void
      {
         var _loc1_:RidePetLayerInfo = null;
         var _loc2_:IRidePetLayerView = null;
         for each(_loc1_ in this._actionInfo.layerList)
         {
            _loc2_ = RidePetLayerViewFactory.createLayer(_loc1_);
            this.addChildAt(_loc2_ as DisplayObject,0);
            this._layerList.push(_loc2_);
            if(_loc1_.layerType == RidePetLayerTypes.SeatLayer)
            {
               this._seatLayerList.push(_loc2_ as RidePetSeatLayer);
            }
         }
      }
      
      public function play(param1:String, param2:Boolean, param3:FunCallInfo = null) : void
      {
         var _loc4_:IRidePetLayerView = null;
         this._currentAction = param1;
         this._flipH = param2;
         this.scaleX = param2 ? -1 : 1;
         this._frameIndex = 0;
         this._onPlayedCallback = param3;
         this.setPlayerAction();
         for each(_loc4_ in this._layerList)
         {
            _loc4_.play(param2);
         }
      }
      
      public function update() : void
      {
         var _loc1_:IRidePetLayerView = null;
         ++this._frameIndex;
         if(this._frameIndex >= this._actionInfo.totalFrames)
         {
            if(Boolean(this._onPlayedCallback))
            {
               this._onPlayedCallback.invoke();
               return;
            }
            this._frameIndex = 0;
         }
         for each(_loc1_ in this._layerList)
         {
            _loc1_.update(this._frameIndex);
         }
      }
      
      public function setPlayers(param1:Vector.<Player>) : *
      {
         if(param1.length > this._seatLayerList.length)
         {
            throw new Error("ridepet:" + this._actionInfo.petId + " action:" + this._actionInfo.actionName + " 座位数与配置不符");
         }
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            this._seatLayerList[_loc2_].setPlayer(param1[_loc2_]);
            _loc2_++;
         }
         this._playerList = param1;
         this.setPlayerAction();
      }
      
      private function setPlayerAction() : void
      {
         var _loc2_:Player = null;
         if(this._currentAction != null && this._currentAction.indexOf("s") != -1)
         {
            return;
         }
         var _loc1_:String = PlayerActionMap.getPlayerAction(this._currentAction);
         if(_loc1_ == null)
         {
            _loc1_ = "ldzr";
         }
         for each(_loc2_ in this._playerList)
         {
            if(_loc2_ != null)
            {
               if(_loc2_.dressily.currentAction() != _loc1_)
               {
                  _loc2_.dressily.action(_loc1_);
               }
            }
         }
      }
      
      public function dispose() : void
      {
         var _loc1_:IRidePetLayerView = null;
         for each(_loc1_ in this._layerList)
         {
            _loc1_.dispose();
         }
         this._layerList = null;
         this._actionInfo = null;
         this._seatLayerList = null;
      }
   }
}

