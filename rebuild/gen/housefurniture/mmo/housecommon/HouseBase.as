// LATER: decompiled from the live house/housefurnitureservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.housecommon
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import mmo.common.helper.ActUtil;
   import mmo.common.utils.tips.TipsManager;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.house.HouseType;
   import mmo.interfaces.house.IHouseService;
   import mmo.interfaces.house.houseinterfaces.HouseEvent;
   import mmo.interfaces.house.houseinterfaces.IHouse;
   import mmo.interfaces.house.houseinterfaces.item.HouseItemTypes;
   import mmo.interfaces.house.houseinterfaces.mountpoint.MountPointInfo;
   import mmo.interfaces.house.houseinterfaces.mountpoint.MountPointTypes;
   import mmo.loader.layer.LayerManager;
   import mmo.play.hittest.bumphandler.IBumpHandler;
   import mmo.play.player.PlayerManager;
   import mmo.play.player.movable.IMovable;
   import mmo.play.player.movable.strategy.MouseControlStrategy;
   import mmo.play.player.sceneplayer.PlayerBase;
   import mmo.play.scene.SceneBase;
   import mmo.play.scene.helper.cilckandhit.ClickAndHitEvent;
   import mmo.play.scene.helper.cilckandhit.ClickAndHitHelper;
   
   public class HouseBase extends SceneBase implements IHouse
   {
      
      private static var _currentHouse:HouseBase;
      
      protected var houseInside:Sprite;
      
      private var _itemInitPoints:Object = {};
      
      private var _mountPointInfos:Vector.<MountPointInfo> = new Vector.<MountPointInfo>();
      
      private var _entrances:Array = [];
      
      private var _floor:Sprite;
      
      private var _leftWall:Sprite;
      
      private var _midWall:Sprite;
      
      private var _wallView:Sprite;
      
      private var _floorView:Sprite;
      
      private var _outsideArea:Sprite;
      
      private var _isEditMode:Boolean = false;
      
      private var _farmEt:Sprite;
      
      public function HouseBase(param1:int, param2:int)
      {
         super(param1,param2);
         _currentHouse = this;
      }
      
      public static function get currentHouse() : HouseBase
      {
         return _currentHouse;
      }
      
      public function get floor() : Sprite
      {
         return this._floor;
      }
      
      public function get leftWall() : Sprite
      {
         return this._leftWall;
      }
      
      public function get midWall() : Sprite
      {
         return this._midWall;
      }
      
      public function get wallView() : Sprite
      {
         return this._wallView;
      }
      
      public function get floorView() : Sprite
      {
         return this._floorView;
      }
      
      override protected function finishSetSceneRes() : void
      {
         super.finishSetSceneRes();
         this.initMountPoints();
         this.setItemInitPoints();
      }
      
      protected function addFarmEntrance(param1:Sprite) : void
      {
         this._farmEt = param1;
         param1.alpha = 0;
         param1.buttonMode = true;
         TipsManager.getInstance().addTips(param1,"农场");
         param1.addEventListener(ClickAndHitEvent.ON_CLICK_AND_HIT,this.onHit_et1);
         ClickAndHitHelper.instance.registerTarget(param1,true,50);
      }
      
      protected function addSubRoomEntrance(param1:Sprite, param2:int) : void
      {
         var onHit_et:Function = null;
         var et:Sprite = param1;
         var roomId:int = param2;
         et.alpha = 0;
         et.buttonMode = true;
         TipsManager.getInstance().addTips(et,"房间");
         et.addEventListener(Event.REMOVED_FROM_STAGE,function(param1:Event):*
         {
            et.removeEventListener(ClickAndHitEvent.ON_CLICK_AND_HIT,onHit_et);
            ClickAndHitHelper.instance.remove(et);
         });
         onHit_et = function(param1:ClickAndHitEvent):*
         {
            var _loc2_:IHouseService = ServiceContainer.getService(IHouseService) as IHouseService;
            _loc2_.loadHouse(_loc2_.owner,HouseType.NORMAL,roomId);
         };
         et.addEventListener(ClickAndHitEvent.ON_CLICK_AND_HIT,onHit_et);
         ClickAndHitHelper.instance.registerTarget(et,true,50);
      }
      
      private function onHit_et1(param1:ClickAndHitEvent) : void
      {
         param1.stopImmediatePropagation();
         ActUtil.toShowNewAct("farmv2","showMainPanel");
      }
      
      public function replaceFloor(param1:Sprite) : void
      {
         if(this.floorView == null)
         {
            return;
         }
         this.floorView.addChild(param1);
      }
      
      public function replaceWall(param1:Sprite) : void
      {
         if(this.wallView == null)
         {
            return;
         }
         this.wallView.addChild(param1);
      }
      
      private function initMountPoints() : void
      {
         this.houseInside = this.getChildByName("mcHouseInside") as Sprite;
         if(this.houseInside == null)
         {
            this.throwError("mcHouseInside");
            return;
         }
         this.houseInside.visible = false;
         LayerManager.getBaseScene().addChild(this.houseInside);
         this._floor = Sprite(this.houseInside.getChildByName("mcFloor"));
         if(this._floor == null)
         {
            this.throwError("houseInside.mcFloor");
            return;
         }
         this._outsideArea = Sprite(this.houseInside.getChildByName("mcOutsideArea"));
         if(this._outsideArea == null)
         {
            this.throwError("mcOutsideArea");
            return;
         }
         this._midWall = this.houseInside.getChildByName("mcMid") as Sprite;
         if(this._midWall == null)
         {
            this.throwError("houseInside.mcMid");
            return;
         }
         this._leftWall = this.houseInside.getChildByName("mcLeft") as Sprite;
         if(this._leftWall == null)
         {
            this._leftWall = new Sprite();
            this.houseInside.addChild(this._leftWall);
         }
         this.addMountPoint(new MountPointInfo(MountPointTypes.FLOOR,this._floor));
         this.addMountPoint(new MountPointInfo(MountPointTypes.MID_WALL,this._midWall));
         this.addMountPoint(new MountPointInfo(MountPointTypes.LEFT_WALL,this._leftWall));
         this.addMountPoint(new MountPointInfo(MountPointTypes.OUTSIDE,this._outsideArea));
      }
      
      private function throwError(param1:String) : void
      {
         var _loc2_:String = "小屋集成错误，找不到元件:" + param1;
         throw new Error(_loc2_);
      }
      
      private function setItemInitPoints() : void
      {
         var _loc1_:Point = null;
         var _loc2_:Point = null;
         if(this.floor != null)
         {
            _loc1_ = this.floor.localToGlobal(new Point(0,0));
            _loc1_.x += this.floor.width / 2;
            _loc1_.y += this.floor.height / 2;
            this._itemInitPoints[HouseItemTypes.FLOOR_ORNAMENT] = _loc1_;
            this._itemInitPoints[HouseItemTypes.NON_LIMITED] = _loc1_;
         }
         if(this.midWall != null)
         {
            _loc2_ = this.midWall.localToGlobal(new Point(0,0));
            _loc2_.x += this.midWall.width / 2;
            _loc2_.y += this.midWall.height / 2;
            this._itemInitPoints[HouseItemTypes.WALL_ORNAMENT] = _loc2_;
         }
      }
      
      public function get houseRes() : Sprite
      {
         return this.res;
      }
      
      override protected function onLeaveRoom() : void
      {
         LayerManager.getBaseScene().removeChild(this.houseInside);
         this.res.dispatchEvent(new HouseEvent(HouseEvent.onLeaveRoom));
         super.onLeaveRoom();
         this.dispose();
      }
      
      public function dispose() : void
      {
         if(Boolean(this._farmEt))
         {
            this._farmEt.removeEventListener(ClickAndHitEvent.ON_CLICK_AND_HIT,this.onHit_et1);
            ClickAndHitHelper.instance.remove(this._farmEt);
            this._farmEt = null;
         }
         _currentHouse = null;
         this._mountPointInfos = null;
         this._floor = null;
         this._leftWall = null;
         this._midWall = null;
         this._outsideArea = null;
         this.houseInside = null;
         this._entrances = null;
      }
      
      public function addMountPoint(param1:MountPointInfo) : void
      {
         if(param1.mountPoint == null)
         {
            return;
         }
         this._mountPointInfos.push(param1);
      }
      
      public function get defaultInitPoint() : Point
      {
         return this._itemInitPoints[String(HouseItemTypes.FLOOR_ORNAMENT)];
      }
      
      public function getItemInitPoint(param1:int) : Point
      {
         return this._itemInitPoints[param1] as Point;
      }
      
      public function getMountPointByType(param1:int) : MountPointInfo
      {
         var _loc2_:MountPointInfo = null;
         for each(_loc2_ in this._mountPointInfos)
         {
            if(_loc2_.type == param1)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      public function get mountPoints() : Vector.<MountPointInfo>
      {
         return this._mountPointInfos;
      }
      
      public function removeMountPoint(param1:MountPointInfo) : Boolean
      {
         var _loc2_:int = this._mountPointInfos.indexOf(param1);
         if(_loc2_ <= 0)
         {
            return false;
         }
         this._mountPointInfos.splice(_loc2_,1);
         return true;
      }
      
      public function mountable(param1:int) : Boolean
      {
         if(param1 == HouseItemTypes.WALLPAPER || param1 == HouseItemTypes.FLOOR || param1 == HouseItemTypes.HOUSE_STRUCTURE)
         {
            return true;
         }
         return this._itemInitPoints.hasOwnProperty(param1 + "");
      }
      
      public function get houseService() : IHouseService
      {
         return ServiceContainer.getService(IHouseService) as IHouseService;
      }
      
      override protected function addEntrances(param1:DisplayObject, param2:String, param3:String = "default", param4:DisplayObject = null, param5:Function = null) : void
      {
         super.addEntrances(param1,param2,param3,param4,param5);
         this.addEntranceClicker(param1,param4);
      }
      
      protected function addHouseEntrances(param1:DisplayObject, param2:int, param3:String = "default", param4:DisplayObject = null) : *
      {
         var _loc5_:IBumpHandler = new HouseEntranceHandler(this,param2,param3);
         this._addEntranceHandler(_loc5_,param1,param4);
         this.addEntranceClicker(param1,param4);
      }
      
      private function addEntranceClicker(param1:DisplayObject, param2:DisplayObject) : void
      {
         var _loc3_:DisplayObject = param1;
         if(param2 != null)
         {
            _loc3_ = param2;
         }
         this._entrances.push(_loc3_);
      }
      
      public function enterEditMode() : void
      {
         this.setEditMode(true);
         this._hitManager.stop();
         this.setEntrancesMouseEnable(false);
      }
      
      private function setEditMode(param1:Boolean) : void
      {
         var _loc2_:PlayerBase = null;
         this._isEditMode = param1;
         for each(_loc2_ in PlayerManager.getInstance().playerList)
         {
            _loc2_.visible = !this._isEditMode;
         }
         if(PlayerManager.getInstance().myPlayer is IMovable)
         {
            if(this._isEditMode)
            {
               PlayerManager.getInstance().myPlayer.stop();
               PlayerManager.getInstance().myPlayer.setStrategy(null);
               PlayerManager.getInstance().myPlayer.movability = false;
            }
            else
            {
               PlayerManager.getInstance().myPlayer.setStrategy(new MouseControlStrategy());
               PlayerManager.getInstance().myPlayer.movability = true;
            }
         }
      }
      
      public function exitEditMode() : void
      {
         this.setEditMode(false);
         this._hitManager.continueAfterStop();
         this.setEntrancesMouseEnable(true);
      }
      
      private function setEntrancesMouseEnable(param1:Boolean) : void
      {
         var _loc2_:DisplayObject = null;
         for each(_loc2_ in this._entrances)
         {
            if(_loc2_ is InteractiveObject)
            {
               InteractiveObject(_loc2_).mouseEnabled = param1;
            }
            if(_loc2_ is DisplayObjectContainer)
            {
               DisplayObjectContainer(_loc2_).mouseChildren = param1;
            }
         }
      }
   }
}

